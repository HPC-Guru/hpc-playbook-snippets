# HPC Playbook Snippets

Working Slurm configs, job scripts and troubleshooting trees from real HPC clusters. Copy them, adapt them, run them.

These come from *The HPC Solutions Playbook* by Zackary D.T. McCombs: step-by-step procedures to stand up a cluster, run real workloads like AI/ML, CFD and genomics, and fix it fast when something breaks. Configs tested on Slurm 26.05.6.

## What's here

| File | What it does |
|---|---|
| [`slurm/slurm.conf.essentials`](slurm/slurm.conf.essentials) | HA, configless Slurm with GPU accounting turned on, and the two lines most clusters get wrong |
| [`jobs/nccl_baseline.sbatch`](jobs/nccl_baseline.sbatch) | 4-node NCCL all-reduce baseline: prove the fabric works before anyone trains |
| [`jobs/train_requeue.sbatch`](jobs/train_requeue.sbatch) | 16-node PyTorch training that checkpoints and requeues itself before the time limit |
| [`jobs/array_seeds.sbatch`](jobs/array_seeds.sbatch) | 1,000 simulations as one job array, capped at 200 running at once |
| [`troubleshooting/job-stuck-pending.md`](troubleshooting/job-stuck-pending.md) | Decision tree for the most common ticket in HPC: "my job won't start" |

Values like node counts, memory and adapter names follow the book's reference build. Adjust them for your site.

## The books

- **The HPC Solutions Playbook** (build it, run it, fix it): https://www.amazon.com/dp/B0HTS7RPXY
- **Getting to Know HPC** (sizing, RFPs, a 1,000-node build in order, NIST and STIG compliance, and a hiring kit): https://www.amazon.com/dp/B0HTKHM45S
- Free 7-page sample, PDFs and team licenses: https://hpc-ops-kit.vercel.app/

Found a problem or have a better way? Open an issue.

## License

The snippets in this repository are MIT-licensed (see [LICENSE](LICENSE)). The books themselves are copyright Zackary D.T. McCombs, all rights reserved.
