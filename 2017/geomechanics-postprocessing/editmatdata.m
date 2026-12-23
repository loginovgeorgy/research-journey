function editmatdata

GeneralPath  = 'data';
% GeneralPath  = 'data';
FilePath = struct2cell(dir(fullfile(GeneralPath,'*.mat')))';


tmpFilesList = cellfun(@(x) strsplit(x,'___'),FilePath(:,1),'uni',false);
tmpFilesList = reshape([tmpFilesList{:}],3,[])';
indx = ismember(tmpFilesList(:,3),'Radius_200.mat');
% tmpFilesList = tmpFilesList(indx,:);
FilePath = FilePath(indx,:);

for CurrentFileNumber = 1:length(FilePath)
    CurrentFileName = fullfile(GeneralPath,FilePath{CurrentFileNumber,1});
    tmp = load(CurrentFileName);
    Model = tmp.Model;
    
    Model.TimeVp = (Model.Radius*10/Model.Media.Vp0) + [0    0.0790    2*0.0790] -0.0520;
    Model.TimeVs = (Model.Radius*10/Model.Media.Vs0) + [0    0.0790    2*0.0790] -0.0520;
    save(fullfile(GeneralPath,FilePath{CurrentFileNumber,1}),'Model')
end