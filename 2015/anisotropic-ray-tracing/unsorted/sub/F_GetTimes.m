function [TimeP,TimeSH,TimeSV]=F_GetTimes(Model)
if strcmp(Model.key,'ISO')
    TimeP=[(squeeze(Model.Time(1,:,:))) Model.Reciever(:,3)];
    TimeSH=[(squeeze(Model.Time(2,:,:))) Model.Reciever(:,3)];
    TimeSV=[];
else
    TimeP=[cell2mat(squeeze(Model.Time(1,:,:,1))) Model.Reciever(:,3)];
    TimeSH=[cell2mat(squeeze(Model.Time(3,1,:,1))) Model.Reciever(:,3)];
    NumR=size(Model.Reciever,1);
    TimeSV0=reshape(cell2mat((squeeze(Model.Time(2,1,:,:)))),1,NumR*3)';
    FrontSV=reshape(cell2mat((squeeze(Model.Front(2,1,:,:)))),1,NumR*3)';
    TimeSV=([TimeSV0 repmat(Model.Reciever(:,3),3,1) FrontSV]);
    TimeSV=(sortrows(unique(TimeSV,'rows'),3));
end
