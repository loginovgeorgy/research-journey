#define _CRT_SECURE_NO_WARNINGS
#include "c_summationCPU.h"

//#define MISS
namespace patch
{
	template < typename T > std::string to_string(const T& n)
	{
		std::ostringstream stm;
		stm << n;
		return stm.str();
	}
}

void base_summation::length_hodographs(std::vector<unsigned int> *length_hodographs, std::vector<int *> *hodographs, int size)
{
	//vi4itaet po kagdomu godografu minimalnoe zna4enie i vozvrashaet dlinu samogo bolshogo godografa
	int min, max;
	std::vector<int * >& ref_to_mass = *hodographs;
	std::vector<unsigned int>& ref_to_mass1 = *length_hodographs;

	for (int i = 0; i < ref_to_mass.size(); i++)
	{
		min = *(std::min_element(&(ref_to_mass[i][0]), &(ref_to_mass[i][size - 1])));
		if (min < 0) min = 0;
		max = *(std::max_element(&(ref_to_mass[i][0]), &(ref_to_mass[i][size - 1])));
		ref_to_mass1[i] = (max - min);
	}
}

void base_summation::coherent_summation(std::vector<float *> *buffer, std::vector<int *> *distance_bidder_geophone, std::vector<float *> *vecWeightInputPatch, std::vector<float * > *bidderval, std::vector<unsigned int> zapas, int size_buffer_f, int mode_sum, int width_block, int height_block)
{
#ifdef OPENMP
	//fprintf(stderr, "%d: hello world\n", omp_get_thread_num());

	unsigned int begin_bidder = omp_get_thread_num() * distance_bidder_geophone->size() / omp_get_num_threads();
	unsigned int end_bidder = (omp_get_thread_num() + 1) * distance_bidder_geophone->size() / omp_get_num_threads();

	if (distance_bidder_geophone->size() / omp_get_num_threads() == 0)
	{
		if (omp_get_thread_num() == 0)
		{
			begin_bidder = 0;
			end_bidder = distance_bidder_geophone->size();
		}
		else
		{
			begin_bidder = 0;
			end_bidder = 0;
		}
	}

	//mexPrintf("%d: [%d..%d]\n", omp_get_thread_num(), begin_bidder, end_bidder);

	unsigned int amount_bidder_rank = end_bidder - begin_bidder;
	//unsigned int amount_bidder = distance_bidder_geophone->size();
	unsigned int amount_recv = buffer->size();
	unsigned int size_buffer = size_buffer_f;


	//podgotovka smesheni'
	float **mass_index;
	//mass_index = new float*[amount_recv*amount_bidder / omp_get_num_threads() + (amount_recv*amount_bidder) % omp_get_num_threads()];
	mass_index = new float*[amount_bidder_rank*amount_recv];

	std::vector<int* >& ref_to_distance_bidder_geophone = *distance_bidder_geophone;
	std::vector<float * >& ref_to_weight = *vecWeightInputPatch;
	std::vector<float* >& ref_to_buffer = *buffer;

	for (int i = 0; i < amount_bidder_rank; i++)
	for (int j = 0; j < amount_recv; j++)
		mass_index[i*amount_recv + j] = &(ref_to_buffer[j][0]) + ref_to_distance_bidder_geophone[begin_bidder + i][j];

	//int width_block = 4;//koli4estvo odnovremenno obrabativaemih priemnika
	//int height_block = 512;//dlina trassi

	if (width_block>amount_recv) width_block = amount_recv;
	if (height_block > size_buffer_f) height_block = size_buffer_f;

	//mexPrintf("%d: [%d..%d]\n", omp_get_thread_num(), begin_bidder, end_bidder);

	float *current_bidder;
	float *save_current_bidder;
	for (int t = 0; t < (size_buffer + height_block); t += height_block)//probeg po vsemu massivu priemnikov
	{
		for (int i_recv = 0; i_recv < (amount_recv + width_block); i_recv += width_block)//probeg po vsem priemnikam
		{
			for (int i_bidder = begin_bidder, i_b = 0; i_bidder < end_bidder; i_bidder++, i_b++) //probeg po uzlam setki kotorimi zanimaetsa danni' potok
			{
				unsigned int save_val = i_b*amount_recv;


				save_current_bidder = current_bidder = &((*bidderval)[i_bidder][0]);
				current_bidder = current_bidder + t;

				unsigned int save_val1 = i_recv + save_val;
				unsigned int save_val2 = t + height_block;
				unsigned int save_val3 = save_val1 + width_block;
				unsigned int save_val4 = save_val + amount_recv;

				float* bidder = current_bidder;
				int min = std::min(save_val2, size_buffer - zapas[i_bidder]); //minimum megdu dlino' bloka i  

				switch (mode_sum)
				{
				case 0:
				{
						  for (int i_r = save_val1; i_r < save_val3 && i_r < save_val4 && (i_recv + i_r - save_val1) < amount_recv; i_r++)//0-4 - block dat4ikov
						  {
							  float* data = mass_index[i_r];			  
							  int max = std::max(t, -ref_to_distance_bidder_geophone[i_bidder][(i_recv + i_r - save_val1)]);
#pragma simd
							  for (int mycounter = max - t, i_t = max; i_t < min; i_t++, mycounter++)//0-1024 - block vremeni
								  bidder[mycounter] += ref_to_weight[i_bidder][(i_recv + i_r - save_val1)] * data[i_t];
						  }
				}
					break;
				case 1:
				{
						  for (int i_r = save_val1; i_r < save_val3 && i_r < save_val4 && (i_recv + i_r - save_val1) < amount_recv; i_r++)//0-4 - block dat4ikov
						  {
							  float* data = mass_index[i_r];
							  int max = std::max(t, -ref_to_distance_bidder_geophone[i_bidder][(i_recv + i_r - save_val1)]);
#pragma simd
							  for (int mycounter = max - t, i_t = max; i_t < min; i_t++, mycounter++)//0-1024 - block vremeni
								  bidder[mycounter] += ref_to_weight[i_bidder][(i_recv + i_r - save_val1)] * data[i_t];
						  }
				}
					break;
				case 2:
				{
						  for (int i_r = save_val1; i_r < save_val3 && i_r < save_val4 && (i_recv + i_r - save_val1) < amount_recv; i_r++)//0-4 - block dat4ikov
						  {
							  float* data = mass_index[i_r];
							  int max = std::max(t, -ref_to_distance_bidder_geophone[i_bidder][(i_recv + i_r - save_val1)]);
#pragma simd
							  for (int mycounter = max - t, i_t = max; i_t < min; i_t++, mycounter++)//0-1024 - block vremeni
								  bidder[mycounter] += ref_to_weight[i_bidder][(i_recv + i_r - save_val1)] * data[i_t];
						  }
				}
					break;
				}
				current_bidder = save_current_bidder;
			}
		}
	}

	//mexPrintf("%d: [%d..%d]\n", omp_get_thread_num(), begin_bidder, end_bidder);

	delete mass_index;
#endif
}


