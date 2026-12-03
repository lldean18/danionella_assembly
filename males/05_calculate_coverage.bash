#!/bin/bash
# Laura Dean
# 1/12/26

# script to calculate coverage of each contig from mapped reads as bam files

#SBATCH --partition=defq
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --tasks-per-node=1
#SBATCH --mem=4g
#SBATCH --time=5:00:00
#SBATCH --job-name=coverage_calcs
#SBATCH --output=/gpfs01/home/mbzlld/code_and_scripts/slurm_out_scripts/slurm-%x-%j.out
#SBATCH --array=1-2

# setup env
source $HOME/.bash_profile
conda activate samtools1.24

INDIVIDUAL=$(sed -n "${SLURM_ARRAY_TASK_ID}p" ~/code_and_scripts/config_files/danionella_males_array_config.txt)
OUTDIR=/gpfs01/home/mbzlld/data/danionella/males/coverage/fish_c
OUTDIR=/gpfs01/home/mbzlld/data/danionella/males/coverage/fish_b

mkdir -p $OUTDIR
cd $OUTDIR


############################################
# CALCULATE COVERAGE DEPTH FOR EACH SAMPLE #
############################################

# calculate mean depth of coverage across the whole genome for each individual
samtools depth \
-a \
-J \
-H \
/gpfs01/home/mbzlld/data/danionella/males/dc${INDIVIDUAL: -1}/bams/$INDIVIDUAL.pass_map_$(basename $OUTDIR).bam |
awk -F '\t' '(NR==1) {split($0,header);N=0.0;next;} {N++;for(i=3;i<=NF;i++) a[i]+=int($i);} END { for(x in a) print header[x], a[x]/N;}' > ${INDIVIDUAL}_whole_genome_depth.txt

# calculate depth of coverage at every site for each individual
samtools depth \
-aa \
/gpfs01/home/mbzlld/data/danionella/males/dc${INDIVIDUAL: -1}/bams/$INDIVIDUAL.pass_map_$(basename $OUTDIR).bam > ${INDIVIDUAL}_site-level_depth.txt

# calculate the coverage for each contig from the site level coverage information
awk '{sum[$1] += $3; count[$1]++} END {for (contig in sum) print contig, sum[contig] / count[contig]}' ${INDIVIDUAL}_site-level_depth.txt > ${INDIVIDUAL}_contig-level_depth.txt

# unload software
conda deactivate

