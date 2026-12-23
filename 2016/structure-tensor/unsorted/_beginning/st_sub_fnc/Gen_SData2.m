

%%%%% Generate receivers array and seismic data files
%%% script creates bin-files of receiver array and seismograms
%%%
%%% The receiver array file constructed as a row: [x1, y1, z1, x2, y2, z2, ... , xn, yn, zn]
%%% where [xi,yi,zi] - receiver location
%%%
%%% The seismic data file constructed as a row: [A11, A21, ... , As1, A12, A22, ..., As2, ..., A1r, A2r, ..., Asr]
%%% where Asr is a amplitude value at: s - sample number, r - receiver number
%%%
%%%%% script includes description of:
%%% receiver array
%%% dataset properties
%%% signal properties
%%% source properties

% nn - length of sub-array; Nr=nn*nn - overall number of receivers
% Nt - number of samples in one trace 

function [x2,Data,ind,dt,t0,v]= Gen_SData2(Nt,X,Y,Z,Sou,tau0)

%%%%% Generate reseivers array
X = reshape(X,1,[]);
Y = reshape(Y,1,[]);
Z = reshape(Z,1,[]);

Rec = single([X; Y; Z]);
Nr = size(Rec,2);       % number of receivers

%%%%% dataset properties
% Nt = 10000;              % number of samples
dt = .002;              % time sample, seconds
% v = 4000;               % velocity meteres per second
v = 400;
%%%%% signal properties
alpha = 100;             % bandwidth factor
beta = .5;              % symmetry coefficient (-1,1)
f = 50;                 % central frequency
gamma = 40;             % attenuation

% alpha = 1000;         % bandwidth factor
% beta = .0;            % symmetry coefficient (-1,1)
% f = 40;               % central frequency
% gamma = 0;            % attenuation

%%%%% source properties
% Sou = [0 0 1500];       % location
tau = Nt*dt/2;          % origin time
% tau = 0;                % origin time

if nargin<6 || isempty(tau0)
else
    tau = tau0;
end
%%%%% calculate seismic data

% t =  repmat((0:Nt-1)*dt,Nr,1)' - tau;
% strace = sum(single(exp(-alpha*(1-beta*tanh(t)).*(t.^2)).*cos(f*t+gamma*t.^2)),2);

t01 = sqrt(sum((Rec'-repmat(Sou,Nr,1)).^2,2))./v;
% t0 = t01;
t0 = t01 - min(t01) + tau;

t =  repmat((0:Nt-1)*dt,Nr,1)' - repmat(t0,1,Nt)' ;
Data = single(exp(-alpha*(1-beta*tanh(t)).*(t.^2)).*cos(f*t+gamma*t.^2));

% ind = round((t01)/dt);
ind = t01;
% ind = ind-min(ind);
%%%%% write receivers array to file
% save('Experiment_Data','Rec','Sou','Data')
x2 = (0:Nt-1)*dt*v;
%%%%% write noise-free data to file

%%%%% write noisy data (medium) to file
% NSR = 1;                % noise to signal ration
% Data1 = Data + NSR*randn(size(Data))/max(abs(Data(:)));
% 
% fileID = fopen('Data_noise_medi.bin','w');
% fwrite(fileID,Data1(:),'float');
% fclose(fileID);

%%%%% write noisy data (high) to file
% NSR = 3;                % noise to signal ration
% Data1 = Data + NSR*randn(size(Data))/max(abs(Data(:)));
% 
% fileID = fopen('Data_noise_high.bin','w');
% fwrite(fileID,Data1(:),'float');
% fclose(fileID);

out=1;