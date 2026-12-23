%%%% receiver contour;
clear variables;close all;
Nx = 1501;
Ny = 1501;
x0 = 0; % grid limit, meters
y0 = 0; % grid limit, meters
R = 50; % recevier contour radius, meters

Case0 = 1;
j_fr = 750;
k_fr0 = 599;
Nr = 402;
dx = 1;
dy = 1;
th = (linspace(0,360,Nr) - 180)*pi/180;
rX = R*sin(th) + j_fr;
rY = R*cos(th) + k_fr0;
% rX = R*sin(th);
% rY = R*cos(th);

data = [reshape(round(rX/dx),[],1) reshape(round(rY/dy),[],1) (1:length(th))'];
data = unique(data,'rows');
data = sortrows(data,3);
Nr = size(data,1);

switch Case0
    case 1
        XYi = reshape(permute(data(:,1:2),[2 1]),[],1);
        scatter(XYi(1:2:end),XYi(2:2:end),5,1:Nr,'filled');
    case 2
        XYi = reshape(data(:,1:2),[],1);
        scatter(XYi(1:Nr),XYi(Nr+1:end),5,1:Nr,'filled');
end
colormap(hot)
axis equal tight


filename = ['contour' num2str(Case0) '_' num2str(R) 'of' num2str(Nx) '.txt'];
% filename = ['contour1_500of1501.txt'];
fid = fopen(filename,'w');
fprintf(fid,'%.f\n',XYi);
fclose('all');
% scatter(XYi(1:180),XYi(181:end),5,1:180,'filled');
% % % % % % plot if needed
% % % plot(rX/dx,rY/dy,'.-r'); hold on;
% plot(data(:,1),data(:,2),'-sb')
% % % axis equal;
% % % 
% % % set(gca,'xticklabel','','yticklabel','',...
% % %     'xtick',(1:Nx),'ytick',(1:Ny),...
% % %     'xlim',[1 Nx],'ylim',[1 Ny])
% % % legend('Original','Fit to grid')
% % % grid on;
