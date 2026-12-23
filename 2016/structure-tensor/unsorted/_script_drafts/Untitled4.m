clear variables;close all;
load('Stack.mat')
% 
Rec = receiverCoordinates'*.3048;
Rec(:,1) = Rec(:,1) - mean(Rec(:,1));
Rec(:,2) = Rec(:,2) - mean(Rec(:,2));
d = Rec(1:48:end,1:2);
% d(:,1) = d(:,1) - d(1,1);
% d(:,2) = d(:,2) - d(1,2);
% d = Rec(1:48,1:2);

Z = Time-min(Time);
% d(:,1) = max(Time)*d(:,1)/max(abs(d(:,1)));
% d(:,2) = max(Time)*d(:,2)/max(abs(d(:,2)));
d = sortrows(d,2);
X = d(:,1);
Y = d(:,2);


% [X,Y]=meshgrid(linspace(-100,100,11));

% a = 1;b=1;c=1;
% Z = sqrt(1 + (X.^2)/(a^2) + (Y.^2)/(b^2))*(c^2);

plot(X,Y,'^k');hold on;
plot3(X,Y,Z,'or');hold on;
% surf(X,Y,Z,'edgecolor',[.5 .5 .5],'facecolor','none');hold on;
% U = c*X./(a*sqrt(1 + (X.^2)/a + (Y.^2)/b));
% v = c*Y./(b*sqrt(1 + (X.^2)/a + (Y.^2)/b));
% U = -X./(a^2);
% V = -Y./(b^2);
% W = Z./(c^2);
% quiver3(X,Y,Z,U,V,W)
axis equal
% Z2 = (1-X.*U - Y.*V)./W;

% surf(X,Y,Z2,'edgecolor',[0 .5 .5],'facecolor','none');hold on;
% plot3(X,Y,Z,'ob');hold on;