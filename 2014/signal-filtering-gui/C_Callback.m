function C_Callback(CurrentObject,~)

switch get(CurrentObject,'Type')
    case 'uicontrol'
        CurrentObjectTag = strsplit(get(CurrentObject,'tag'),'_');
        switch get(CurrentObject,'Style')
            case 'slider'
                set(findobj('Tag',['figure' '_' 'Filter']),'CurrentObject',CurrentObject);
                txtObj = findobj('Tag',['uicontrol' '_' 'text' '_' CurrentObjectTag{3}]);
                set(txtObj,'string',[CurrentObjectTag{3} ' ' num2str(get(CurrentObject,'value'))]);
                
                SignalParameters = PropertiesGet('SignalParameters');
                ind = get(CurrentObject,'UserData');
                SignalParameters(ind) = get(CurrentObject,'value');
                PropertiesSet('SignalParameters',SignalParameters);
                
                YData = SignalCalculate();
                SignalPlot(YData);
%                 ZDataHalf = SpectraCalculate(YData);
%                 SpectraPlot(ZDataHalf)
                
            case 'popupmenu'
                TypeValue = get(CurrentObject,'value');
                TypeString = get(CurrentObject,'string');
                newType = TypeString{TypeValue};
                curType = PropertiesGet(CurrentObjectTag{3});
                if strcmp(curType,newType)
                    return;
                end
                PropertiesSet(CurrentObjectTag{3},newType);
                
                Element = strsplit(CurrentObjectTag{3},'Type');
                
                switch Element{1}
                    case 'Signal'
                        PropertiesSet('Signal_Func',str2func(['Signal_' newType]));
                        switch newType
                            case 'Chirplet'
                                NPar = 7;
                                
                            case 'Puzirev'
                                NPar = 5;
                                
                            case 'Berlage'
                                NPar = 4;
                                
                            case 'Ricker'
                                NPar = 3;
                        end
                        
                        Parameters = {'Amplitude';'f';'Tau';'Alpha';'Thetta';'Betta';'Gamma';};
                        visible(1:length(Parameters)) = {'off'};
                        visible(1:NPar) = {'on'};
                        
                        for k = 1:length(Parameters)
                            set(findobj('Tag',['uicontrol' '_' 'slider' '_' Parameters{k}]),'visible',visible{k});
                            set(findobj('Tag',['uicontrol' '_' 'text' '_' Parameters{k}]),'visible',visible{k});
                        end
                        
                        YData = SignalCalculate();
                        SignalPlot(YData);
%                         ZDataHalf = SpectraCalculate(YData);
%                         SpectraPlot(ZDataHalf)
                        
                    case 'Filter'
                        delete(findobj('-regexp','Tag',['line' '_' Element{1} '_' curType]));
                        switch newType
                            case 'BandPass'
                                xfp = [10 20 50 70];
                                
                            case 'LowPass'
                                xfp = [50 70];
                                
                            case 'HighPass'
                                xfp = [10 20];
                        end
%                         PropertiesSet('xfp',PropertiesGet('fn')*xfp/100);
%                         InitFilter;
%                         FiltSignal;
                        
                        
                end
            
        end
        
    case 'uimenu'
        CurrentObjectTag = strsplit(get(CurrentObject,'Tag'),'_');
        switch CurrentObjectTag{2}
            case 'Edit'
                
                txtObj = get(gcf,'CurrentObject');
                txtObjTag = strsplit(get(txtObj,'Tag'),'_');
                sldObj = findobj('Tag',['uicontrol' '_' 'slider' '_' txtObjTag{3}]);
                Min = get(sldObj,'Min');
                Max = get(sldObj,'Max');
                Band = [-1e10 1e10 -1e10 1e10];
                switch txtObjTag{3}
                    case 'Alpha'
                        
                    case 'Tau'
                        Band(1) = PropertiesGet('dt');
                        Band(2) = PropertiesGet('T')-Band(1);
                        Band(3) = 2*Band(1);
                        Band(4) = Band(2)+Band(1);
                        
                    case 'F'
                        Band(1) = PropertiesGet('dw');
                        Band(2) = PropertiesGet('fn')-Band(1);
                        Band(3) = 2*Band(1);
                        Band(4) = Band(2)+Band(1);
                        
                    case 'Gamma'
                        Band(1) = -10000;
                        Band(2) = 0;
                        Band(3) = 0;
                        Band(4) = 10000;
                        
                    otherwise
                        return;
                                                
%                     case 'Amplitude'
%                         Band(1) = 2*eps;
%                         Band(2) = 1-Band(1);
%                         Band(3) = 2*Band(1);
%                         Band(4) = Band(2)+Band(1);
                        
%                     case 'Thetta'
%                         Band(1) = 0;
%                         Band(2) = 2*pi-Band(1);
%                         Band(3) = 2*Band(1);
%                         Band(4) = Band(2)+Band(1);
%                         
%                     case 'Betta'
%                         Band(1) = -1;
%                         Band(2) = 0;
%                         Band(3) = 0;
%                         Band(4) = 1;
                        
                end
                
                [Min,Max] = SliderEdit(txtObjTag{3},[Min,Max],Band);
                
                Value = get(sldObj,'Value');
                if Value < Min || Value > Max
                    Value = mean([Min Max]);
                end
                
                set(sldObj,'Min',Min,'Max',Max,'Value',Value);
        end
        
        
        
end
end % of function C_ButtonDownFcn
