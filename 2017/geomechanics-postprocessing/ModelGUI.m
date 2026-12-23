function varargout = ModelGUI(varargin)
% MODELGUI MATLAB code for ModelGUI.fig
%      MODELGUI, by itself, creates a new MODELGUI or raises the existing
%      singleton*.
%
%      H = MODELGUI returns the handle to a new MODELGUI or the handle to
%      the existing singleton*.
%
%      MODELGUI('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in MODELGUI.M with the given input arguments.
%
%      MODELGUI('Property','Value',...) creates a new MODELGUI or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before ModelGUI_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to ModelGUI_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help ModelGUI

% Last Modified by GUIDE v2.5 17-Feb-2017 16:55:23

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @ModelGUI_OpeningFcn, ...
                   'gui_OutputFcn',  @ModelGUI_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before ModelGUI is made visible.
function ModelGUI_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to ModelGUI (see VARARGIN)

% Choose default command line output for ModelGUI
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes ModelGUI wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = ModelGUI_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% --- Executes on selection change in popupmenu_OType.
function popupmenu_OType_Callback(hObject, eventdata, handles)
% hObject    handle to popupmenu_OType (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns popupmenu_OType contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popupmenu_OType


% --- Executes during object creation, after setting all properties.
function popupmenu_OType_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu_OType (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on selection change in popupmenu_Optimization.
function popupmenu_Optimization_Callback(hObject, eventdata, handles)
% hObject    handle to popupmenu_Optimization (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns popupmenu_Optimization contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popupmenu_Optimization


% --- Executes during object creation, after setting all properties.
function popupmenu_Optimization_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu_Optimization (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in checkbox_Pwave.
function checkbox_Pwave_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox_Pwave (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox_Pwave


% --- Executes on button press in checkbox_SWave.
function checkbox_SWave_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox_SWave (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox_SWave


% --- Executes on button press in Inversion.
function Inversion_Callback(hObject, eventdata, handles)
% hObject    handle to Inversion (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)



function Edit_ISO_Callback(hObject, eventdata, handles)
% hObject    handle to Edit_ISO (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of Edit_ISO as text
%        str2double(get(hObject,'String')) returns contents of Edit_ISO as a double


% --- Executes during object creation, after setting all properties.
function Edit_ISO_CreateFcn(hObject, eventdata, handles)
% hObject    handle to Edit_ISO (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function Edit_K_Callback(hObject, eventdata, handles)
% hObject    handle to Edit_K (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of Edit_K as text
%        str2double(get(hObject,'String')) returns contents of Edit_K as a double


% --- Executes during object creation, after setting all properties.
function Edit_K_CreateFcn(hObject, eventdata, handles)
% hObject    handle to Edit_K (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function Edit_Mu_Callback(hObject, eventdata, handles)
% hObject    handle to Edit_Mu (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of Edit_Mu as text
%        str2double(get(hObject,'String')) returns contents of Edit_Mu as a double


% --- Executes during object creation, after setting all properties.
function Edit_Mu_CreateFcn(hObject, eventdata, handles)
% hObject    handle to Edit_Mu (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function Edit_Rho_Callback(hObject, eventdata, handles)
% hObject    handle to Edit_Rho (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of Edit_Rho as text
%        str2double(get(hObject,'String')) returns contents of Edit_Rho as a double


% --- Executes during object creation, after setting all properties.
function Edit_Rho_CreateFcn(hObject, eventdata, handles)
% hObject    handle to Edit_Rho (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in Check_ApplyDetrend.
function Check_ApplyDetrend_Callback(hObject, eventdata, handles)
% hObject    handle to Check_ApplyDetrend (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of Check_ApplyDetrend



function Edit_Receivers_Callback(hObject, eventdata, handles)
% hObject    handle to Edit_Receivers (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of Edit_Receivers as text
%        str2double(get(hObject,'String')) returns contents of Edit_Receivers as a double


% --- Executes during object creation, after setting all properties.
function Edit_Receivers_CreateFcn(hObject, eventdata, handles)
% hObject    handle to Edit_Receivers (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on selection change in popupmenu_Filter.
function popupmenu_Filter_Callback(hObject, eventdata, handles)
% hObject    handle to popupmenu_Filter (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns popupmenu_Filter contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popupmenu_Filter


% --- Executes during object creation, after setting all properties.
function popupmenu_Filter_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu_Filter (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function Edit_Smoothing_Callback(hObject, eventdata, handles)
% hObject    handle to Edit_Smoothing (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of Edit_Smoothing as text
%        str2double(get(hObject,'String')) returns contents of Edit_Smoothing as a double


% --- Executes during object creation, after setting all properties.
function Edit_Smoothing_CreateFcn(hObject, eventdata, handles)
% hObject    handle to Edit_Smoothing (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end
