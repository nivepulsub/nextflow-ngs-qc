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


process FASTP {

    conda 'bioconda::fastp'
    tag "${sample}"

    publishDir "results/fastp", mode: "copy"

    input:
    tuple val(sample), path(reads)

    output:
    tuple val(sample),
          path("${sample}_trimmed_*.fastq.gz"),
          emit: trimmed_reads

path("${sample}_fastp.html"), emit: fastp_html
path("${sample}_fastp.json"), emit: fastp_json

    script:
    """
    fastp \
        -i ${reads[0]} \
        -I ${reads[1]} \
        -o ${sample}_trimmed_1.fastq.gz \
        -O ${sample}_trimmed_2.fastq.gz \
        -h ${sample}_fastp.html \
        -j ${sample}_fastp.json
    """
}

process FASTQC_TRIMMED {

    conda 'bioconda::fastqc'
    tag "${sample}"

    publishDir "results/fastqc_trimmed", mode: "copy"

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
    publishDir 'results/multiqc', mode: 'copy'

    input:
    path fastqc_files

    output:
    path "multiqc_report.html"

    script:
    """
    multiqc .
    """
}

workflow {

    reads_ch = Channel.fromFilePairs(
        "data/*_{1,2}.fastq",
        checkIfExists: true
    )

    raw_qc = FASTQC(reads_ch)
    trimmed = FASTP(reads_ch)
    trimmed_qc = FASTQC_TRIMMED(trimmed.trimmed_reads)
    MULTIQC(
        raw_qc.fastqc_zip
            .mix(trimmed_qc.fastqc_zip)
            .mix(trimmed.fastp_json)
            .collect()
    )
}
