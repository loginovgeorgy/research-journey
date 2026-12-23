%% Filtering function 
% Filter - input filter
% SDataIn - Input data
%
% %% written in one row:
% Filter = repmat(Filter,1,size(SDataIn,2)); % Matrix operation
% SDataIn_Spec = fftshift(fft(ifftshift(SDataIn)));
% SDataOut = real(ifftshift(ifft(ifftshift(SDataIn_Spec.*Filter))))
%
% G_Loginov 04.05.2015
function SDataOut=F_Filt_SData(SDataIn,Filter)
if size(Filter,1)~=size(SDataIn,1);
    disp('Wrong Filter length');
    return;
end
SDataOut=real(ifftshift(ifft(ifftshift(fftshift(fft(ifftshift(SDataIn))).*repmat(Filter,1,size(SDataIn,2))))));
end