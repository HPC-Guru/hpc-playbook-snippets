#!/bin/bash
# Multi-node PyTorch training that checkpoints and requeues itself before the time limit.
# From The HPC Solutions Playbook, AI/ML chapter.
#SBATCH -J llm-train
#SBATCH -p gpu
#SBATCH -N 16
#SBATCH --gres=gpu:8
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=96
#SBATCH -t 48:00:00
#SBATCH --requeue                      # allow requeue (node failure, preemption, or our own request)
#SBATCH --signal=B:USR1@300            # warn the batch shell 5 minutes before the time limit
# On the warning: ask train.py to checkpoint, then put the job back in the queue.
on_timeout() {
  touch "/scratch/$USER/ckpt/SAVE_NOW"      # train.py polls for this flag and saves
  sleep 240                                 # give the checkpoint time to finish
  scontrol requeue "$SLURM_JOB_ID"
}
trap on_timeout USR1
MASTER_ADDR=$(scontrol show hostnames "$SLURM_JOB_NODELIST" | head -n1)
export MASTER_ADDR
export MASTER_PORT=29500
export NCCL_IB_HCA="=mlx5_0:1,mlx5_1:1,mlx5_2:1,mlx5_3:1,mlx5_4:1,mlx5_5:1,mlx5_6:1,mlx5_7:1"
#   "=" = exact names: only the eight compute-rail HCAs (yours come from nvidia-smi topo -m)
export NCCL_SOCKET_IFNAME=^docker0,lo # bootstrap over the management network, not docker/lo
srun --container-image=nvcr.io/nvidia/pytorch:<tag> --container-mounts=/scratch:/scratch \
  torchrun --nnodes="$SLURM_NNODES" --nproc_per_node=8 \
           --rdzv_backend=c10d --rdzv_endpoint="$MASTER_ADDR:$MASTER_PORT" \
           train.py --config cfg.yaml --ckpt-dir "/scratch/$USER/ckpt" &
SRUN_PID=$!
wait "$SRUN_PID"           # returns early when USR1 arrives; the trap then runs
wait "$SRUN_PID"           # keep the batch shell alive until the step ends

# Why the B: prefix matters: without it, Slurm sends the warning to the job steps (torchrun),
# which does not handle USR1, so nothing gets saved. And --requeue alone only covers node
# failure or preemption; a job that hits its time limit is not requeued unless something
# calls scontrol requeue.