bool base_summation::STA_LTA(std::vector<float *> *buffer, int size_buffer, int count_bidder, int big_window, int small_window)
{
#ifdef OPENMP
	std::vector<float* >& bidders_val = *buffer;
	unsigned int begin_bidder = omp_get_thread_num() * (count_bidder) / omp_get_num_threads();
	unsigned int end_bidder = (omp_get_thread_num() + 1) * (count_bidder) / omp_get_num_threads();

	for (int i_bidder = begin_bidder; i_bidder < end_bidder; i_bidder++)
	{
		float sum_big_window = 0;
		float sum_small_window = 0;

		//NEW
		for (int i = 0; i < big_window; i++)
			sum_big_window += bidders_val[i_bidder][i] * bidders_val[i_bidder][i];
		for (int i = 0; i < small_window; i++)
			sum_small_window += bidders_val[i_bidder][i] * bidders_val[i_bidder][i];


		for (int i = 0, j = 0; i< (size_buffer - big_window); i++, j++)
		{
			bidders_val[i_bidder][i] = (sum_small_window / small_window) / (0.1 + sum_big_window / big_window);

			//vi4itanie iz summ starogo elementa
			sum_big_window -= bidders_val[i_bidder][i] * bidders_val[i_bidder][i];
			sum_small_window -= bidders_val[i_bidder][j] * bidders_val[i_bidder][j];

			//pribavl'aem novi' element
			sum_big_window += bidders_val[i_bidder][i + big_window] * bidders_val[i_bidder][i + big_window];
			sum_small_window += bidders_val[i_bidder][j + small_window] * bidders_val[i_bidder][j + small_window];
		}

	}
#endif
	return true;
}

