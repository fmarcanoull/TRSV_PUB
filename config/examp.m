function examp
global G_UI_COMPONENTS
global G_SPECT_DATA

warning('off','all');

ncomponents = 24;
    
datain = 'exampOS';
load ([datain '.mat']);
% 
% SE = G_UI_COMPONENTS.SIGNAL_STABILIZATION;
% SPS = G_SPECT_DATA.signal_proc_sum;
% SPC = G_SPECT_DATA.spectra_proc_sum;
% MWF = G_SPECT_DATA.MeanWeightbyframe;
% NW = G_SPECT_DATA.normal_weights;
% save ([datain '.mat'],'Sx','sz','SE','SPS','SPC','MWF','NW');
% return;

if ~isempty(G_UI_COMPONENTS)
    SE_OLD = G_UI_COMPONENTS.SIGNAL_STABILIZATION ;
end;

if ~isempty(G_SPECT_DATA)
    SPS_OLD = G_SPECT_DATA.signal_proc_sum ;
    SPC_OLD = G_SPECT_DATA.spectra_proc_sum ;
    MWF_OLD = G_SPECT_DATA.MeanWeightbyframe ;
    NW_OLD = G_SPECT_DATA.normal_weights;
end;

G_UI_COMPONENTS.SIGNAL_STABILIZATION = SE;
G_SPECT_DATA.signal_proc_sum = SPS;
G_SPECT_DATA.spectra_proc_sum = SPC;
G_SPECT_DATA.MeanWeightbyframe = MWF;
G_SPECT_DATA.normal_weights = NW;

load('filt.mat');


    PHF = 1.2;
    noisyrange = ceil(sz(1)*2/3):sz(1);
    
    BPFilt = A700_FM_Project_ngaussian(FL,FM,FBW,FC);   
     
    meanSxBefore = transp(squeeze(mean(permute(reshape(transp(Sx),[sz(1) sz(3) sz(2)]),[2 1 3]))));
    Sx2 = transp( reshape(permute(reshape(transp(Sx),sz),[1 3 2]),[sz(1) sz(2)*sz(3)]) );
    A=A525_FM_Project_acsobiro(Sx2,ncomponents);
    AM = A525_FM_Project_acsobiro(meanSxBefore,ncomponents);
    
    A2 = A713_FM_Project_PhaseUnwrapSmooth(A,sz,PHF);
    A2M = A713_FM_Project_PhaseUnwrapSmooth(AM,[sz(1) sz(2) 1],PHF);
    
    X = pinv(A)*Sx2;
    XM = pinv(AM)*meanSxBefore;
    
    SxAfter = A*X;
    SxMeanAfter = AM*XM;
    SxAfterUnwrap = A2*X;
    SxMeanAfterUnwrap = A2M*XM;
    
    meanSxMeanAfter = SxMeanAfter; % transp(squeeze(mean(permute(reshape(transp(SxAfter),[sz(1) sz(3) sz(2)]),[2 1 3]))));
    meanSxMeanAfterUnwrap= SxMeanAfterUnwrap; % transp(squeeze(mean(permute(reshape(transp(SxAfterUnwrap),[sz(1) sz(3) sz(2)]),[2 1 3]))));

    meanSxAfter = transp(squeeze(mean(permute(reshape(transp(SxAfter),[sz(1) sz(3) sz(2)]),[2 1 3]))));
    meanSxAfterUnwrap= transp(squeeze(mean(permute(reshape(transp(SxAfterUnwrap),[sz(1) sz(3) sz(2)]),[2 1 3]))));

  
    SxAfter =  transp(reshape(permute(reshape(transp(SxAfter),[sz(1) sz(3) sz(2)]),[1 3 2]),[sz(1)*sz(2) sz(3)]));
    SxMeanAfter =  transp(reshape(permute(reshape(transp(SxMeanAfter),[sz(1) 1 sz(2)]),[1 3 2]),[sz(1)*sz(2) 1]));
    
    signal_proc_SxAfter = reshape(mean(SxAfter),[sz(1) sz(2)]);
    signal_proc_SxMeanAfter = reshape(transp(SxMeanAfter),[sz(1) sz(2)]);
%     %G_SPECT_DATA.spectra_NMF = fftshift(fft(signal_proc,[],1),1);
%             AMPL = 4;
%         pulse_per_min_range = 50:90;
%         breath_per_min_range = 6:15;
%     phys_data_fname = G_UI_COMPONENTS.Events.PhysFile; 
%     sig = transp(real(G_SPECT_DATA.spectra_NMF));
%     mydata = U974_FM_Project_DRIFTER(phys_data_fname,sig,pulse_per_min_range,breath_per_min_range,AMPL);   
%     sig = transp(imag(G_SPECT_DATA.spectra_NMF));
%     myidata = U974_FM_Project_DRIFTER(phys_data_fname,sig,pulse_per_min_range,breath_per_min_range,AMPL);   
%     outsig = complex(transp(mydata.estimate+mydata.noise),transp(myidata.estimate+myidata.noise));
%     
    %%%%%%%%%%%%%%%%%%%% ECUALIZACION EN TIEMPO DE FRAMES. Post processing
    signal_proc_SxAfter = U645_FM_Project_Signal_Stabilization(signal_proc_SxAfter,sz,BPFilt,'frames');
    signal_proc_SxMeanAfter = U645_FM_Project_Signal_Stabilization(signal_proc_SxMeanAfter,sz,BPFilt,'frames');
    
    signal_proc_SxAfter = transp(signal_proc_SxAfter);
    signal_proc_SxMeanAfter = transp(signal_proc_SxMeanAfter);
    
    
    
G_UI_COMPONENTS.SIGNAL_STABILIZATION = SE_OLD;
G_SPECT_DATA.signal_proc_sum = SPS_OLD;
G_SPECT_DATA.spectra_proc_sum = SPC_OLD;
G_SPECT_DATA.MeanWeightbyframe = MWF_OLD;
G_SPECT_DATA.normal_weights = NW_OLD;
    
save([datain '_out.mat'],'meanSxBefore','meanSxAfter','meanSxAfterUnwrap','meanSxMeanAfter','meanSxMeanAfterUnwrap','signal_proc_SxAfter','signal_proc_SxMeanAfter');
    NN = 57 ; 

    myplots(100,datain,NN,'real');
    end




