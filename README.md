# Nextflow NGS QC Pipeline

## Overview

A reproducible Nextflow DSL2 workflow for automated quality control of paired-end next-generation sequencing (NGS) FASTQ files.

This pipeline performs read quality assessment using FastQC and generates aggregated quality reports using MultiQC.

## Workflow
FASTQ files --> FastQC --> MultiQC --> QC Summary Report

## Tools Used

### Workflow Management
- Nextflow DSL2

### Quality Control
- FastQC
- MultiQC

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

### MultiQC output
multiqc_report.html

- 'multiqc_report.html' combines FastQC results from all samples into a single summary report.

## Running the Pipeline

Clone the repository:

git clone https://github.com/nivepulsub/nextflow-ngs-qc.git
cd nextflow-ngs-qc

Run: 
nextflow run main.nf