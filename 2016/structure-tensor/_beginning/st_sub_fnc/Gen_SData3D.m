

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

function [out,Data,strace,dx3,x3]= Gen_SData3D(Nt,X,Y,Sou)

%%%%% Generate reseivers array
% X = reshape(X,1,[]);
% Y = reshape(Y,1,[]);
nx = length(X);
ny = length(Y);

%%%%% dataset properties
% Nt = 10000;              % number of samples
dt = .002;              % time sample, seconds
v = 3000;               % velocity meteres per second

%%%%% signal properties
alpha = 10;             % bandwidth factor
beta = .5;              % symmetry coefficient (-1,1)
f = 40;                 % central frequency
gamma = 40;             % attenuation

% alpha = 1000;         % bandwidth factor
% beta = .0;            % symmetry coefficient (-1,1)
% f = 40;               % central frequency
% gamma = 0;            % attenuation

%%%%% source properties
% Sou = [0 0 1500];       % location
% tau = Nt*dt/2;          % origin time
tau = 0;                % origin time

%%%%% calculate seismic data
Data = zeros(ny,nx,Nt);
strace = zeros(Nt,1);
for jy = 1:ny
    for jx = 1:nx
        
        t = ((0:Nt-1)*dt)' - tau;
        tmp = reshape(single(exp(-alpha*(1-beta*tanh(t)).*(t.^2)).*cos(f*t+gamma*t.^2)),[],1);
        strace = strace + tmp;
        t0 = sqrt(sum(([X(jx) Y(jy) 0]-Sou).^2))./v;
        t = ((0:Nt-1)*dt)' - t0 - tau;
        tmp = reshape(single(exp(-alpha*(1-beta*tanh(t)).*(t.^2)).*cos(f*t+gamma*t.^2)),[],1);
        Data(jy,jx,:) = tmp;
        
    end
end
dx3 = v*dt;
x3 = ((0:Nt-1)*dt)*v;
out=1;