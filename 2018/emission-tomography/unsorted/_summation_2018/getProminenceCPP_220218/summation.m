function stack = summation(Data,timeInput,weightInput)
if size(weightInput,2) == 1
    weightInput = repmat(weightInput, 1, size(timeInput, 2));
end
% mex getProminenceCPP.cpp c_summationCPU.cpp COMPFLAGS="/openmp $COMPFLAGS"
[~,~,stack] = getProminenceCPP(...
    single(Data),...            %data 
    int32(timeInput),...        % times
    int32(size(timeInput,2)),... % number of sources
    int32(size(Data,2)),...     % number of receivers
    int32(size(Data,1)),...     % number of samples
    int32(size(Data,2)),... % number receivers per patch
    int32(1),... %avarage window
    int32(0),... %type: 0 - orig, 1 - **2, 2 - abs
    single(weightInput)); %moment
stack = double(stack);
% p = prominence(s);
% p = sum(stack - repmat(min(stack), size(stack,1),1)) ./ (max(abs(stack)) - min(abs(stack)));

% p1 = reshape(p,70,48);
% contourf(p1)