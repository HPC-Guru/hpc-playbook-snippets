#!/bin/bash
# 1,000 independent simulations as one job array, capped at 200 running at once.
# From The HPC Solutions Playbook, physics chapter.
#SBATCH -J g4sim -p cpu -N 1 -c 32 --mem=64G -t 06:00:00
#SBATCH --array=0-999%200          # 1,000 seeds, at most 200 running at once
export G4FORCENUMBEROFTHREADS=$SLURM_CPUS_PER_TASK
srun ./detsim run.mac --seed $((1000 + SLURM_ARRAY_TASK_ID)) \
     --output "/scratch/$USER/sim/run_${SLURM_ARRAY_TASK_ID}.root"

# Derive every random seed from the array index and record it in the output metadata,
# along with the code version and inputs. Reproducibility is a requirement, not a nicety.