void base_summation::MA(std::vector<float *> *buffer, std::vector<unsigned int> length_hodographs, int sampleWindow, int nGrid, int lengthTrace)
{
	std::vector<float* >& Stack = *buffer;
	int granica = lengthTrace - sampleWindow + 1;

#pragma omp for
	for (int i_grid = 0; i_grid < nGrid; i_grid++)
	{
		if (sampleWindow != -1)
		{
			//polu4ili TA bez deleni'a
			float sum_small_window = 0;
			for (int j = 0; j < sampleWindow; j++)
				sum_small_window += Stack[i_grid][j] * Stack[i_grid][j];

			for (int j = 0; j < (granica - length_hodographs[i_grid]); j++)
			{
				sum_small_window -= Stack[i_grid][j] * Stack[i_grid][j];
				Stack[i_grid][j] = sum_small_window + Stack[i_grid][j] * Stack[i_grid][j];
				sum_small_window += Stack[i_grid][j + sampleWindow] * Stack[i_grid][j + sampleWindow];
			}
			for (int j = granica - length_hodographs[i_grid]; j < lengthTrace; j++)
				Stack[i_grid][j] = 0;
		}

	}
}

void base_summation::calc_prominence(float *prominence, std::vector<float *> *buffer, std::vector<unsigned int> length_hodographs, int mode, int lengthTrace, int nGrid, int sampleWindow)
{
	std::vector<float* >& fullStack = *buffer;

	int granica1 = (lengthTrace - sampleWindow + 1 )* (mode == 0 || mode == 2) + lengthTrace * (mode == 1);
#pragma omp for
	for (int i_grid = 0; i_grid < nGrid; i_grid++)
	{
		// Compute the prominence
		float mintmp = *(std::min_element(&(fullStack[i_grid][0]), &(fullStack[i_grid][granica1 - length_hodographs[i_grid]])));
		float maxtmp = *(std::max_element(&(fullStack[i_grid][0]), &(fullStack[i_grid][granica1 - length_hodographs[i_grid]])));

		float areaUnderFullStack = 0;
		for (int j = 0; j < granica1 - length_hodographs[i_grid]; j++)
			areaUnderFullStack += fullStack[i_grid][j] - mintmp;

		float fullArea = (maxtmp - mintmp)*(granica1 - length_hodographs[i_grid]);

		prominence[i_grid] = 1 - areaUnderFullStack / fullArea;
	}
}

#ifdef MEX

void summation_for_matlab::sum_stack_patch(std::vector<float *> *buffer1, std::vector<float *> *buffer, std::vector<int> lengthTraceNew, std::vector<unsigned int> length_hodographs, int nGrid, int sampleWindow, int lengthTrace, int mode)
{
	std::vector<float* >& Stack = *buffer;
	std::vector<float* >& fullStack = *buffer1;

	float max_Stack;
#pragma omp for
	for (int i_grid = 0; i_grid < nGrid; i_grid++)
	{
		if (mode != 1 && mode != 2 && sampleWindow <= 0)
		{
			max_Stack = 1;
		}
		else{
			max_Stack = 0;
			for (int j = 0; j < lengthTraceNew[i_grid] - length_hodographs[i_grid]; j++)
			if (abs(Stack[i_grid][j]) > max_Stack)
				max_Stack = abs(Stack[i_grid][j]);
		}
		for (int j = 0; j < lengthTraceNew[i_grid] - length_hodographs[i_grid]; j++)
			fullStack[i_grid][j] += Stack[i_grid][j] / max_Stack;
		
	}
}

