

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

function [Data,t0]= Gen_SData(Nt,Rec,Sou,dt)

%%%%% Generate reseivers array
Nr = size(Rec,1);       % number of receivers

%%%%% dataset properties
v = 1000;
%%%%% signal properties
alpha = 100;             % bandwidth factor
beta = .5;              % symmetry coefficient (-1,1)
f = 50;                 % central frequency
gamma = 40;             % attenuation
tau = Nt*dt/2;          % origin time
%%%%% calculate seismic data

% t =  repmat((0:Nt-1)*dt,Nr,1)' - tau;
% strace = sum(single(exp(-alpha*(1-beta*tanh(t)).*(t.^2)).*cos(f*t+gamma*t.^2)),2);

t01 = sqrt(sum((Rec-repmat(Sou,Nr,1)).^2,2))./v;
t0 = t01 - min(t01) + tau;

t =  repmat((0:Nt-1)*dt,Nr,1)' - repmat(t0,1,Nt)' ;
Data = single(exp(-alpha*(1-beta*tanh(t)).*(t.^2)).*cos(f*t+gamma*t.^2));
