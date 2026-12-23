function DataOut = FilterSmoothing1D(DataIn,wsize)
Filter = ones(wsize,1);
DataOut = circshift(filter(Filter,1, DataIn),-round(wsize/2));
DataOut(end-round(wsize/2)+1:end,:) = 0;