void summation_for_matlab::mex_detrend(std::vector<float *> *buffer, std::vector<unsigned int> length_hodographs, mxArray *input_array[2], mxArray *output_array[1], std::vector<int> *lengthNew, int nGrid, int mode, int lengthTrace, int sampleWindow)
{
	std::vector<int>& lengthTraceNew = *lengthNew;
	std::vector<float* >& Stack = *buffer;

#pragma omp for
	for (int i_grid = 0; i_grid < nGrid; i_grid++)
	{
		lengthTraceNew[i_grid] = lengthTrace;
		if (mode == 1 || mode == 2)
		{
			if (mode == 2)
			for (int j = 0; j < lengthTrace - length_hodographs[i_grid]; j++)
			{
				if (Stack[i_grid][j] == 0)
					lengthTraceNew[i_grid]--;
			}

			mxArray *Stack_ptr_IN = mxCreateNumericMatrix(lengthTraceNew[i_grid] - length_hodographs[i_grid], 1, mxSINGLE_CLASS, mxREAL); //summotrassa (NE RESULT!)
			float *detrendIn = (float*)mxGetPr(Stack_ptr_IN);

			int index = 0;
			for (int j = 0; j < lengthTrace - sampleWindow + 1 - length_hodographs[i_grid]; j++)
			if (mode == 1 || Stack[i_grid][j] != 0)
			{
				detrendIn[index] = Stack[i_grid][j];
				index++;
			}

			input_array[0] = Stack_ptr_IN;
			mexCallMATLAB(1, output_array, 2, input_array, "detrend");
			mxArray *Stack_ptr_OUT = output_array[0];
			float *detrendOut = (float*)mxGetPr(Stack_ptr_OUT);
			for (int j = 0; j < lengthTraceNew[i_grid] - length_hodographs[i_grid]; j++)
				Stack[i_grid][j] = detrendOut[j];
			for (int j = lengthTraceNew[i_grid] - length_hodographs[i_grid]; j < lengthTrace; j++)
				Stack[i_grid][j] = 0;
			mxDestroyArray(Stack_ptr_OUT);
		}
	}
}

