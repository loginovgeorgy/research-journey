function Model = F_RT_ISO_3D(Model,options)

if nargin<2 || isempty(options)
    options = optimoptions('fminunc','GradObj','on',...
        'Display','off','DerivativeCheck','off','Algorithm', 'quasi-newton');
end

Source = Model.Source;
Receiver = Model.Receiver;
Bound = Model.Bound;
Velocity = Model.Velocity;
NB = size(Bound,1);
NS = size(Source,1);
NR = size(Receiver,1);
waves = 2;
Time = zeros(NS*NR,waves);
Ray = cell(NS*NR,waves);
drdx  = zeros(NS*NR,waves);
drdy  = zeros(NS*NR,waves);
drdz  = zeros(NS*NR,waves);
Direction = zeros(NR*NS,3);

B=repmat(Receiver,1,1,NS);
C=permute(repmat(Source,1,1,NR),[3 2 1]);

RecAr=reshape((permute(B,[1 3 2])),[],3);
SouAr=reshape((permute(C,[1 3 2])),[],3);

% RecAr=Receiver;
% SouAr=repmat(Source,NR,1);
if NB == 0
    InitRay =  @(jSou,jRec,Bound) F_SingleRaySegment(jSou,jRec,Bound);
else
    InitRay = @(jSou,jRec,Bound) F_InitRay_3D(jSou,jRec,Bound);
end

for js = 1:NS*NR % sources loop
    jSou=SouAr(js,:);
    jRec=RecAr(js,:);
    [X0,jBound,jLays,TimeFunc] = InitRay(jSou,jRec,Bound);
    for jw=1:waves % waves loop
        Vel = Velocity(jLays,jw);
        [time,ray] = TimeFunc(jSou,jRec,Vel,X0,jBound,options);
        Time(js,jw) = time;
        Ray(js,jw) = {ray};
        R = (ray(2,:)-ray(1,:));
        drdx(js,jw) = R(1)/norm(R)/Vel(1);
        drdy(js,jw) = R(2)/norm(R)/Vel(1);
        drdz(js,jw) = R(3)/norm(R)/Vel(1);
    end % waves loop
    Direction(js,:) = F_dec2sph(jRec - jSou);
end % sources loop

Model.Time = Time;
Model.Ray = Ray;
Model.drdx = drdx;
Model.drdy = drdy;
Model.drdz = drdz;
Model.Direction = Direction;
end % F_RT_ISO_3D