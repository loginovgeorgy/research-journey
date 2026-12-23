clear variables;
close all force
data = load('nmo_009534.mat');
traces = data.traces;

filter_bp = [0 15 30 60];
dt = 0.002;

traces = detrend(traces,'constant');
traces = FiltSignal(traces, dt, filter_bp);
traces = traces((1:128) + 100,:);
traces = traces./repmat(max(abs(traces)), size(traces,1),1);
% plot(sum(traces,2))

% s0 = traces(:, ij);
%%
% imagesc(traces);colormap(redblue)
ij = 263;
% s0 = traces(:, ij);
s0 = sum(traces,2);
s0 = s0(1:53);
data = [];
for i = 1:360
    data = cat(2, data, xcorr(traces(:, i), s0));
end
%%
figure
dataf = FiltSignal(data, dt, [0 5 10 15]);
% dataf = filter(ones(20,1), 1, dataf);
t0 = floor(size(dataf,1)/2);
[~, ind] = max((dataf((-16:16) + t0,:)));
imagesc(dataf);hold on;
plot(1:360, ind+t0-32)
%%
time = ind - min(ind);
traces2 = zeros(size(traces));
for i =1:360
    traces2(:,i) = circshift(traces(:,i), -time(i));
end
figure
plot(sum(traces,2))
hold on
plot(sum(traces2,2))
%%
[ns, nr] = size(data);
nw = floor(ns/2) + 1;

spec = fftshift(fft(ifftshift(dataf)));
plot(sum(abs(spec),2))
%%
dataf1 = dataf(64 + (0:128), :);
data2 = [];

for i = 1:360
    data2 = cat(2, data2, xcorr(dataf1(:, i),dataf1(:, ij)));
end
%%
figure
[~, ind] = max((data2));
imagesc(data2);hold on;
plot(1:360, ind)

%%

ij = 263;
%%
dat07_1=traces; 
figure; hold on;
for ii=1:80
    plot(ii+4000000*dat07_1(:,ii))
end
axis tight; hold off;

cdat07_1=zeros(size(dat07_1,1)*2-1,360);
for ii=1:360
    cdat07_1(:,ii)=xcorr(dat07_1(:,ii),dat07_1(:,3));
    cdat07_1(:,ii)=cdat07_1(:,ii)/max(cdat07_1(:,ii));
end

figure; imagesc(cdat07_1);
axis tight; hold off;

cdat07_2=zeros(2*size(cdat07_1,1)-1,360);
for ii=1:360
    cdat07_2(:,ii)=xcorr(cdat07_1(:,ii),dat07_1(:,182));
    cdat07_2(:,ii)=cdat07_2(:,ii)/max(cdat07_2(:,ii));
end
figure; imagesc(cdat07_2(300:700,:));