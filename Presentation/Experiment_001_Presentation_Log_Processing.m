function eventStruct =  Experiment_001_Presentation_Log_Processing(logFileName)
    % ES = Experiment_001_Presentation_Log_Processing('D:\dev\GABAcog\GABAcog\Hayling_Pruebas_Espectros\logs\GABAM_FID_20240613-Hayling_Spectra-20240613-151749-NISXZ.log')
    %logFileName = 'D:\dev\GABAcog\GABAcog\Hayling_Pruebas_Espectros\logs\GABAM_FID_20240613-Hayling_Spectra-20240613-151749-NISXZ.log';
    if(isempty(logFileName))
        return;
    end
    %%% Condiciones del experimento
    eventos = {'Picture','Sound','Response','Pulse','Manual'};
    condiciones = {'Congruente','Incongruente'};
    expresionCondiciones = {'Solicitado congruente. Presentado:','Solicitado incongruente. Presentado:'};
    descartarRegistroEvento={'Picture','EsperandoTriggerFMRI'};
    corregirTiempoCon = 'Pulse';
    validarEventos={'Pulse'};
    %codigoRespuesta = {[2], [3], [4]}; %%% botones, opcion 1, 2 y 3
    
    %%% Códigos para experimento en resonancia. OJO: Si cambian teclas en .exp
    %%% de Presentation, hay que cambiarlas aquí
    codigoRespuesta = {[1], [2], [3]}; %%% botones, opcion 1, 2 y 3
    tiempoMaxParaResponderMs = 5000; % ms
    TR = 2000; %ms
    TRsg = TR/1000;
    TR_2 = TR * 0.9; 
    
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%% TODO: A Partir de aquí, debería ser independiente de
    %%%%%%%%% los parámetros del experimento. Seguir definiendo 
    %%%%%%%%% bien los parámetros de la sección anterior y modificar
    %%%%%%%%% las funciones según se necesite, sin alterar el 
    %%%%%%%%% resultado de las cosas obtenidas hasta ahora
    clear eventStruct;

    out = A2024_003_Presentation_Log_Read(logFileName,eventos);
    
    event = eventos;
    deleteEventReg = descartarRegistroEvento;
    deleteEventReg{end+1} = [deleteEventReg{1} 'Time'];
    eventTimeNames = cellfun(@(x) [x 'Time'], event,'UniformOutput',false);
    eventNameAdjust = corregirTiempoCon;
    eventTimeAdjust = [eventNameAdjust 'Time'];
    keyTranslation = codigoRespuesta;
    validateEvents = validarEventos;

    eventStruct = A2024_004_Presentation_Get_By_Query(out,'*','cellfun(@(x) ~isempty(x),out.*)');
    eventStruct  = A2024_005_Presentation_Time_Correction(eventStruct,eventTimeAdjust,eventTimeNames);
    
    eventStruct  = A2024_007_Presentation_Discard_Event_By_String(eventStruct,deleteEventReg);
    eventStruct  = A2024_008_Presentation_Get_Valid_Window(eventStruct,{'Solicitado','Cruz'},'Picture','PictureTime',eventStruct.ManualTime(end));
    eventStruct  = A2024_009_Presentation_Get_Valid_Field_By_Window(eventStruct,'Response','ResponseTime',1,eventStruct.ManualTime(end));
    
    eventStruct.condition= condiciones;
    eventStruct.conditionSearchExpression= expresionCondiciones;
    eventStruct.nCondition = length(eventStruct.condition);

    for ix = 1:eventStruct.nCondition
        eventStruct.conditionTime{ix}= [eventStruct.condition{ix}  'Time'];
        eventStruct.conditionHit{ix}= [eventStruct.condition{ix}  'Hit']; 
        eventStruct.conditionHitTime{ix}= [eventStruct.condition{ix}  'HitTime'];
        eventStruct.ValidConditionHit{ix}= ['Valid' eventStruct.condition{ix}  'Hit'];
        eventStruct.ValidConditionHitTime{ix}= ['Valid' eventStruct.condition{ix}  'HitTime'];
        eventStruct.conditionSpectrumStartPulse{ix}= [eventStruct.condition{ix}  'SpectrumStartPulse'];
        eventStruct.conditionSpectrumStartPulseTime{ix}= [eventStruct.condition{ix}  'SpectrumStartPulseTime'];
        eventStruct.conditionSpectrumIndex{ix}= [eventStruct.condition{ix}  'SpectrumIndex'];
    end

    for ix = 1:length(validateEvents)
        eventStruct  = A2024_006_Presentation_Get_Valid_Field(eventStruct,validateEvents{ix},[validateEvents{ix} 'Time']);
    end
    
    eventStruct = A2024_013_Presentation_Discard_Event_By_Time(eventStruct,'ValidPulse','ValidPulseTime',eventStruct.ManualTime{end},'ge');
    
    for ix = 1:eventStruct.nCondition    
        eventStruct  = A2024_010_Presentation_Get_Field_In_List_After_String_TimeStamp(eventStruct,'Picture',eventStruct.conditionSearchExpression{ix},eventStruct.condition{ix},'PictureTime');           
        % check_Response ¿es necesario?
        %    'Valid_Response','Valid_ResponseTime','Congruente','CongruenteTime','Incongruente','IncongruenteTime', codigoRespuesta, 
        %     tiempo_max_para_responder (la presentación del estímulo es variable)
        
        eventStruct  = A2024_011_Presentation_Translate_Option(eventStruct,eventStruct.condition{ix},keyTranslation);    
        eventStruct = A2024_012_Presentation_Get_Hit_In_Time(eventStruct,tiempoMaxParaResponderMs,'ValidResponse','ValidResponseTime',eventStruct.condition{ix},eventStruct.conditionTime{ix},eventStruct.conditionHit{ix},'matchPrevious');
    
        %%% Pedir el pulso más cercano al tiempo del Solicitado (Hit). El
        %%% tiempo de búsqueda del pulso debe ser menor al TR de los pulsos
        %%% para evitar que si el evento surge al mismo tiempo que el pulso
        %%% (computacionalmente hablando), tome el pulso anterior por
        %%% error.
        %%% correspondiente. Calcular si corresponde a espectro On u Off.
        %%% Debido a la alternancia On/Off del espectro que toca en los frames 4 y
        %%% 5, se debe tomar las señales/espectros alineados, hacer la diferencia y
        %%% cuantificar.
        eventStruct  = A2024_006_Presentation_Get_Valid_Field(eventStruct,eventStruct.conditionHit{ix},eventStruct.conditionHitTime{ix});    
        eventStruct = A2024_012_Presentation_Get_Hit_In_Time(eventStruct,TR_2,eventStruct.ValidConditionHit{ix},eventStruct.ValidConditionHitTime{ix},'ValidPulse','ValidPulseTime',eventStruct.conditionSpectrumStartPulse{ix},'next');
            
        %%% A estas alturas tenemos los tiempos de los pulsos que corresponden al
        %%% inicio del F4. Hay que transformar esos tiempos en índices del vector
        %%% ON_OFF y de los restantes vectores de señal y espectros
        %%% correspondientes. Ej.: BRGR tiene 512 frames, con un vector ON_OFF
        %%% de 1024 entradas, mismo número de entradas de los vectores contenedores
        %%% de fids y espectros en MRS_Struct. Se tendría que tomar los índices
        %%% asociados a los pulsos calculados (CongruenteSpectrumStartPulse,
        %%% IncongruenteSpectrumStartPulse) y tomar los correspondientes
        %%% subconjuntos de entradas relacionadas con cada condición. En principio
        %%% parece que no importa el orden en la matriz de señales/espectros para
        %%% que Gannet haga la cuantificación, pues debería hacer el cálculo del
        %%% espectro editado en base a lo indicado en el vector de ON_OFF. Hay que
        %%% asegurarse de este, porque si no, habría que hacer switch de espectros
        %%% en las matrices correspondientes para que se mantenga el orden monótono
        %%% ON_OFF.
        %end
    
        %%%% F4, F5 frame pulses
        eventStruct = A2024_014_Presentation_Get_EventIndex(eventStruct,eventStruct.conditionSpectrumStartPulseTime{ix},'ValidPulseTime',eventStruct.conditionSpectrumIndex{ix});
        v = eventStruct.(eventStruct.conditionSpectrumIndex{ix});
        eventStruct = A2024_015_Presentation_Interleave_Values(eventStruct,eventStruct.conditionSpectrumIndex{ix},v,v+1);               
        eventStruct.ONOFF_index{ix} = eventStruct.(eventStruct.conditionSpectrumIndex{ix});
        eventStruct.ONOFF_description{ix} = eventStruct.condition{ix};        
    end

    %%%
    %%% SpectrumRestBlock contendrá los índices de los espectros que están
    %%% en cada bloque de descanso.
    eventStruct  = A2024_010_Presentation_Get_Field_In_List_After_String_TimeStamp(eventStruct,'Manual','Comienzo_Descanso','ComienzoDescanso','ManualTime');                   
    eventStruct  = A2024_010_Presentation_Get_Field_In_List_After_String_TimeStamp(eventStruct,'Manual','Fin_Descanso','FinDescanso','ManualTime');        
    eventStruct  = A2024_012_Presentation_Get_Hit_In_Time(eventStruct,TR_2,'ComienzoDescanso','ComienzoDescansoTime','ValidPulse','ValidPulseTime','PulsoComienzoDescanso','previous');
    eventStruct  = A2024_012_Presentation_Get_Hit_In_Time(eventStruct,TR_2,'FinDescanso','FinDescansoTime','ValidPulse','ValidPulseTime','PulsoFinDescanso','previous');
    eventStruct  = A2024_017_Presentation_Cell_linspace(eventStruct,1,'PulsoComienzoDescanso','PulsoFinDescanso','SpectrumRestBlock');
   
    % % Añadiendo las condiciones extras: bloques individuales de descanso
    % for ix = 1:length(eventStruct.SpectrumRestBlock)
    %     eventStruct.ONOFF_index{end+1} = eventStruct.SpectrumRestBlock{ix};
    %     eventStruct.ONOFF_description{end+1} = ['Bloque descanso #' num2str(ix)];                
    % end

    % Añadiendo una condición más: bloque total de descanso
    eventStruct.ONOFF_index{end+1} = cell2mat(eventStruct.SpectrumRestBlock);
    eventStruct.ONOFF_description{end+1} = 'Bloque descanso Total';                
    
    %%% NO ELIMINAR. Este es el cálculo de bloque de descanso con ajuste de
    %%% número de espectros, que en general sale un valor de cuantificación
    %%% muy similar a cuando se consideran todos los espectros de descanso.
    % % Añadiendo una condición más: bloque total de descanso al que se le
    % % han quitado los primeros cuatro (8 pares) de espectros. Quedarán 81 espectros, cerca de los 80 de cada condición
    % bloque = cell2mat(eventStruct.SpectrumRestBlock);
    % bloque = reshape(bloque', 26, size(bloque,2)/26)';
    % bloque = bloque(:,9:end)';
    % bloque = bloque(:)';
    % eventStruct.ONOFF_index{end+1} = bloque;
    % eventStruct.ONOFF_description{end+1} = '70% final de cada bloque de descanso (Total)';                
    
    % Modificación de número de condiciones, añadiéndole los bloques de
    % descanso
    eventStruct.nCondition = length(eventStruct.ONOFF_index);
    %%% 
end
