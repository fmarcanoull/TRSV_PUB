function myplots(fign,fn,NN,sw)
    load([fn '_out.mat']);

    myplot(fign,100,0.8,meanSxBefore,NN,[0 0 1],true,sw);
    myplot(fign,100,0.9,meanSxAfter,NN,[1 0 0],false,sw);
    myplot(fign,100,0.96,meanSxBefore,NN,[0 0.7 0],false,'real_movingav');
    %myplot(fign,100,0.3,meanSxAfterUnwrap,NN,[0 0.7 0],false,sw);
    myplot(fign,100,0.7,meanSxMeanAfter,NN,[0.6 0.1 0.2],false,sw);
    myplot(fign,100,0.75,meanSxAfter,NN,[1 0 1],false,'real_movingav');
    %myplot(fign,100,0.5,meanSxMeanAfterUnwrap,NN,[0.7 0.2 0.2],false,sw);
    %myplot(fign,100,0.6,signal_proc_SxAfter,NN,[0.3 0.5 0.4],false,sw);
    %myplot(fign,100,0.7,signal_proc_SxMeanAfter,NN,[0.8 0.2 0.5],false,sw);
end