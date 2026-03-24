function eventStruct = Experiment_STROOP_Presentation_Log_Processing(logFileName)
% Experiment_STROOP_Presentation_Log_Processing
%
% Función directora para el procesamiento del log de Presentation
% correspondiente al experimento STROOP en diseño de bloques para fMRI/MRS.
%
% El experimento consta de 16 bloques (15 trials/bloque, 60 s/bloque):
%   - Bloques impares  (1,3,5,...,15) → Condición 1: palabras neutras (*****)
%   - Bloques pares    (2,4,6,...,16) → Condición 2: palabras incongruentes (color)
%
% Cada trial dura exactamente 4000 ms = 2 TRs (TR = 2000 ms), lo que
% produce un par OFF-ON por trial, es decir, un espectro editado por trial.
%
% La clasificación de condición se infiere del código Picture del estímulo:
%   · Condición 1 "Facil":    la palabra es '*****'   → patrón '^(\*{5})\s*,'
%   · Condición 2 "Dificil":  la palabra es un color  → patrón '^(Rojo|Verde|Azul|Amarillo)\s*,'
%
% Mapeo estímulo → espectros ON/OFF:
%   Para cada estímulo de condición se busca el pulso de escáner
%   inmediatamente anterior (inicio del TR en que cae el estímulo).
%   Ese pulso tiene índice k en ValidPulseTime → espectros k (OFF) y k+1 (ON).
%   ONOFF_index{ix} contiene la secuencia intercalada [k1, k1+1, k2, k2+1, ...]
%   para todos los trials de la condición ix.
%
% Uso:
%   eventStruct = Experiment_STROOP_Presentation_Log_Processing(logFileName)
%
% Salida (campos mínimos requeridos por A2024_016_GE_Megapress_EventClassify):
%   .nCondition            - número de condiciones (2)
%   .ONOFF_index{ix}       - índices en el vector ON/OFF de los espectros
%                            pertenecientes a la condición ix
%   .ONOFF_description{ix} - descripción textual de la condición ix

    eventStruct = [];

    if isempty(logFileName) || ~isfile(logFileName)
        warning('Experiment_STROOP: fichero de log no encontrado: %s', logFileName);
        return;
    end

    % =========================================================================
    % PARÁMETROS DEL EXPERIMENTO  (única sección a modificar por experimento)
    % =========================================================================

    eventos           = {'Picture', 'Response', 'Pulse'};
    TR                = 2000;      % ms (= periodo de repetición del escáner)
    TR_2              = TR * 0.9;  % ventana de búsqueda de pulso (ms); <TR para
                                   % evitar capturar el pulso del TR anterior

    % Patrones regex para clasificar el código Picture de cada estímulo.
    % El código generado por Presentation tiene la forma:
    %   "<Palabra> , [ R,G,B ] ( ColorNombre )"
    condiciones     = {'Facil', 'Dificil'};
    patronCondicion = {'^(\*{5})\s*,', '^(Rojo|Verde|Azul|Amarillo)\s*,'};

    % Corrección de tiempo: t=0 en el primer Pulse del escáner
    corregirTiempoCon = 'Pulse';
    eventTimeAdjust   = [corregirTiempoCon 'Time'];

    % =========================================================================
    % PASO 1 — Lectura del log
    % =========================================================================

    out = A2024_003_Presentation_Log_Read(logFileName, eventos);

    if isempty(fieldnames(out))
        warning('Experiment_STROOP: A2024_003 devolvió estructura vacía.');
        return;
    end

    eventTimeNames = cellfun(@(x) [x 'Time'], eventos, 'UniformOutput', false);

    % =========================================================================
    % PASO 2 — Filtrado inicial: eliminar filas donde todos los campos son vacíos
    % =========================================================================

    eventStruct = A2024_004_Presentation_Get_By_Query(out, '*', ...
                    'cellfun(@(x) ~isempty(x), out.*)');

    % =========================================================================
    % PASO 3 — Corrección temporal: t=0 en el primer Pulse del escáner
    % =========================================================================

    eventStruct = A2024_005_Presentation_Time_Correction(eventStruct, ...
                    eventTimeAdjust, eventTimeNames);

    % =========================================================================
    % PASO 4 — Construir vector de Pulsos válidos y descartar los que caen
    %          después del fin del experimento
    %
    % NOTA sobre la estructura de Pulsos en este log:
    % Con TR=2000 ms y trial_black abarcando hasta 2 TRs, aparecen DOS pulsos
    % por trial en el log. Esto produce 480 entradas en ValidPulseTime para
    % 240 trials, es decir exactamente 2 pulsos (= 2 espectros ON/OFF) por trial.
    % La correspondencia es biunívoca: pulso k ↔ espectro k en MRS_struct.
    % =========================================================================

    eventStruct = A2024_006_Presentation_Get_Valid_Field(eventStruct, ...
                    'Pulse', 'PulseTime');

    tFin = eventStruct.ValidPulseTime{end};

    eventStruct = A2024_013_Presentation_Discard_Event_By_Time(eventStruct, ...
                    'ValidPulse', 'ValidPulseTime', tFin, 'ge');

    % =========================================================================
    % PASO 5 — Clasificación de estímulos por condición
    %
    % Genera para cada condición ix:
    %   eventStruct.(condicion)      → cell array de unos (valor nominal)
    %   eventStruct.(condicionTime)  → tiempos de los estímulos de esa condición
    % =========================================================================

    eventStruct.nCondition = length(condiciones);
    eventStruct.condition  = condiciones;

    for ix = 1:eventStruct.nCondition
        nombreCond = condiciones{ix};
        patron     = patronCondicion{ix};

        mascara = cellfun(@(x) ~isempty(x) && ~isempty(regexp(x, patron, 'once')), ...
                          eventStruct.Picture);

        eventStruct.([nombreCond 'Time']) = eventStruct.PictureTime(mascara);
        eventStruct.(nombreCond)          = num2cell(ones(1, sum(mascara)));

        fprintf('Condición "%s": %d estímulos encontrados.\n', nombreCond, sum(mascara));
    end

    % =========================================================================
    % PASO 6 — Para cada condición: encontrar el pulso de escáner que inicia
    %          el TR en que cae cada estímulo.
    %
    % A2024_012 con 'next' busca, para cada tiempo de estímulo x, el pulso
    % cuyo tiempo cumple:  abs(x - pulso) <= TR_2  Y  x - pulso >= 0
    % es decir, el pulso más reciente que ocurrió ANTES del estímulo y dentro
    % de la ventana TR_2. Ese pulso marca el inicio del TR del trial.
    %
    % A2024_012 genera automáticamente dos campos:
    %   [fieldNameTgtHit]          → índices en ValidPulse  (ej: 'FacilSpectrumStartPulse')
    %   [fieldNameTgtHit 'Time']   → tiempos correspondientes (ej: 'FacilSpectrumStartPulseTime')
    % Este segundo campo es exactamente el nombre que necesita A2024_014,
    % por lo que NO se requiere ningún renombrado.
    % =========================================================================

    for ix = 1:eventStruct.nCondition
        nombreCond  = condiciones{ix};
        nombrePulso = [nombreCond 'SpectrumStartPulse'];   % → también crea [nombrePulso 'Time']

        eventStruct = A2024_012_Presentation_Get_Hit_In_Time( ...
            eventStruct, ...
            TR_2, ...
            nombreCond,    [nombreCond 'Time'], ...    % campo check y su tiempo
            'ValidPulse',  'ValidPulseTime', ...       % campo objetivo y su tiempo
            nombrePulso,   'next');

        fprintf('Condición "%s": %d pulsos de inicio encontrados.\n', ...
                nombreCond, length(eventStruct.(nombrePulso)));
    end

    % =========================================================================
    % PASO 7 — Convertir tiempos de pulso a índices en el vector ValidPulseTime
    %
    % A2024_014 busca el índice k tal que ValidPulseTime{k} == t_pulso.
    % Ese índice k es la posición del espectro en MRS_struct.fids.ON_OFF.
    %
    % Campo generado:
    %   condicionSpectrumIndex → vector de índices k (uno por trial)
    % =========================================================================

    for ix = 1:eventStruct.nCondition
        nombreCond      = condiciones{ix};
        nombrePulsoTime = [nombreCond 'SpectrumStartPulseTime'];
        nombreIdx       = [nombreCond 'SpectrumIndex'];

        eventStruct = A2024_014_Presentation_Get_EventIndex( ...
            eventStruct, ...
            nombrePulsoTime, ...   % tiempos a buscar
            'ValidPulseTime', ...  % tabla de referencia
            nombreIdx);            % campo de salida con índices k

        fprintf('Condición "%s": %d índices de espectro calculados.\n', ...
                nombreCond, length(eventStruct.(nombreIdx)));
    end

    % =========================================================================
    % PASO 8 — Intercalar índices OFF y ON para obtener ONOFF_index
    %
    % Para cada trial con índice k (espectro OFF), el espectro ON es k+1.
    % A2024_015 intercala los vectores v y v+1 produciendo:
    %   [k1, k1+1, k2, k2+1, ..., kN, kN+1]
    %
    % Campos generados:
    %   ONOFF_index{ix}       → vector de índices para A2024_016
    %   ONOFF_description{ix} → etiqueta de la condición
    % =========================================================================

    for ix = 1:eventStruct.nCondition
        nombreCond = condiciones{ix};
        nombreIdx  = [nombreCond 'SpectrumIndex'];

        v = eventStruct.(nombreIdx);   % v = índice k del pulso ON del trial

        % El par de espectros del trial es [k-1 (OFF), k (ON)].
        % El estímulo cae en el segundo TR (pulso ON = k), por lo que
        % A2024_012 devuelve k. Intercalamos [k-1, k] para obtener el par completo.
        eventStruct = A2024_015_Presentation_Interleave_Values( ...
            eventStruct, nombreIdx, v - 1, v);

        eventStruct.ONOFF_index{ix}       = eventStruct.(nombreIdx);
        eventStruct.ONOFF_description{ix} = nombreCond;

        fprintf('Condición "%s": %d espectros ON/OFF asignados (ONOFF_index).\n', ...
                nombreCond, length(eventStruct.ONOFF_index{ix}));
    end

    % =========================================================================
    % COMPROBACIONES FINALES (descomentar para depuración)
    %
    % Verificar que:
    %   1. Cada ONOFF_index tiene 240 entradas (120 trials × 2 espectros)
    %   2. No hay solapamiento entre ONOFF_index{1} y ONOFF_index{2}
    %   3. La unión de ambos cubre exactamente los 480 espectros
    %
    % fprintf('Longitud ONOFF_index Facil:   %d\n', length(eventStruct.ONOFF_index{1}));
    % fprintf('Longitud ONOFF_index Dificil: %d\n', length(eventStruct.ONOFF_index{2}));
    % solapamiento = intersect(eventStruct.ONOFF_index{1}, eventStruct.ONOFF_index{2});
    % fprintf('Espectros solapados entre condiciones: %d (debe ser 0)\n', length(solapamiento));
    % union_idx = union(eventStruct.ONOFF_index{1}, eventStruct.ONOFF_index{2});
    % fprintf('Unión cubre %d de 480 espectros\n', length(union_idx));
    % =========================================================================

end