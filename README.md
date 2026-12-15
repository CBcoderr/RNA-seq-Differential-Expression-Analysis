# RNA-seq-Differential-Expression-Analysis

Yeast RNA-seq Differential Expression Analysis
Overview
This repository contains the Snakemake workflow developed for the CGSB RNA-seq assignment (Track A). The project performs differential gene expression analysis between wild-type (WT) and snf2 knockout yeast samples using RNA-seq data.
The workflow includes read quality control and trimming, Salmon transcript quantification, transcript-to-gene mapping, differential expression analysis using DESeq2, and quality-control reporting using MultiQC.
Dataset
Organism: Saccharomyces cerevisiae
Comparison: Wild-type (WT) vs. snf2 knockout
Number of samples: 12 (6 WT and 6 snf2 knockout)
Read type: Single-end
Read length: 50 bp
Reference: Ensembl Saccharomyces cerevisiae transcriptome
Workflow
The pipeline consists of the following steps:
fastp: Performs quality control and trimming of raw FASTQ reads.
Salmon index: Builds the transcriptome index.
Salmon quantification: Quantifies transcript abundance for each sample.
tx2gene: Generates the transcript-to-gene mapping file.
DESeq2: Performs differential expression analysis between WT and snf2 knockout samples.
MultiQC: Aggregates quality-control and quantification reports.
Repository Structure
.
├── Snakefile
├── config.yaml
├── config.local.yaml
├── samples.tsv
├── envs/
│   ├── deseq2.yaml
│   ├── qc.yaml
│   └── salmon.yaml
├── scripts/
│   └── deseq2.R
├── results/
├── results_default/
├── results_kmer19/
├── results_padj001/
├── cluster_run_47187/
│   ├── run_snakemake.sbatch
│   ├── slurm-47187.out
│   ├── logs/
│   ├── deseq2/
│   └── multiqc/
├── dag.pdf
├── rulegraph.pdf
├── task5_dryrun.txt
├── my_params_task5.yaml
├── my_params_kmer19.yaml
├── my_params_padj001.yaml
├── REPORT.md
├── AI USE.md
└── README.md
Requirements
Snakemake
Conda or Mamba
Python
R
fastp
Salmon
DESeq2
MultiQC
The pipeline uses Snakemake's Conda integration to manage rule-specific software environments.
Running the Pipeline
The original config.yaml contains the assignment's default settings and is kept unchanged.
For local execution, config.local.yaml provides the local input paths.
snakemake --cores 10 --use-conda --configfile config.local.yaml
For cluster execution, the batch script submits the workflow through SLURM. The successful default-parameter cluster execution is documented in cluster_run_47187/.
Parameter Experiments
The following parameter changes were explored:
Experiment
Parameter
Value
Default
Salmon k-mer
31
Experiment 1
Salmon k-mer
19
Experiment 2
DESeq2 adjusted p-value cutoff
0.01

The Task 5 reproducibility probe also changed the Salmon k-mer from 31 to 23. Its dry-run output is saved in task5_dryrun.txt.
Cluster Execution
The complete workflow was successfully executed as a SLURM batch job.
SLURM Job ID: 47187
Execution status: COMPLETED
Snakemake jobs completed: 29/29
Elapsed time: Approximately 2 minutes 26 seconds
The batch script, SLURM output, logs, DESeq2 results, and MultiQC report are included in cluster_run_47187/.
Main Outputs
de_results.tsv: Differential expression results.
pca.pdf: Principal component analysis plot.
volcano.pdf: Volcano plot of differential expression.
multiqc_report.html: Aggregated quality-control report.
dag.pdf: Workflow directed acyclic graph.
rulegraph.pdf: Snakemake rule dependency graph.
Biological Validation
The SNF2 gene (systematic identifier: YOR290C) was among the strongly downregulated genes in the snf2 knockout comparison, consistent with the expected biological effect of the knockout.
Reproducibility
The workflow uses a configuration-driven approach, separate Conda environments, and parameter-specific YAML files. The original default configuration is preserved, while parameter changes are recorded separately.
See REPORT.md for the analysis and parameter exploration, and AI USE.md for disclosure of AI assistance.

