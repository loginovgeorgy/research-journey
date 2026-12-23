function Model = F_RT_ISO_2D(Model,options)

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

Time = zeros(NS*NR,2);
Ray = cell(NS*NR,2);
% dRay  = cell(NS*NR,2);
% Direction = zeros(NR*NS,2);

B=repmat(Receiver,1,1,NS);
C=permute(repmat(Source,1,1,NR),[3 2 1]);

RecAr=reshape((permute(B,[1 3 2])),[],2);
SouAr=reshape((permute(C,[1 3 2])),[],2);

if NB == 0
    InitRay =  @(jSou,jRec,Bound) F_SingleRaySegment(jSou,jRec,Bound);
else
    InitRay = @(jSou,jRec,Bound) F_InitRay_2D(jSou,jRec,Bound);
end


parfor js = 1:NS*NR % sources loop
    disp(['>>> ' num2str(js) ' from ' num2str(NS*NR)])
    jSou=SouAr(js,:);
    jRec=RecAr(js,:);
    [X0,jBound,jLays,TimeFunc] = InitRay(jSou,jRec,Bound);
    for jw=1:2 % waves loop
        Vel = Velocity(jLays,jw);
        [time,ray] = TimeFunc(jSou,jRec,Vel,X0,jBound,options);
        Time(js,jw) = time;
        Ray(js,jw) = {ray};
%         dRay(js,jw) = {dray};
    end % waves loop
%     Direction(js,:) = F_dec2pol(jRec - jSou);
end % sources loop

Model.Time = Time;
Model.Ray = Ray;
% Model.dRay = dRay;
% Model.Direction = Direction;
end % F_RT_ISO_