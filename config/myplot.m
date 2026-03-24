function myplot(fig,x,y,s,NN,col,cle,sw)

    figure(fig);
    if cle; clf; end;
    hold on

    a = 1;
    d = 5;
    b = repmat(1/d,[1 d]);
    switch sw
        case 'real'
            Sig = real(fftshift(fft(s(NN,:))));
        case 'imag'
            Sig = imag(fftshift(fft(s(NN,:))));
        case 'real_movingav'
            Sig = real(fftshift(fft(s(NN,:))));
            Sig = filter(b,a,Sig); 
            Sig = Sig(ceil(d/2):end);
            Sig((end+1):(end+d))= 0;
        case 'imag_movingav'
            Sig = imag(fftshift(fft(s(NN,:))));            
            Sig = filter(b,a,Sig); 
            Sig = Sig(ceil(d/2):end);
            Sig((end+1):(end+d))= 0;
    end;
    
    
    ns = Sig(3000:end);
    Sig = Sig(2100:2500);
    plot(Sig/max(Sig),'Color',col);
    text(x,y,['SNR = ' num2str(10*log10((norm(Sig)^2/length(Sig))/(norm(ns)^2/length(ns))))],'Color',col)


    hold off
end
