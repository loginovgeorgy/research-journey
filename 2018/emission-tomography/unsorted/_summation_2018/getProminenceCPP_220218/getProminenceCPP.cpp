#define _CRT_SECURE_NO_WARNINGS
#include "c_summationCPU.h"


#ifdef MEX
void mexFunction(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[])
{
	summation_for_matlab a;
	a.calc(nlhs, plhs, nrhs, prhs);
}
#endif