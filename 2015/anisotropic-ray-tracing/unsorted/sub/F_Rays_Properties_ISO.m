function Model=F_Rays_Properties_ISO(Model)
B=repmat(Model.Reciever,1,1,size(Model.Source,1));
C=permute(repmat(Model.Source,1,1,size(Model.Reciever,1)),[3 2 1]);
D=reshape(squeeze(sqrt(sum((B-C).^2,2))),[],1);
Model.Time=[D./Model.Velocity(1), D./Model.Velocity(2)];

% C=repmat(C,size(B,1),1);
% D=(sqrt(sum((B-C).^2,2)));
% Time=[D./3; D./2];

Rec=reshape((permute(B,[1 3 2])),[],3);
% Sou=reshape(C,[],3);
Sou=reshape((permute(C,[1 3 2])),[],3);
Model.Tomo=[Sou(:,1:2),Rec(:,1:2),D./Model.Velocity(1),D./Model.Velocity(2)];
end