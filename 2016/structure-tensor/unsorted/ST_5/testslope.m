clear variables;close all
load('R.mat');

dt = .002;
Nt = 2048;
t = linspace(0,1,Nt);
dt = t(2);

freq = 10;
sigma = 200;
ny = 4;
nt = length(t);
nx = 12;
vel = 500;

PatchRecUV = R*t(end)/max(abs(R(:)));
% PatchRecUV = R;
signal = @(t,freq,t0) sin((t-t0)*pi*2*freq).*(t>=t0).*(t<=(t0+2/freq));
xx = PatchRecUV(:,1);yy = PatchRecUV(:,2);


alpha = linspace(0,90,180);
aphi = linspace(0,90,180);
dstack = zeros(180,180);
dhod = zeros(180,180);
dlam = zeros(180,180);
dtau = zeros(180,180);
dzdx = zeros(180,180);
dzdy = zeros(180,180);
for jal = 1:180
    for jph = 1:180
        phi = aphi(jph);
        al = alpha(jal);
        
        n = [sin(al*pi/180)*sin(phi*pi/180) cos(al*pi/180)*sin(phi*pi/180) cos(phi*pi/180)];
        zz = (-PatchRecUV(:,1)*n(1)/n(3)-PatchRecUV(:,2)*n(2)/n(3));
        timecurve = ((zz-min(zz)))+t(end)/4;
        xlin2 = linspace(min(xx),max(xx),12);
        ylin2 = linspace(min(yy),max(yy),4);
        [X2,Y2] = meshgrid(xlin2,ylin2);
        Z2 = griddata(xx,yy,zz,X2,Y2,'cubic');
        
        PatchTraces = zeros(length(t),length(timecurve));
        for k=1:length(timecurve)
            PatchTraces(:,k) = signal(t,freq,timecurve(k));
            %     alpha = 100;beta = .5;freq = 60;gamma = 40;
            %     tau = t - timecurve(k);
            %     PatchTraces(:,k) = single(exp(-alpha*(1-beta*tanh(tau)).*(tau.^2)).*cos(freq*tau+gamma*tau.^2));
        end
        PatchTraces = PatchTraces + rand(size(PatchTraces))*max(abs(PatchTraces(:)))*.00001;
        
        [PatchStack,lam1,lam2,lam3,Patch_dx,Patch_dy,Patch_dt,PatchStackPlane,dx,dy] =...
            F_getPatchStack(PatchTraces,PatchRecUV,nx,ny,nt,dt,sigma);
        [dzdx,dzdy] = (gradient(Z2,dx,dy));
        dzdx = abs(dzdx); dzdy = abs(dzdy);
        dzdx(isnan(dzdx)) = 0;
        dzdy(isnan(dzdy)) = 0;
        [~,ind] = max(lam1);
        ind = ind-5;
        
        timecurve = round((timecurve - median(timecurve))/dt);
        Stack_MO = zeros(nt,1);
        for k = 1:48
            tmp = reshape(PatchTraces(:,k),[],1);
            tmp = circshift(tmp,-round(timecurve(k)));
            Stack_MO = tmp + Stack_MO;
        end
        Sttime = PatchStackPlane(ind,:);
        
        dstack(jal,jph) = sum((Stack_MO(:)-PatchStack(:)).^2);
        dhod(jal,jph) = sum((Sttime(:)/dt-timecurve(:)).^2);
        dlam(jal,jph) = max(lam1(:));
        dzdy(jal,jph) = max(dzdy(:));
        dzdx(jal,jph) = max(dzdx(:));
        disp([al phi])
    end
end
save('stability_180','dstack','dhod','dlam','dzdx','dzdy','freq','alpha','aphi');
%
% subplot(1,4,[1 3])
% imagesc(PatchTraces);colormap(gray);hold on;
% 
% plot(ind+(Sttime)/dt,'b')
% plot(ind+(timecurve),'r')
% set(gca,'ydir','normal')
% subplot(1,4,4)
% plot(PatchStack,1:length(t),'b');hold on;
% plot(Stack_MO,1:length(t),'r');
% axis tight

