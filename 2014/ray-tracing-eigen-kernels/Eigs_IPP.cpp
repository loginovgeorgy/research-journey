#include<iostream>
#include<mkl.h>
#include <fstream>
#include<ipp.h>
using namespace std;

int main(){
	double time_st = dsecnd();
	double d_alfa=0,d_betta=0;
	//double Cij[6][6];
	//ifstream f_Cij("matrix_Cij.txt");

	//for (int i = 0; i < 6; i++){
	//	for (int j = 0; j < 6; j++){
	//		f_Cij >> Cij[i][j];
	//	}
	//}
	//f_Cij >> d_alfa;	
	double Cij[6][6]={
		6.7276,	1.3276,	-1.15801282058808,	0,	0,	0,
		1.3276,	6.7276,	-1.15801282058808,	0,	0,	0,
		-1.15801282058808,	-1.15801282058808,	4.84000000000000,	0,	0,	0,
		0,	0,	0,	2.250,	0,	0,
		0,	0,	0,	0,	2.25,	0,
		0,	0,	0,	0,	0,	2.7};
	d_alfa=d_betta=.001;
	int nalfa,nbetta,count,na,nb, i,j,k,l,qq,pp;
	double n[3];

	double *alfa,*betta;
	double tmp, sth[1]={0},sphi[1]={0},cth[1]={0},cphi[1]={0};
	
	for(nalfa=0;nalfa*d_alfa<=3.14;nalfa++){
	};
	for(nbetta=0;nbetta*d_betta<=3.14;nbetta++){
	};

	alfa=new double[nalfa];
	betta=new double[nbetta];

	tmp=0;
	for(i=0;i<nalfa;i++){
		alfa[i]=tmp;
		tmp+=d_alfa;
	};
	tmp=0;
	for(i=0;i<nbetta;i++){
		betta[i]=tmp;
		tmp+=d_betta;
	};

	Ipp64f *CubeGG;
	CubeGG=new Ipp64f[nalfa*nbetta*9];

	for(i=0;i<nalfa*nbetta*9;i++){
		CubeGG[i]=0;
	};

	for(na=0;na<nalfa;na++)
	{
		for(nb=0;nb<nbetta;nb++)
		{
			vdSin(1,&betta[nb],sth);
			vdSin(1,&alfa[na],sphi);
			vdCos(1,&betta[nb],cth);
			vdCos(1,&alfa[na],cphi);
			n[0]=*sth * *cphi;
			n[1]=*sth * *sphi;
			n[2]=*cth;

			for(i=1;i<4;++i)
			{
				for(j=1;j<4;j++)
				{
					for(k=1;k<4;k++)
					{
						for(l=1;l<4;l++)
						{
							pp=i*(i==j)+(9-i-j)*(1-(i==j));
							qq=k*(k==l)+(9-k-l)*(1-(k==l));
							CubeGG[(na*nalfa+nb)*9+(j-1)*3+l-1]+=Cij[pp-1][qq-1]*n[i-1]*n[k-1];

						};
					};

				};
			};

		};
	};

	int srcStride2 = sizeof(Ipp64f);
	int srcStride1 = 3*sizeof(Ipp64f);
	int srcStride0 = 3*3*sizeof(Ipp64f);

	int dstStride2 = sizeof(Ipp64f);
	int dstStride1 = 3*sizeof(Ipp64f);
	int dstStride0 = 3*3*sizeof(Ipp64f);

	Ipp64f pBuffer[3*3];  /* Buffer location */
	int widthHeight = 3;

	Ipp64f *pDstValues;
	Ipp64f *pDstVectors;
	pDstValues=new Ipp64f[nalfa*nbetta*3];
	pDstVectors=new Ipp64f[nalfa*nbetta*3*3];
	
	IppStatus status= ippmEigenValuesVectorsSym_ma_64f ((const Ipp64f*)CubeGG, srcStride0, 
		srcStride1, srcStride2, pBuffer, pDstVectors, 
		dstStride0, dstStride1, dstStride2, pDstValues, 
		widthHeight, nalfa*nbetta);

	vdSqrt(nalfa*nbetta*3,pDstValues,pDstValues);

	double pP[3],pSH[3],pSV[3];
	double velP=0,velSV=0,velSH=0,velgP[3],velgSV[3],velgSH[3];
	double temp[1],temp2[1],phi[1],theta[1];
	
	ofstream RayVelocityF; RayVelocityF.open ("RayVelocity.txt");
	ofstream PhiAngF; PhiAngF.open ("PhiAng.txt");
	ofstream ThetaAngF; ThetaAngF.open ("ThetaAng.txt");

	for(nb=0;nb<nbetta;nb++)
	{
		for(na=0;na<nalfa;na++)
		{
			vdSin(1,&betta[nb],sth);
			vdSin(1,&alfa[na],sphi);
			vdCos(1,&betta[nb],cth);
			vdCos(1,&alfa[na],cphi);
			n[0]=*sth * *cphi;
			n[1]=*sth * *sphi;
			n[2]=*cth;

			pP[0]=pDstVectors[(na*nalfa+nb)*9+0];
			pP[1]=pDstVectors[(na*nalfa+nb)*9+3];
			pP[2]=pDstVectors[(na*nalfa+nb)*9+6];

			velP=pDstValues[(na*nalfa+nb)*3+0];
			if (abs(pDstVectors[(na*nalfa+nb)*9+8])<=1e-5)
			{
				pSV[0]=pDstVectors[(na*nalfa+nb)*9+1];
				pSV[1]=pDstVectors[(na*nalfa+nb)*9+4];
				pSV[2]=pDstVectors[(na*nalfa+nb)*9+7];

				pSH[0]=pDstVectors[(na*nalfa+nb)*9+2];
				pSH[1]=pDstVectors[(na*nalfa+nb)*9+5];
				pSH[2]=pDstVectors[(na*nalfa+nb)*9+8];
				velSV=pDstValues[(na*nalfa+nb)*3+1];
				velSH=pDstValues[(na*nalfa+nb)*3+2];
			}
			else
			{
				pSH[0]=pDstVectors[(na*nalfa+nb)*9+1];
				pSH[1]=pDstVectors[(na*nalfa+nb)*9+4];
				pSH[2]=pDstVectors[(na*nalfa+nb)*9+7];

				pSV[0]=pDstVectors[(na*nalfa+nb)*9+2];
				pSV[1]=pDstVectors[(na*nalfa+nb)*9+5];
				pSV[2]=pDstVectors[(na*nalfa+nb)*9+8];
				velSH=pDstValues[(na*nalfa+nb)*3+1];
				velSV=pDstValues[(na*nalfa+nb)*3+2];
			}

			velgP[0]=0;velgP[1]=0;velgP[2]=0;
			velgSV[0]=0;velgSV[1]=0;velgSV[2]=0;
			velgSH[0]=0;velgSH[1]=0;velgSH[2]=0;

			for(i=1;i<4;++i)
			{
				for(j=1;j<4;j++)
				{
					for(k=1;k<4;k++)
					{
						for(l=1;l<4;l++)
						{
							pp=i*(i==j)+(9-i-j)*(1-(i==j));
							qq=k*(k==l)+(9-k-l)*(1-(k==l));

							velgP[i-1]=velgP[i-1]+Cij[pp-1][qq-1]*n[k-1]*pP[j-1]*pP[l-1];
							velgSV[i-1]=velgSV[i-1]+Cij[pp-1][qq-1]*n[k-1]*pSV[j-1]*pSV[l-1];
							velgSH[i-1]=velgSH[i-1]+Cij[pp-1][qq-1]*n[k-1]*pSH[j-1]*pSH[l-1];
						};
					};

				};
			};
			velgP[0]=velgP[0]/velP;velgP[1]=velgP[1]/velP;velgP[2]=velgP[2]/velP;
			velgSV[0]=velgSV[0]/velSV;velgSV[1]=velgSV[1]/velSV;velgSV[2]=velgSV[2]/velSV;
			velgSH[0]=velgSH[0]/velSH;velgSH[1]=velgSH[1]/velSH;velgSH[2]=velgSH[2]/velSH;

			temp[0]=(velgP[0]*velgP[0]+velgP[1]*velgP[1]+velgP[2]*velgP[2]);
			vdSqrt(1,temp,temp);
			vdAtan2( 1, &velgP[1], &velgP[0], &phi[0]);
			theta[0]=velgP[2]/temp[0];
			vdAcos( 1, theta, theta);
			RayVelocityF<<temp[0]<<"\n";
			PhiAngF<<phi[0]<<"\n";
			ThetaAngF<<theta[0]<<"\n";

			temp[0]=(velgSV[0]*velgSV[0]+velgSV[1]*velgSV[1]+velgSV[2]*velgSV[2]);
			vdSqrt(1,temp,temp);
			vdAtan2( 1, &velgSV[1], &velgSV[0], &phi[0]);
			theta[0]=velgSV[2]/temp[0];
			vdAcos( 1, &theta[0], &theta[0]);

			RayVelocityF<<temp[0]<<"\n";
			PhiAngF<<phi[0]<<"\n";
			ThetaAngF<<theta[0]<<"\n";


			temp[0]=(velgSH[0]*velgSH[0]+velgSH[1]*velgSH[1]+velgSH[2]*velgSH[2]);
			vdSqrt(1,temp,temp);
			vdAtan2( 1, &velgSH[1], &velgSH[0], &phi[0]);
			theta[0]=velgSH[2]/temp[0];
			vdAcos( 1, &theta[0], &theta[0]);

			RayVelocityF<<temp[0]<<"\n";
			PhiAngF<<phi[0]<<"\n";
			ThetaAngF<<theta[0]<<"\n";
		};
	};

	RayVelocityF.close();
	PhiAngF.close();
	ThetaAngF.close();

	double time_end = dsecnd();
	double time_avg = (time_end - time_st); 
	cout<<time_avg;
	cin>>time_end;
	return 0;
};  