void summation_for_matlab::calc(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[])
{
	char Debug[256];
	omp_set_nested(1);//razreshit vlogennost v openmp

	if (nrhs != 9) 
		mexErrMsgTxt("error count input\n");
	if (nlhs != 3) 
		mexErrMsgTxt("error count output\n");
	if (!(mxIsSingle(prhs[0])) || !(mxIsInt32(prhs[1])) || !(mxIsSingle(prhs[8])) || !(mxIsInt32(prhs[2])) || !(mxIsInt32(prhs[3])) || !(mxIsInt32(prhs[4])) || !(mxIsInt32(prhs[5])) || !(mxIsInt32(prhs[6])) || !(mxIsInt32(prhs[7])))
		mexErrMsgTxt("error type input\n");

	int nGrid = *(int*)mxGetData(prhs[2]); //koli4estvo uzlov setki
	int nRec = *(int*)mxGetData(prhs[3]); //koli4estvo priemnikov
	int lengthTrace = *(int*)mxGetData(prhs[4]); //koli4estvo priemnikov
	int nRecPerPatch = *(int*)mxGetData(prhs[5]); //koli4estvo trass v patche
	int nPatch = nRec / nRecPerPatch; //koli4estvo patche'
	int sampleWindow = *(int*)mxGetData(prhs[6]); //razmer okna osredneni'a
	int regim = *(int*)mxGetData(prhs[7]); //regim v kotorom rabotaet programa - s obrezaniem nule', 0 - -, 1 - detrend, 2 - obrezaem nuli + detrend, 
	float *TraceData = (float*)mxGetPr(prhs[0]); //сейсмограмма
	int *TimeInput = (int*)mxGetPr(prhs[1]); //годографы
	float *WeightInput = (float*)mxGetPr(prhs[8]); //vesa koeficienti


	if (nGrid <= 0)
		mexErrMsgTxt("error nGrid <= 0\n");
	if (nRec <= 0)
		mexErrMsgTxt("error nRec <= 0\n");
	if (lengthTrace <= 0)
		mexErrMsgTxt("error lengthTrace <= 0\n");
	if (nRecPerPatch <= 0)
		mexErrMsgTxt("error nRecPerPatch <= 0\n");
	if (nRec % nRecPerPatch != 0)
		mexErrMsgTxt("error nRec % nRecPerPatch != 0\n");
	if (regim != 0 && regim != 1 && regim != 2)
		mexErrMsgTxt("error regim != 0 && regim != 1 && regim != 2\n");
	if (TraceData==NULL)
		mexErrMsgTxt("error TraceData==NULL\n");
	if (TimeInput == NULL)
		mexErrMsgTxt("error TimeInput==NULL\n");
	if (WeightInput == NULL)
		mexErrMsgTxt("error WeightInput==NULL\n");


	plhs[0] = mxCreateNumericMatrix(lengthTrace, nGrid, mxSINGLE_CLASS, mxREAL); //Stack
	plhs[1] = mxCreateNumericMatrix(1, nGrid, mxSINGLE_CLASS, mxREAL); //prominence
	//plhs[2] = mxCreateNumericMatrix(1, nGrid, mxSINGLE_CLASS, mxREAL); //prominence
	plhs[2] = mxCreateNumericMatrix(lengthTrace, nGrid, mxSINGLE_CLASS, mxREAL); //Stack

	float *Stackptr = (float*)mxGetPr(plhs[2]);
	
	mxArray *input_array[2];
	mxArray *output_array[1];
	//input_array[0] = Stack_ptr;
	input_array[0] = plhs[2];
	input_array[1] = mxCreateString("constant");
	

	//CONVERT MASS OUT
	float *Summotrassa = (float*)mxGetPr(plhs[0]);
	float *prominence = (float*)mxGetPr(plhs[1]);
	

	std::vector<float *> fullStack(nGrid);
	for (int i = 0; i < nGrid; i++)
		fullStack[i] = &(Summotrassa[i*lengthTrace]);

	std::vector<float *> Stack(nGrid);
	for (int i = 0; i < nGrid; i++)
		Stack[i] = &(Stackptr[i*lengthTrace]);

	std::vector<int *> vecTimeInput(nGrid);
	for (int i = 0; i < nGrid; i++)
		vecTimeInput[i] = &(TimeInput[i*nRec]);

	std::vector<float *> vecWeightInput(nGrid);
	for (int i = 0; i < nGrid; i++)
		vecWeightInput[i] = &(WeightInput[i*nRec]);

	////privedenie massiva godografov k 4islam MOVEOUT
	std::vector<unsigned int> zapas(nGrid);
	length_hodographs(&zapas, &vecTimeInput, nRec);

	//sozdanie patche'
	std::vector<int *> vecTimeInputPatch(nGrid);
	std::vector<float *> vecWeightInputPatch(nGrid);
	std::vector<float *> vecTraceDataPatch(nRecPerPatch);

	int granica = lengthTrace - sampleWindow + 1;
	std::vector<int> lengthTraceNew(nGrid);//novie dlini kagdo' summotrassi s u4etom detrenda i udaleni'a nule'


	for (int i = 0; i < nPatch; i++) //summirovanie po patcham
	{
		for (int i_grid = 0; i_grid < nGrid; i_grid++)
			memset(&(Stack[i_grid][0]), 0, sizeof(float)*lengthTrace);

		for (int j = 0; j < nRecPerPatch; j++) //prostavenie ukazatele'
			vecTraceDataPatch[j] = &(TraceData[(i*nRecPerPatch + j)*lengthTrace]);
		for (int j = 0; j < nGrid; j++)
			vecTimeInputPatch[j] = &(TimeInput[j*nRec + i*nRecPerPatch]);
		for (int j = 0; j < nGrid; j++)
			vecWeightInputPatch[j] = &(WeightInput[j*nRec + i*nRecPerPatch]);

		int w = 16;
		int h = 1024;

		{
			{
#pragma omp parallel
				{
					coherent_summation(&vecTraceDataPatch, &vecTimeInputPatch, &vecWeightInputPatch, &Stack, zapas, lengthTrace, 0, w, h);
				}

			}
		}

		//fclose(f);
#pragma omp parallel
		{
#pragma omp barrier
			//MA(&Stack, zapas, sampleWindow, nGrid, lengthTrace);
			//mex_detrend(&Stack, zapas, input_array, output_array, &lengthTraceNew, nGrid, regim, lengthTrace, sampleWindow);
			//sum_stack_patch(&fullStack, &Stack, lengthTraceNew, zapas, nGrid, sampleWindow, lengthTrace, regim);
		}
	}

#pragma omp barrier
	{
		calc_prominence(prominence, &fullStack, zapas, regim, lengthTrace, nGrid, sampleWindow);
	}
}

#endif