# RNA-seq Differential Expression Analysis: Yeast WT vs. snf2 Knockout

## Project Overview


![RNA-seq Workflow Overview](images/workflow_overview.png)

This repository contains a Snakemake-based RNA-seq analysis pipeline for identifying differentially expressed genes between wild-type (*WT*) and *snf2* knockout (*snf2Δ*) *Saccharomyces cerevisiae* samples.

The workflow automates quality control, transcript quantification, gene-level count preparation, differential expression analysis, and report generation. It was developed as part of the CGSB Snakemake assignment.

**Dataset:** 12 RNA-seq samples (6 WT and 6 snf2 knockout)  
**Organism:** *Saccharomyces cerevisiae*  
**Read type:** 50 bp, single-end  
**Main tools:** Snakemake, fastp, Salmon, tximport, DESeq2, MultiQC

## Workflow

The pipeline consists of the following steps:

1. **Quality control and trimming:** fastp performs read quality filtering and trimming.
2. **Salmon index generation:** Builds a transcriptome index using the specified k-mer length.
3. **Transcript quantification:** Salmon quantifies transcript abundance for each sample.
4. **Transcript-to-gene mapping:** Generates the transcript-to-gene mapping required for gene-level analysis.
5. **Differential expression analysis:** DESeq2, with tximport, performs gene-level differential expression analysis.
6. **Quality-control reporting:** MultiQC aggregates quality-control and quantification reports.

The workflow is defined in the `Snakefile`, with software environments specified separately under `envs/`.

## Repository Structure

```text
.
├── Snakefile
├── config.yaml
├── config.local.yaml
├── config.cluster.yaml
├── samples.tsv
├── run_snakemake.sbatch
│
├── envs/
│   ├── qc.yaml
│   ├── salmon.yaml
│   └── deseq2.yaml
│
├── scripts/
│   └── deseq2.R
│
├── cluster_run_47187/
│   ├── run_snakemake.sbatch
│   ├── slurm-47187.out
│   └── logs/
│
├── results_default/
│   ├── deseq2/
│   └── multiqc/
│
├── results_kmer19/
│   ├── deseq2/
│   └── multiqc/
│
├── my_params.yaml
├── my_params_task5.yaml
├── my_params_kmer19.yaml
├── my_params_padj001.yaml
├── dag.pdf
├── rulegraph.pdf
├── task5_dryrun.txt
│
├── README.md
├── Report.md
└── AI USE.md
```

## Execution

### Local execution

The local configuration is provided in `config.local.yaml`.

```bash
snakemake --snakefile Snakefile --configfile config.local.yaml --cores 10
```

### Cluster execution

The pipeline was also executed as a SLURM batch job on the university DGX cluster.

```bash
sbatch run_snakemake.sbatch config.cluster.yaml
```

**Cluster execution result:**
- SLURM Job ID: `47187`
- Allocated CPU cores: 8
- Total workflow steps: 29
- Completed steps: 29/29
- Job status: COMPLETED

The corresponding SLURM output and pipeline logs are available in `cluster_run_47187/`.

## Results

### Default configuration

The default analysis used a Salmon k-mer length of 31 and a DESeq2 adjusted p-value threshold of 0.05.

The analysis identified:

| Metric | Result |
|---|---:|
| Total genes analysed | 6,571 |
| Differentially expressed genes | 2,253 |
| Upregulated genes | 1,027 |
| Downregulated genes | 1,226 |

The SNF2 gene (YOR290C) was identified as strongly downregulated in the knockout condition, consistent with the expected biological effect of deleting SNF2.

The default differential expression results, PCA plot, volcano plot, and MultiQC report are available under `results_default/`.

### Parameter exploration

Two parameters were explored to assess their effect on the analysis.

**1. Salmon k-mer length: 31 → 19**

Reducing the k-mer length from 31 to 19 resulted in a small change in differential expression results:

- Default (k-mer 31): 2,253 DEGs.
- Modified (k-mer 19): 2,266 DEGs.

The average Salmon mapping rate increased from approximately 83.04% to 85.11%. Although the mapping rate improved, the overall differential expression results remained broadly similar.

The corresponding results are available under `results_kmer19/`.

**2. DESeq2 adjusted p-value threshold: 0.05 → 0.01**

A stricter adjusted p-value threshold was also evaluated. At the 0.01 threshold, 1,648 genes were identified as significantly differentially expressed, compared with 2,253 genes at the default 0.05 threshold.

This illustrates how a more stringent significance threshold reduces the number of genes considered significant.

The parameter configuration is retained as `my_params_padj001.yaml`. Its separate output directory is not included because the repository focuses on the default results and the k-mer comparison.

## Reproducibility

A dry run was performed after changing the Salmon k-mer parameter from 31 to 23.

The dry run showed that the Salmon index and downstream quantification and analysis steps needed to be rerun, while independent upstream quality-control and transcript-to-gene mapping outputs remained reusable.

The dry-run output is provided in `task5_dryrun.txt`.

Parameter configurations are retained as separate YAML files to make the experiments reproducible.

## Workflow Visualisation

- `dag.pdf`: Directed acyclic graph of the complete workflow.
- `rulegraph.pdf`: Rule-level dependency graph.

## Key Observations

- The complete workflow executed successfully on the university cluster.
- The expected downregulation of SNF2 (YOR290C) was observed in the knockout condition.
- Reducing the Salmon k-mer length produced a modest improvement in mapping rate, with only a small change in the DEG count.
- A stricter DESeq2 adjusted p-value threshold reduced the number of significant genes.
- The Snakemake workflow supports reproducible execution and parameter exploration.

## Reproducibility and AI Use

Software environments, configuration files, parameter files, execution logs, and workflow definitions are included in this repository.

Details of AI assistance used during the assignment are documented separately in `AI USE.md`.
