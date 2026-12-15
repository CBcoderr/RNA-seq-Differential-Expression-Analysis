
# =============================================================================
# CGSB Assignment - Track A: RNA-seq differential expression in yeast
# Question: which genes change expression when SNF2 is deleted (WT vs snf2)?
# =============================================================================

import os
import pandas as pd

# ---- Settings ---------------------------------------------------------------
configfile: "config.local.yaml"

# Sample sheet
samples = pd.read_csv(config["samples"], sep="\t").set_index("sample", drop=False)
SAMPLES = samples.index.tolist()
READS = config["reads_dir"].rstrip("/")


# ---- Target: final files ----------------------------------------------------
rule all:
    input:
        "results/deseq2/de_results.tsv",
        "results/deseq2/volcano.pdf",
        "results/deseq2/pca.pdf",
        "results/multiqc/multiqc_report.html"


# ---- Step 1: read trimming and QC with fastp -------------------------------
rule fastp:
    input:
        lambda wc: os.path.join(READS, samples.loc[wc.sample, "fastq"])
    output:
        reads="results/trimmed/{sample}.fastq.gz",
        json="results/trimmed/{sample}.fastp.json",
        html="results/trimmed/{sample}.fastp.html"
    params:
        qualified_quality=config["fastp"]["qualified_quality"],
        length_required=config["fastp"]["length_required"]
    threads: 2
    log:
        "logs/fastp/{sample}.log"
    conda:
        "envs/qc.yaml"
    shell:
        """
        fastp \
            -i {input} \
            -o {output.reads} \
            -q {params.qualified_quality} \
            -l {params.length_required} \
            -j {output.json} \
            -h {output.html} \
            -w {threads} \
            > {log} 2>&1
        """


# ---- Step 2: build the Salmon index ----------------------------------------
rule salmon_index:
    input:
        config["transcriptome"]
    output:
        directory("results/salmon_index")
    params:
        k=config["salmon"]["kmer"]
    threads: 4
    log:
        "logs/salmon_index.log"
    conda:
        "envs/salmon.yaml"
    shell:
        "salmon index -t {input} -i {output} -k {params.k} -p {threads} &> {log}"


# ---- Step 3: quantify each sample with Salmon ------------------------------
rule salmon_quant:
    input:
        reads="results/trimmed/{sample}.fastq.gz",
        index="results/salmon_index"
    output:
        quant="results/salmon/{sample}/quant.sf"
    threads: 4
    log:
        "logs/salmon/{sample}.log"
    conda:
        "envs/salmon.yaml"
    shell:
        """
        salmon quant \
            -i {input.index} \
            -l A \
            -r {input.reads} \
            -p {threads} \
            --validateMappings \
            -o results/salmon/{wildcards.sample} \
            > {log} 2>&1
        """


# ---- Step 4: map transcripts to genes --------------------------------------
rule tx2gene:
    input:
        config["transcriptome"]
    output:
        "results/tx2gene.tsv"
    shell:
        r"""zcat {input} | grep '^>' | sed -E 's/^>(\S+).*gene:(\S+).*/\1\t\2/' > {output}"""


# ---- Step 5: differential expression with DESeq2 ---------------------------
rule deseq2:
    input:
        quants=expand("results/salmon/{sample}/quant.sf", sample=SAMPLES),
        tx2gene="results/tx2gene.tsv",
        samples=config["samples"]
    output:
        res="results/deseq2/de_results.tsv",
        volcano="results/deseq2/volcano.pdf",
        pca="results/deseq2/pca.pdf"
    params:
        padj=config["deseq2"]["padj"],
        lfc=config["deseq2"]["lfc_threshold"]
    log:
        "logs/deseq2.log"
    conda:
        "envs/deseq2.yaml"
    script:
        "scripts/deseq2.R"


# ---- Step 6: QC summary with MultiQC ---------------------------------------
rule multiqc:
    input:
        fastp=expand("results/trimmed/{sample}.fastp.json", sample=SAMPLES),
        quants=expand("results/salmon/{sample}/quant.sf", sample=SAMPLES)
    output:
        html="results/multiqc/multiqc_report.html"
    log:
        "logs/multiqc.log"
    conda:
        "envs/qc.yaml"
    shell:
        """
        mkdir -p results/multiqc
        multiqc results/trimmed results/salmon \
            -o results/multiqc \
            --filename multiqc_report.html \
            --force
            > {log} 2>&1
         """

