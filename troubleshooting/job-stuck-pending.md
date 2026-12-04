# A job stuck in PENDING

![Decision tree: a job stuck in PENDING](job-stuck-pending.jpg)

The pending reason Slurm reports is almost always the answer. Start with:

```bash
squeue -j <jobid> -o "%.18i %.9P %.8u %.2t %.10M %R"
```

| Reason squeue shows | What it means | What to do |
|---|---|---|
| `Resources` / `Priority` | Normal queueing | Wait, or check `sprio -j <id>` and adjust fair-share / QOS weights |
| `ReqNodeNotAvail` | Nodes down or reserved | `sinfo -R`, then resume healthy nodes: `scontrol update nodename=X state=resume` |
| `QOS*` / `Assoc*` limits | Account or QOS cap hit | `sacctmgr show assoc`; raise the limit or move the job to a QOS with headroom |
| `BadConstraints` / `PartitionTimeLimit` | The request can't be met | Fix `--mem`, `--gres`, `--time` or features to fit the partition |

Still pending with idle nodes that match the request? Check reservations (`scontrol show res`), the backfill window, GRES counts in `gres.conf` vs `slurm.conf`, and node features.

From the fault isolation guide in *The HPC Solutions Playbook* (FI-1).
