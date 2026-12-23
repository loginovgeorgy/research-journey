clear all;close all
dirName = 'data';

dirResult = dir(dirName);
allDirs = dirResult;
% allDirs = dirResult([dirResult.isdir]);
allSubDirs = allDirs(3:end);
for i = 1:length(allSubDirs)
    thisDir = allSubDirs(i);
    thisDirName = thisDir.name;
%     tmp = strsplit(thisDirName,'___');
%     tmp1 = strsplit(tmp{1},'_');
%     A = ['_A' tmp1{2}(1:2)];
%     if length(tmp1) == 2
%         S = '_S30';
%     else
%         S = ['_S0' tmp1{3}(1)];
%     end
%     tmp1 = strsplit(tmp{2},'_');
%     R = ['_R' tmp1{1}];
%     C = ['_C' tmp1{2}];
%     M = ['_M' tmp1{3}];
%     Fix = ['___' tmp{3}];
%     
%         
%         newname = fullfile(dirName,['F00' A S R C M Fix]);
oldname = fullfile(dirName,thisDir.name);
newname = fullfile(dirName,[thisDir.name(1:end-4) '_.mat']);
movefile(oldname,newname);
%     changeDirNames(newname);
end