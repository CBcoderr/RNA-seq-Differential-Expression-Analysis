# CGSB RNA-seq Assignment Report
## Differential Expression Analysis: Wild-Type vs. *snf2* Knockout in Yeast

## 1. Objective

The objective of this assignment was to construct and execute a reproducible RNA-seq analysis workflow using Snakemake. The analysis compares wild-type (WT) yeast samples with *snf2* knockout samples to identify differentially expressed genes.

The workflow incorporates read preprocessing, transcript quantification, transcript-to-gene mapping, differential expression analysis, and quality-control reporting.

## 2. Dataset Description

The Track A dataset consists of:

- 6 wild-type samples.
- 6 *snf2* knockout samples.
- 12 samples in total.
- Single-end RNA-seq reads of 50 bp.
- Reference transcriptome from *Saccharomyces cerevisiae* (Ensembl).

The *snf2* knockout provides a biological comparison for investigating changes in gene expression associated with the loss of SNF2.

## 3. Workflow Implementation

The workflow was implemented using Snakemake and consists of six main rules.

### 3.1 fastp

The fastp rule performs quality control and preprocessing of raw sequencing reads.

Default parameters:
- Qualified quality threshold: 20.
- Minimum retained read length: 30 bp.

### 3.2 Salmon Indexing

Salmon indexing builds an index from the reference transcriptome for transcript-level quantification.

Default k-mer length: 31.

### 3.3 Salmon Quantification

Salmon was used to estimate transcript abundance independently for each of the 12 samples.

### 3.4 Transcript-to-Gene Mapping

A transcript-to-gene mapping file (`tx2gene.tsv`) was generated to connect transcript-level quantification with gene-level differential expression analysis.

### 3.5 DESeq2

DESeq2 was used to perform differential expression analysis between WT and *snf2* knockout samples.

Default parameters:
- Adjusted p-value cutoff: 0.05.
- Log2 fold-change threshold: 0.

### 3.6 MultiQC

MultiQC was added to aggregate quality-control and quantification reports across samples.

The rule was included in the final target of the workflow to ensure that the report is generated as part of a complete pipeline execution.

## 4. Workflow Validation

The workflow was executed locally during development and subsequently submitted to the cluster using SLURM.

The cluster execution completed successfully:

| Metric | Result |
|---|---|
| SLURM Job ID | 47187 |
| Job status | COMPLETED |
| Snakemake steps | 29/29 |
| Elapsed time | 00:02:26 |
| Maximum recorded memory usage | Approximately 2.8 GB |

The cluster execution generated the expected DESeq2 outputs and MultiQC report.

The following evidence is included in `cluster_run_47187/`:

- `run_snakemake.sbatch`
- `slurm-47187.out`
- Rule execution logs
- `de_results.tsv`
- `pca.pdf`
- `volcano.pdf`
- `multiqc_report.html`

## 5. Default Parameter Results

The default-parameter analysis produced the following results during local execution:

| Metric | Result |
|---|---:|
| Total genes analysed | 6,571 |
| Differentially expressed genes | 2,253 |
| Upregulated genes | 1,027 |
| Downregulated genes | 1,226 |

The adjusted p-value threshold was 0.05.

The results indicate substantial transcriptional differences between WT and *snf2* knockout samples.

### Biological Validation

The SNF2 gene (YOR290C) was strongly downregulated in the knockout comparison.

This is an important biological sanity check because the knockout is expected to affect the expression measurement of the targeted gene.

PCA was used to examine sample-level variation and the relationship between samples. The PCA plot is provided in the DESeq2 output directory.

## 6. Parameter Exploration

Two parameters were independently investigated to understand their effects on the analysis.

### 6.1 Salmon k-mer Length

The default Salmon k-mer length of 31 was changed to 19.

| Metric | Default (k=31) | Modified (k=19) |
|---|---:|---:|
| Differentially expressed genes | 2,253 | 2,266 |
| Upregulated genes | 1,027 | 1,035 |
| Downregulated genes | 1,226 | 1,231 |
| Mean mapping rate | ~83.04% | ~85.11% |

The k-mer 19 experiment produced a modest increase in the number of detected differentially expressed genes and an approximately 2.07 percentage-point increase in mean mapping rate.

This suggests that the choice of k-mer length can influence transcript quantification and downstream differential expression results.

### 6.2 DESeq2 Adjusted P-value Threshold

The adjusted p-value cutoff was changed from 0.05 to 0.01 while keeping the other parameters unchanged.

| Metric | Default (padj = 0.05) | Modified (padj = 0.01) |
|---|---:|---:|
| Differentially expressed genes at the respective cutoff | 2,253 | 1,648 |

As expected, the stricter adjusted p-value threshold reduced the number of genes classified as differentially expressed.

For a common comparison at an adjusted p-value cutoff of 0.05, the modified run contained 2,243 significant genes, compared with 2,253 in the default run. This small difference may arise from changes in the upstream analysis only if those changes occurred; the padj-only experiment itself should otherwise preserve the underlying statistical estimates.

The parameter-specific results and YAML files are retained in the repository.

## 7. Reproducibility Probe

A reproducibility probe was performed by changing the Salmon k-mer length from 31 to 23 in `my_params_task5.yaml`.

A Snakemake dry run was performed before execution. The dry run predicted 16 jobs:

- 1 Salmon index job.
- 12 Salmon quantification jobs.
- 1 DESeq2 job.
- 1 MultiQC job.
- 1 final aggregate (`all`) job.

The fastp and transcript-to-gene mapping steps were not scheduled for rerun.

This behaviour is expected because changing the Salmon index parameter invalidates the index and its downstream quantification outputs. DESeq2 and MultiQC must then be rerun because their input files depend on the updated quantification results.

The dry-run output is included as `task5_dryrun.txt`.

## 8. Workflow Visualisation

Two visualisations were generated:

- `dag.pdf`: Shows the directed acyclic graph of the workflow.
- `rulegraph.pdf`: Shows the dependencies between Snakemake rules.

These visualisations provide an overview of the workflow structure and execution dependencies.

## 9. Quality Control

MultiQC successfully aggregated reports from all 12 samples, including:

- 12 fastp reports.
- 12 Salmon reports.
- 12 fragment-length distribution reports.
- 12 library-format reports.

The consolidated report is available at `cluster_run_47187/multiqc/multiqc_report.html`.

## 10. Conclusion

A complete Snakemake-based RNA-seq workflow was implemented for the comparison of WT and *snf2* knockout yeast samples.

The workflow successfully completed all 29 Snakemake steps in a SLURM batch job. DESeq2 identified differentially expressed genes, and the expected downregulation of SNF2 (YOR290C) provided a biological sanity check.

Parameter exploration demonstrated that Salmon k-mer length can influence mapping and downstream results, while a stricter DESeq2 adjusted p-value threshold reduces the number of genes classified as significant.

The completed workflow, execution evidence, parameter files, and analysis outputs are provided in this repository.

## 11. Reproducibility and Limitations

The analysis is reproducible through the Snakefile, configuration files, parameter YAML files, and rule-specific Conda environments.

The original assignment configuration was preserved. Cluster-specific input paths were handled separately during execution.

The reported parameter comparisons are based on the local development runs. The successful cluster batch execution used the default analysis parameters.

The analysis identifies statistical associations in gene expression and does not, by itself, establish causal mechanisms for all differentially expressed genes.
