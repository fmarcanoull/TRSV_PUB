function eventStruct =  Experiment_003_NoEvents(numeroEspectrosONOFF)
    clear eventStruct;
    eventStruct.ONOFF_index{1} = 1:numeroEspectrosONOFF;
    eventStruct.ONOFF_description{1} = 'Bloque único';                
    eventStruct.nCondition = 1;
end
