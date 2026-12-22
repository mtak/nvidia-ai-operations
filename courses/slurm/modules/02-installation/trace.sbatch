#!/bin/bash
#SBATCH --partition=cpu
#SBATCH --nodes=2
#SBATCH --ntasks=2
#SBATCH --ntasks-per-node=1
#SBATCH --time=00:04:00
#SBATCH --mem=128M
#SBATCH --chdir=/tmp
#SBATCH --output=/tmp/m02-%j.out
set -eu
printf 'batch=%s job=%s nodes=%s\n' "$(hostname -s)" "$SLURM_JOB_ID" "$SLURM_JOB_NODELIST"
# Remote expansion on each task is intentional.
# shellcheck disable=SC2016
srun --label bash -c 'echo "host=$(hostname -s) uid=$(id -u) step=$SLURM_STEP_ID rank=$SLURM_PROCID pid=$$"; sleep 90'
srun --label hostname -s
echo finished
