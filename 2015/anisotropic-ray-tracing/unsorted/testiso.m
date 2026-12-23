clear all;close all;
[X,Y]=meshgrid(linspace(-5,5,40));
Z1 = sqrt(X.^2+Y.^2);
Z2=sqrt((X-2).^2+Y.^2);
[f1,f2]=(gradient(heaviside(Z1-2)));
[f11,f22]=(gradient(heaviside(Z2-2)));

f3=heaviside(abs(f1)+abs(f2));
f33=heaviside(abs(f11)+abs(f22));
f4=heaviside(f33+f3-2);
subplot(221)
imagesc(f3)
subplot(222)
imagesc(f33)
subplot(223)
imagesc(f3+f33)
subplot(224)
imagesc(f4)