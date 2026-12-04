#!/bin/bash
# NCCL all-reduce baseline across 4 GPU nodes. Run it before anyone trains anything.
# From The HPC Solutions Playbook, AI/ML chapter.
#SBATCH -p gpu -N 4 --gres=gpu:8 --ntasks-per-node=8 --cpus-per-task=12 -t 00:20:00
export NCCL_DEBUG=INFO          # once, to confirm the transport; turn off afterwards
# nccl-tests is not in the NGC PyTorch image: build it once on shared storage (MPI=1),
# from github.com/NVIDIA/nccl-tests, and mount it into the same container
srun --mpi=pmix --container-image=nvcr.io/nvidia/pytorch:<tag> \
     --container-mounts=/project/tools/nccl-tests:/opt/nccl-tests \
     /opt/nccl-tests/build/all_reduce_perf -b 8M -e 8G -f 2 -g 1

# Verify: in the NCCL log, look for NET/IB with GPUDirect RDMA enabled.
# If you see NET/Socket, NCCL fell back to TCP and multi-node performance
# will be a fraction of what you paid for.
