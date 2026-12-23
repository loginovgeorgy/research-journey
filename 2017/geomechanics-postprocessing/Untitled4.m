%%%% receiver contour;
clear variables;close all;
Nx = 1501;
Ny = 1501;
x0 = 0; % grid limit, meters
y0 = 0; % grid limit, meters
R = [25 50 100 150 200]; % recevier contour radius, meters

j_fr = 750;
k_fr0 = 599;
data = [];
for j = 1:length(R)
%     tmp = [...
%         (0:(R(j)-1))' 0*ones(R(j),1);...
%         0*ones(R(j)-2,1) (1:(R(j)-2))';...
%         R(j)*ones(R(j)-2,1) ((R(j)-2):-1:1)';...
%         ((R(j)-1):-1:0)' R(j)*ones(R(j),1)];
    tmp = [...
        (1:R(j))' ones(R(j),1);...
        R(j)*ones(R(j),1) (1:R(j))';...
        (R(j):-1:1)' R(j)*ones(R(j),1);...
        ones(R(j),1) (R(j):-1:1)'];
    tmp(:,1) = tmp(:,1) - round(R(j)/2);
    tmp(:,2) = tmp(:,2) - round(R(j)/2);
    data = [data; tmp];
end
data(:,1) = data(:,1) - 1 + j_fr;
data(:,2) = data(:,2) - 1 + j_fr;
plot(data(:,1),data(:,2))
axis square

filename = 'contour_square.txt';
fid = fopen(filename,'w');
fprintf(fid,'%.f\n',reshape(data',[],1));
fclose('all');
