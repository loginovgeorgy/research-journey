function Model = ReadModelFromFiles(path)
phi = importdata(fullfile(path,'PhiAng.txt'));
n=sqrt(length(phi)/3);
phi = reshape(phi,3,[]);
Model.phi=reshape(phi',n,n,3);

thetta = importdata(fullfile(path,'ThetaAng.txt'));
thetta = reshape(thetta,3,[]);
Model.thetta=reshape(thetta',n,n,3);

Velray = importdata(fullfile(path,'RayVelocity.txt'));
Velray = reshape(Velray,3,[]);
Model.Velray=reshape(Velray',n,n,3);

Model.alpha=linspace(0,3.14,n);
Model.beta=linspace(0,3.14,n);
Model.N=n;