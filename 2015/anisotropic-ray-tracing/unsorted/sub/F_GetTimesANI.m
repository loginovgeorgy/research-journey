function [TimeP1,TimeSV1,TimeSH1]=F_GetTimesANI(Model)
TimeP1=cell2mat(squeeze(Model.Time(1,1,:,1)));
% FrontP=cell2mat((squeeze(Model.Front(1,1,:,1))));
TimeSV0=cell2mat((squeeze(Model.Time(2,1,:,:))));
FrontSV=cell2mat((squeeze(Model.Front(2,1,:,:))));
TimeSH1=cell2mat(squeeze(Model.Time(3,1,:,1)));
% FrontSH=cell2mat((squeeze(Model.Front(3,1,:,1))));
NumR=size(Model.Reciever,1);
% TimeP=reshape(TimeP0,1,NumR*3)';
% TimeP=([TimeP repmat(Model.Reciever',3,1) reshape(FrontP,1,NumR*3)']);
% TimeP=([TimeP reshape(FrontP,1,NumR*3)']);
% TimeP1=sortrows(TimeP,2);

TimeSV=reshape(TimeSV0,1,NumR*3)';
TimeSV=([TimeSV repmat(Model.Reciever(:,3),3,1) reshape(FrontSV,1,NumR*3)']);
% TimeSV=([TimeSV reshape(FrontSV,1,NumR*3)']);
TimeSV1=sortrows(TimeSV,3);
% 
% TimeSH=reshape(TimeSH0,1,NumR*3)';
% % TimeSH=([TimeSH repmat(Model.Reciever',3,1) reshape(FrontSH,1,NumR*3)']);
% TimeSH=([TimeSH reshape(FrontSH,1,NumR*3)']);
% TimeSH1=sortrows(TimeSH,2);