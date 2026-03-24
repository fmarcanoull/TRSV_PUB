ficheros_MRS_Struct = dir(fullfile(tempdir,'GE_Megapress_MRS*.mat'));


figure('Name','Espectros de condiciones');
clf;
k = 1;
clear SpectON
clear SpectOFF
clear SpectDIFF;
colrs = {[0 0.2 1],[1 0 0.2],[0 1 0.3]};
cix = 1;
for ix = [1,2,12]
    MRS_Struct = load(fullfile(ficheros_MRS_Struct(ix).folder,ficheros_MRS_Struct(ix).name));
    freqAxis = MRS_Struct.spec.freq;
    ff = find(freqAxis <= 5 & freqAxis >= 0);
    freqAxis = freqAxis(ff);
    SpectON{ix} = MRS_Struct.spec.vox1.GABAGlx.on(ff);
    SpectOFF{ix} = MRS_Struct.spec.vox1.GABAGlx.off(ff);
    SpectDIFF{ix} = MRS_Struct.spec.vox1.GABAGlx.diff(ff);
    ax = subplot(3,3,k); 
    hold(ax,'on');    
    plot3(freqAxis,real(SpectOFF{ix}),imag(SpectOFF{ix}),'Color',colrs{cix}); view (0,90); 
    set(ax,'XDir','reverse');
    title(MRS_Struct.metabfile{1});
    ax = subplot(3,3,k+1); 
    hold(ax,'on');    
    plot3(freqAxis,real(SpectON{ix}),imag(SpectON{ix}),'Color',colrs{cix}); view (0,90); 
    set(ax,'XDir','reverse');
    ax = subplot(3,3,k+2); 
    hold(ax,'on');    
    plot3(freqAxis,real(SpectDIFF{ix}),imag(SpectDIFF{ix}),'Color',colrs{cix}); view (0,90); 
    set(ax,'XDir','reverse');
    cix = cix + 1;
    k = k + 3;
end

h = figure('Name','Espectros resta');
clf;

cix = 1;
for ix = [1,2,12]
    ax = gca;
    hold(ax,'on');    
    plot3(freqAxis,real(SpectDIFF{ix}),imag(SpectDIFF{ix}),'Color',colrs{cix}); view (0,90);     
    set(ax,'XDir','reverse');
    cix = cix + 1;
end


h = figure('Name','Espectros OFF');
clf;

cix = 1;
for ix = [1,2,12]
    ax = gca;
    hold(ax,'on');    
    plot3(freqAxis,real(SpectOFF{ix}),imag(SpectOFF{ix}),'Color',colrs{cix}); view (0,90);     
    set(ax,'XDir','reverse');
    cix = cix + 1;
end

h = figure('Name','Espectros ON');
clf;

cix = 1;
for ix = [1,2,12]
    ax = gca;
    hold(ax,'on');    
    plot3(freqAxis,real(SpectON{ix}),imag(SpectON{ix}),'Color',colrs{cix}); view (0,90);     
    set(ax,'XDir','reverse');
    cix = cix + 1;
end

h = figure('Name','Espectros DIFF Congruente - Incongruente');
clf;
ax = gca;
hold(ax,'on');    
plot3(freqAxis,real(SpectDIFF{1} - SpectDIFF{2}),imag(SpectDIFF{1} - SpectDIFF{2}),'Color',[0 0 0],'LineWidth',3); view (0,90);     
plot3(freqAxis,real(SpectDIFF{1}),imag(SpectDIFF{1}),'Color',colrs{1}); view (0,90);     
plot3(freqAxis,real(SpectDIFF{2}),imag(SpectDIFF{2}),'Color',colrs{2}); view (0,90);     
set(ax,'XDir','reverse');

h = figure('Name','Espectros DIFF Congruente - Basal');
clf;
ax = gca;
hold(ax,'on');    
plot3(freqAxis,real(SpectDIFF{1} - SpectDIFF{12}),imag(SpectDIFF{1} - SpectDIFF{12}),'Color',[0 0 0],'LineWidth',3); view (0,90);     
plot3(freqAxis,real(SpectDIFF{1}),imag(SpectDIFF{1}),'Color',colrs{1}); view (0,90);     
plot3(freqAxis,real(SpectDIFF{12}),imag(SpectDIFF{12}),'Color',[1 0.5 0] ); view (0,90);     
set(ax,'XDir','reverse');

h = figure('Name','Espectros DIFF Incongruente - Basal');
clf;
ax = gca;
hold(ax,'on');    
plot3(freqAxis,real(SpectDIFF{2} - SpectDIFF{12}),imag(SpectDIFF{2} - SpectDIFF{12}),'Color',[0 0 0],'LineWidth',3); view (0,90);     
plot3(freqAxis,real(SpectDIFF{2}),imag(SpectDIFF{2}),'Color',colrs{2}); view (0,90);     
plot3(freqAxis,real(SpectDIFF{12}),imag(SpectDIFF{12}),'Color',[1 0.5 0] ); view (0,90);     
set(ax,'XDir','reverse');

