#!/bin/bash
# Laura Dean
# 1/12/26

# script to investigate assembly synteny

#SBATCH --partition=defq
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=20g
#SBATCH --time=2:00:00
#SBATCH --job-name=males_synteny
#SBATCH --output=/gpfs01/home/mbzlld/code_and_scripts/slurm_out_scripts/slurm-%x-%j.out

# setup env
source $HOME/.bash_profile
#conda create --name ntsynt -c bioconda -c conda-forge ntsynt
conda activate ntsynt

OUTDIR=/gpfs01/home/mbzlld/data/danionella/males/ntsynt
PREFIX=ribbon_plot_fishB_vs_males
#ASM1=/gpfs01/home/mbzlld/data/danionella/fish_B/hifiasm_asm1/ONTasm.bp.p_ctg_100kb.fasta
ASM1=/gpfs01/home/mbzlld/data/danionella/fish_B/masked_sequence.fasta
ASM2=/share/deepseq/danionella/maleFish/ds1777_1/hifiasm_1/ds1777_1.bp.p_ctg.fasta
ASM3=/share/deepseq/danionella/maleFish/ds1777_2/hifiasm_1/ds1777_2.bp.p_ctg.fasta


mkdir -p $OUTDIR
cd $OUTDIR

# estimate divergence between sequences
# <0.1 for highly similar sequences

# calculate synteny between assemblies
ntSynt \
  --divergence 0.9 \
  $ASM1 \
  $ASM2 \
  $ASM3

# plot synteny between assemblies
ntsynt_viz.py \
--normalize \
--blocks ntSynt.k24.w1000.synteny_blocks.tsv \
--fais $(basename $ASM1).fai $(basename $ASM2).fai $(basename $ASM3).fai \
--prefix $PREFIX \
--target-genome $(basename $ASM1) \
--no-arrow \
--ribbon_adjust 0.15 \
--length 1000 \
--seq_length 1000 \
--height 70 \
--width 150
#--keep Volucella_bombylans-GCA_949129095.1-unmasked.fa:1

# unload software
conda deactivate
