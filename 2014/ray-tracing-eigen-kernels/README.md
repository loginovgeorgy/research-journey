# Eigenvalue kernels for anisotropic ray velocities (2014)

Ray tracing in anisotropic media needs the Christoffel eigenproblem solved for
millions of wave directions. This was a study of how to do it fast in C++ with
the Intel libraries (IPP against MKL).

- [deploy/](deploy/) - the same kernels in NumPy, with tests and timings
- [unsorted/](unsorted/) - the original C++ sources
