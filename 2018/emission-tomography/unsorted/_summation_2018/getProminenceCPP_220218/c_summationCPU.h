#ifndef MY_GEO_SUMMATION
#define MY_GEO_SUMMATION


#define MEX

#define OPENMP


#ifdef MEX
#include "mex.h"
#endif

#ifdef OPENMP
#include <omp.h>
#endif


#include <algorithm>
#include <stdio.h>
#include <time.h>
#include <assert.h>
#include <vector>
#include <string>
#include <string.h>
#include <cmath>
#include <stdlib.h>
#include <string>
#include <sstream>
#include <stdio.h>


class base_summation
{
private:
	static void rand_mass(int NRec, int NSample, int NGrid, std::vector<float *> *buffer, std::vector<int *> *distance_bidder_geophone);
	static void create_mass(int NRec, int NSample, int NGrid, float *data, float *summtrace, int *hodograf, std::vector<float *> *buffer, std::vector<int *> *distance_bidder_geophone, std::vector<float * > *bidderval);
public:
	static void length_hodographs(std::vector<unsigned int> *length_hodographs, std::vector<int *> *hodographs, int size);
	static void coherent_summation(std::vector<float *> *buffer, std::vector<int *> *distance_bidder_geophone, std::vector<float *>* vecWeightInputPatch, std::vector<float * > *bidderval, std::vector<unsigned int> zapas, int size_buffer_f, int mode_sum, int width_block, int height_block);
	static bool STA_LTA(std::vector<float *> *buffer, int size_buffer, int count_bidder, int big_window, int small_window);
	static void MA(std::vector<float *> *buffer, std::vector<unsigned int> length_hodographs, int sampleWindow, int nGrid, int lengthTrace);
	static void calc_prominence(float *prominence, std::vector<float *> *buffer, std::vector<unsigned int> length_hodographs, int mode, int lengthTrace, int nGrid, int sampleWindow);
};



#ifdef MEX
class summation_for_matlab : base_summation
{
private:
	void mex_detrend(std::vector<float *> *buffer, std::vector<unsigned int> length_hodographs, mxArray *input_array[2], mxArray *output_array[1], std::vector<int> *lengthNew, int nGrid, int mode, int lengthTrace, int sampleWindow);
	void sum_stack_patch(std::vector<float *> *buffer1, std::vector<float *> *buffer, std::vector<int> lengthTraceNew, std::vector<unsigned int> length_hodographs, int nGrid, int sampleWindow, int lengthTrace, int mode);
public:
	void calc(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[]);
};
#endif

#endif