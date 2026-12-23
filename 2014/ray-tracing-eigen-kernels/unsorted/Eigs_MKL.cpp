//#include<iostream>
//#include<mkl.h>
//#include <fstream>
////#include<ipp.h>
//using namespace std;
//
//int main(){
//	double Cij[6][6]={
//		6.7276,	1.3276,	-1.15801282058808,	0,	0,	0,
//		1.3276,	6.7276,	-1.15801282058808,	0,	0,	0,
//		-1.15801282058808,	-1.15801282058808,	4.84000000000000,	0,	0,	0,
//		0,	0,	0,	2.250,	0,	0,
//		0,	0,	0,	0,	2.25,	0,
//		0,	0,	0,	0,	0,	2.7};
//
//		double A[9];
//		double* wi;
//		double wr[3] = { 0 }, wl[3] = { 0 }, vl[3 * 3] = { 0 }, vr[3 * 3] = { 0 }, work[3] = { 0 };
//
//		MKL_INT lwork = 4 * 3;
//		MKL_INT info = 0;
//		MKL_INT N = 3;
//
//		int nalfa=0,nbetta=0,na=0,qq=0,pp=0,nb=0,i,j,k,l;
//		double n[3], time_st,time_end,time_avg;
//
//		double d_betta, d_alfa,tmp;
//		double *alfa,*betta;
//		double sth[1]={0},sphi[1]={0},cth[1]={0},cphi[1]={0};;
//
//		double pP[3],pSH[3],pSV[3];
//		double velP=0,velSV=0,velSH=0,velgP[3],velgSV[3],velgSH[3];
//		double temp[1],temp2[1],phi[1],theta[1];
//
//		ofstream RayVelocityF; RayVelocityF.open ("RayVelocity.txt");
//		ofstream PhiAngF; PhiAngF.open ("PhiAng.txt");
//		ofstream ThetaAngF; ThetaAngF.open ("ThetaAng.txt");
//
//		d_betta=d_alfa=.002;
//		nalfa=0,nbetta=0;
//
//		for(nalfa=0;nalfa*d_alfa<=2*3.14;nalfa++){
//		};
//		for(nbetta=0;nbetta*d_betta<=2*3.14;nbetta++){
//		};
//
//		alfa=new double[nalfa];
//		betta=new double[nbetta];
//
//		tmp=0;
//		for(i=0;i<nalfa;i++){
//			alfa[i]=tmp;
//			tmp+=d_alfa;
//		};
//		tmp=0;
//		for(i=0;i<nbetta;i++){
//			betta[i]=tmp;
//			tmp+=d_betta;
//		};
//
//		time_st = dsecnd();
//		for(na=0;na<nalfa;na++)
//		{
//			for(nb=0;nb<nbetta;nb++)
//			{
//				vdSin(1,&betta[nb],sth);
//				vdSin(1,&alfa[na],sphi);
//				vdCos(1,&betta[nb],cth);
//				vdCos(1,&alfa[na],cphi);
//				n[0]=*sth * *cphi;
//				n[1]=*sth * *sphi;
//				n[2]=*cth;
//				A[0]=A[1]=A[2]=A[3]=A[4]=A[5]=A[6]=A[7]=A[8]=0;
//				for(i=1;i<4;++i)
//				{
//					for(j=1;j<4;j++)
//					{
//						for(k=1;k<4;k++)
//						{
//							for(l=1;l<4;l++)
//							{
//								pp=i*(i==j)+(9-i-j)*(1-(i==j));
//								qq=k*(k==l)+(9-k-l)*(1-(k==l));
//								A[(j-1)*3+l-1]=A[(j-1)*3+l-1]+Cij[pp-1][qq-1]*n[i-1]*n[k-1];
//							};
//						};
//
//					};
//				};
//
//				dgeev("N",//вычислять ли левые собственные вектора("V" - вычислять,"N" - не вычислять)
//					"V",//вычислять ли правые собственные вектора("V" - вычислять,"N" - не вычислять)
//					&N,//размер матрицы A
//					A,// A double[N*N]
//					&N,// N
//					wr,//double[N] действительные части собственных значений 
//					wl,//double[N] мнимые части собственных значений 
//					vl,//double[n*n] значения левых собственных векторов
//					&N,//N
//					vr,//double[N*N] значения правых собственных векторов
//					&N,//N
//					work,//видимо вспомогательный массив
//					&lwork,//размер вспомогательного массива
//					&info);// (0 - значит без ошибок)
//
//				pP[0]=vr[0];
//				pP[1]=vr[3];
//				pP[2]=vr[6];
//
//				velP=wr[0];
//				if (abs(vr[8])<=1e-5)
//				{
//					pSV[0]=vr[1];pSV[1]=vr[4];pSV[2]=vr[7];
//					pSH[0]=vr[2];pSH[1]=vr[5];pSH[2]=vr[8];
//					velSV=wr[1];velSH=wr[2];
//				}
//				else
//				{
//					pSH[0]=vr[1];pSH[1]=vr[4];pSH[2]=vr[7];
//					pSV[0]=vr[2];pSV[1]=vr[5];pSV[2]=vr[8];
//					velSH=wr[1];velSV=wr[2];
//				}
//				velgP[0]=0;velgP[1]=0;velgP[2]=0;
//				velgSV[0]=0;velgSV[1]=0;velgSV[2]=0;
//				velgSH[0]=0;velgSH[1]=0;velgSH[2]=0;
//
//				for(i=1;i<4;++i)
//				{
//					for(j=1;j<4;j++)
//					{
//						for(k=1;k<4;k++)
//						{
//							for(l=1;l<4;l++)
//							{
//								pp=i*(i==j)+(9-i-j)*(1-(i==j));
//								qq=k*(k==l)+(9-k-l)*(1-(k==l));
//
//								velgP[i-1]=velgP[i-1]+Cij[pp-1][qq-1]*n[k-1]*pP[j-1]*pP[l-1];
//								velgSV[i-1]=velgSV[i-1]+Cij[pp-1][qq-1]*n[k-1]*pSV[j-1]*pSV[l-1];
//								velgSH[i-1]=velgSH[i-1]+Cij[pp-1][qq-1]*n[k-1]*pSH[j-1]*pSH[l-1];
//							};
//						};
//
//					};
//				};
//				velgP[0]=velgP[0]/velP;velgP[1]=velgP[1]/velP;velgP[2]=velgP[2]/velP;
//				velgSV[0]=velgSV[0]/velSV;velgSV[1]=velgSV[1]/velSV;velgSV[2]=velgSV[2]/velSV;
//				velgSH[0]=velgSH[0]/velSH;velgSH[1]=velgSH[1]/velSH;velgSH[2]=velgSH[2]/velSH;
//
//				temp[0]=(velgP[0]*velgP[0]+velgP[1]*velgP[1]+velgP[2]*velgP[2]);
//				vdSqrt(1,temp,temp);
//				vdAtan2( 1, &velgP[1], &velgP[0], &phi[0]);
//				theta[0]=velgP[2]/temp[0];
//				vdAcos( 1, theta, theta);
//				RayVelocityF<<temp[0]<<"\n";
//				PhiAngF<<phi[0]<<"\n";
//				ThetaAngF<<theta[0]<<"\n";
//
//				temp[0]=(velgSV[0]*velgSV[0]+velgSV[1]*velgSV[1]+velgSV[2]*velgSV[2]);
//				vdSqrt(1,temp,temp);
//				vdAtan2( 1, &velgSV[1], &velgSV[0], &phi[0]);
//				theta[0]=velgSV[2]/temp[0];
//				vdAcos( 1, &theta[0], &theta[0]);
//
//				RayVelocityF<<temp[0]<<"\n";
//				PhiAngF<<phi[0]<<"\n";
//				ThetaAngF<<theta[0]<<"\n";
//
//
//				temp[0]=(velgSH[0]*velgSH[0]+velgSH[1]*velgSH[1]+velgSH[2]*velgSH[2]);
//				vdSqrt(1,temp,temp);
//				vdAtan2( 1, &velgSH[1], &velgSH[0], &phi[0]);
//				theta[0]=velgSH[2]/temp[0];
//				vdAcos( 1, &theta[0], &theta[0]);
//
//				RayVelocityF<<temp[0]<<"\n";
//				PhiAngF<<phi[0]<<"\n";
//				ThetaAngF<<theta[0]<<"\n";
//			};
//		};
//
//		//RayVelocityF.close();
//		//PhiAngF.close();
//		//ThetaAngF.close();
//
//		return 0;
//};  
//
//
//
//
//
//
//
//
