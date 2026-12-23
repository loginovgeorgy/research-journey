%% Reject filter biulder
%
%
%
% GLoginov 04.05.2015

function [SData_Filter,df,point,Band]=F_Build_Filter(TN,dt,Hz)

if length(Hz)~=4
    disp('Filter must be 4 positive numerical elements length vector');
    SData_Filter=nan;
    df=nan;
    point=nan;
    return;
end
if sum(Hz-sort(Hz))~=0
    disp('Wrong order. Borders are sorted');
    Hz=sort(Hz);
end

df=1/(TN*dt/1000);
fN=1000/2/dt;
if mod(TN,2)==1;zerof=[];point=1;else zerof=0;point=0;end
Hz=(ceil(Hz/df));
Hz=(Hz>=1).*Hz+(Hz<1);
Hz0=(Hz(1));
Hz1=(Hz(2));
Hz2=(Hz(3));
Hz3=(Hz(4));


Hz0=(Hz0>=0)*Hz0;
Hz3=(Hz3<=(fN-df))*Hz3+(Hz3>fN-df)*(fN-df);
Hz1=(Hz1>=Hz0)*Hz1;
Hz2=(Hz2<=Hz3)*Hz2;
Hz2=(Hz2<=Hz1)*Hz1+(Hz2>Hz1)*Hz2;


SData_Filter=zeros(ceil(TN/2),1);
SData_Filter(int16(Hz0:Hz1))=linspace(0,1,length(Hz0:Hz1));
SData_Filter(int16(Hz1:Hz2))=1;
SData_Filter(int16(Hz2:Hz3))=linspace(1,0,length(Hz2:Hz3));

SData_Filter=[flipud(SData_Filter(2:end));zerof;SData_Filter];
Band=[Hz0 Hz1 Hz2 Hz3];
end