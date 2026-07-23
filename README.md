# Nextflow NGS QC Pipeline

## Overview

A reproducible Nextflow DSL2 workflow for automated quality control of paired-end next-generation sequencing (NGS) FASTQ files.

This pipeline performs:
- Initial quality assessment using **FastQC**
- Adapter trimming and quality filtering using **fastp**
- Post-trimming quality assessment using **FastQC**
- Aggregated quality reporting using **MultiQC**

## Workflow
FASTQ files --> FastQC --> FASTP --> FASTQC (trimmed reads) --> MultiQC --> QC Summary Report

## Tools Used

### Workflow Management
- Nextflow DSL2

### Quality Control
- FastQC 
    Initial quality assessment of raw sequencing reads
    Quality assessment of trimmed reads
- FASTP
    Adapter trimming
    Low-quality read filtering
    Generates HTML and JSON reports
- MultiQC
    Aggregates FastQC and fastp reports into a single interactive report

### Programming / Environment
- Bash
- Linux
- Conda

## Input

The pipeline accepts paired-end FASTQ files:
sample1_R1.fastq
sample1_R2.fastq

## Output

The pipeline generates quality control reports:
### FastQC outputs
sample1_1_fastqc.html	sample1_1_fastqc.zip	sample1_2_fastqc.html	sample1_2_fastqc.zip

- '.html' files contain interactive quality assessment reports.
- '.zip' files contain the underlying FastQC data used for downstream aggregation.

### FASTP outputs
sample1_fastp.html		sample1_fastp.json		sample1_trimmed_1.fastq.gz	sample1_trimmed_2.fastq.gz

- Trimmed paired-end FASTQ files
- HTML report summarizing filtering and trimming
- JSON report for downstream aggregation by MultiQC

### MultiQC output
multiqc_report.html

- 'multiqc_report.html' combines FastQC and fastp results from all samples into a single summary report.

## Running the Pipeline 

Clone the repository:

git clone https://github.com/nivepulsub/nextflow-ngs-qc.git
cd nextflow-ngs-qc

Run: 
nextflow run main.nf