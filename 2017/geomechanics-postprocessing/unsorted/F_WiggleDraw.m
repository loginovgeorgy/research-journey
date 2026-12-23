function F_WiggleDraw(y,t,dt,jr,Axes,WiggleColor,Tag,func,FaceAlpha)
if nargin<9 || isempty(FaceAlpha)
    FaceAlpha = 1;
end
t1 = t;
yBase = 0;mean(y);
y1 = y - yBase;
y2 = [y1(1), y1(1:end-1)];
c2 = find(y1.*y2 < 0);
t1(c2) = t1(c2-1) - y1(c2-1)./(y1(c2) - y1(c2-1));

c3 = c2+(0:length(c2)-1);
c5 = 1:(length(t)+length(c2));
c5(c3) = [];
yy = zeros(max(c5),1);
tt = zeros(max(c5),1);
yy(c5) = y;yy(c3) = yBase;
tt(c5) = t;tt(c3) = t1(c2);

yy((yy - yBase <  0)) = 0;

tt = reshape(tt,[],1);
yy = reshape(yy,[],1);

yy = yy + jr;
tt = (tt-1)*dt;

%         tmpd = sortrows([tt yy],1);
%         yy = tmpd(:,2);tt = tmpd(:,1);
%         [tt, jtt] = unique(tt);
%         yy = yy(jtt);

yy(1) = jr+1e-6; yy(end)=jr+3e-6;
tt(1) = 0;

patch(tt,yy,WiggleColor,...
    'EdgeColor','none','FaceColor',WiggleColor,...
    'Parent',Axes,...
    'ButtonDownFcn',func,...
    'Tag',Tag,...
    'FaceAlpha',FaceAlpha);
end % of function F_WiggleDraw