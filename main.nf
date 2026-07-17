#!/usr/bin/env nextflow

nextflow.enable.dsl=2

process FASTQC {

    conda 'bioconda::fastqc'
    tag "${sample}"

    publishDir "results/fastqc", mode: "copy"

    input:
    tuple val(sample), path(reads)

    output:
    path "*_fastqc.html", emit: fastqc_html
    path "*_fastqc.zip", emit: fastqc_zip

    script:
    """
    fastqc ${reads}
    """
}

process MULTIQC {

    conda 'bioconda::multiqc'
    publishDir 'results/