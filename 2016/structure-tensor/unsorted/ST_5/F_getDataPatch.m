function dataPatch = F_getDataPatch(PartialStack,dataPatch)

%%% quality factor
qualityIndicatorL = PartialStack.Lambda1(:)./(PartialStack.Lambda3(:) + 2*eps);

Px = PartialStack.Px(:);
Py = PartialStack.Py(:);


[~, l] = max(PartialStack.fullStack(:,1));
jtemp = (0:PartialStack.np-1)*PartialStack.nt;
jtemp = jtemp(:) + l + reshape(PartialStack.Tau(:,1),[],1) - PartialStack.sampleFlatten;
data = PartialStack.PartialStack(:);

dataPatch.patchAmplitude = reshape(data(jtemp),1,[]);
dataPatch.slowness = [reshape(Px(jtemp),1,[]);reshape(Py(jtemp),1,[])];

dataPatch.RelativeTravelTimes = PartialStack.Tau(:,1);

dataPatch.qualityIndicatorL = reshape(qualityIndicatorL(jtemp),1,[]);
dataPatch.qualityIndicatorP = reshape(PartialStack.prominence(:,1),1,[]);
dataPatch.qualityIndicatorO = reshape(PartialStack.Outliers(:,1),1,[]);
dataPatch.qualityIndicatorT = reshape(std(PartialStack.Tau,1,2),1,[]);


end