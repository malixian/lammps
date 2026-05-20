#!/bin/bash
start_time=$(date +%s.%N)

source /etc/profile.d/modules.sh
module load compiler/devtoolset/7.3.1
module load mpi/hpcx/2.7.4/gcc-7.3.1

echo $ROCM_PATH
source /opt/work/lammps/dtk-25.04/env.sh
export PATH=/opt/cmake-3.19.3-Linux-x86_64/bin:$PATH
source ${ROCM_PATH}/.hyhal/hydm/hydmi_env.sh


cmake -C ../cmake/presets/kokkos-hip.cmake  \
  -C ../cmake/presets/most.cmake   \
  -C ../cmake/presets/hip.cmake \
    ../cmake  \
  -DCMAKE_INSTALL_PREFIX=./lammps-install \
  -DCMAKE_CXX_COMPILER=hipcc \
  -DCMAKE_C_COMPILER=hipcc  \
  -DCMAKE_CXX_FLAGS="-fopenmp -w -mllvm -enable-num-vgprs-512=true" \
  -DCMAKE_C_FLAGS="-fopenmp -w -mllvm -enable-num-vgprs-512=true" \
  -DLAMMPS_MACHINE=mpi  \
  -DBUILD_SHARED_LIBS=on  \
  -DBUILD_MPI=yes  -DBUILD_OMP=yes  -DBUILD_TOOLS=yes \
  -DFFT=FFTW3    \
  -DFFTW3_LIBRARY=/opt/hpc/software/mathlib/fftw/3.3.8/double/lib/libfftw3.so   \
  -DFFTW3_INCLUDE_DIR=/opt/hpc/software/mathlib/fftw/3.3.8/double/include   \
  -DPKG_GPU=yes -DCMAKE_BUILD_TYPE=Release \
  -DGPU_API=hip  \
  -DHIP_ARCH="gfx936" \
   -DKokkos_ARCH_VEGA936=ON \
   -D Kokkos_ENABLE_OPENMP=yes \
   -D Kokkos_ENABLE_HIP=yes

make -j90
make install


end_time=$(date +%s.%N)
elapsed_time=$(echo "$end_time - $start_time" | bc)
echo "Execution time: $elapsed_time seconds"

