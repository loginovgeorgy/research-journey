# Eigenvalue kernels for anisotropic ray velocities (2014)

Ray tracing in anisotropic media needs the Christoffel eigenproblem solved for
millions of wave directions. This was a study of how to do it fast in C++ with
the Intel libraries (IPP against MKL).

- [deploy/](deploy/) - the same kernels in NumPy, with tests and timings
- [unsorted/](unsorted/) - the original C++ sources

## Related publications

- G. Loginov, A. Duchkov. Optimization of computations in processing downhole microseismic data for anisotropic models. SEG, Denver, 2014. [doi:10.1190/segam2014-1094.1](https://doi.org/10.1190/segam2014-1094.1)
- G. Loginov, O. Glushkov, E. Topolnyak. Optimization of an anisotropic ray tracing algorithm. [Student conference talk](../mnsk-2014-ray-tracing/), Novosibirsk, 2014.
