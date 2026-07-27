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

process BOWTIE2_INDEX {

    conda 'bioconda::bowtie2'
    publishDir "results/bowtie2_index", mode: "copy"

    input:
    path genome

    output:
    path "rel606.*.bt2", emit: bowtie2_index

    script:
    """
    bowtie2-build ${genome} rel606
    """
}

process BOWTIE2 {

    conda 'bioconda::bowtie2'
    tag "${sample}"
    publishDir "results/bowtie2", mode: "copy"

    input:
    tuple val(sample), path(reads)
    path index_files

    output:
    tuple val(sample), path("${sample}.sam"), emit: sam

    script:
    """
    bowtie2 \
        -x rel606 \
        -1 ${reads[0]} \
        -2 ${reads[1]} \
        -S ${sample}.sam
    """
}

process SAMTOOLS_SORT {

    conda 'bioconda::samtools'

    tag "${sample}"

    publishDir "results/samtools", mode: "copy"

    input:
    tuple val(sample), path(sam)

    output:
    tuple val(sample),
          path("${sample}.sorted.bam"),
          path("${sample}.sorted.bam.bai"),
          emit: sorted_bam

    script:
    """
    samtools view -b ${sam} > ${sample}.bam

    samtools sort \
        ${sample}.bam \
        -o ${sample}.sorted.bam

    samtools index ${sample}.sorted.bam
    """
}

process SAMTOOLS_FLAGSTAT {

    conda 'bioconda::samtools'

    tag "${sample}"

    publishDir "results/samtools", mode: "copy"

    input:
    tuple val(sample), path(bam), path(bai)

    output:
    path "${sample}.flagstat.txt", emit: flagstat

    script:
    """
    samtools flagstat ${bam} > ${sample}.flagstat.txt
    """
}

process SAMTOOLS_STATS {

    conda 'bioconda::samtools'

    tag "${sample}"

    publishDir "results/samtools", mode: "copy"

    input:
    tuple val(sample),
          path(bam),
          path(bai)

    output:
    path "${sample}.stats.txt"

    script:
    """
    samtools stats ${bam} > ${sample}.stats.txt
    """
}

process SAMTOOLS_COVERAGE {

    conda 'bioconda::samtools'

    tag "${sample}"

    publishDir "results/samtools", mode: "copy"

    input:
    tuple val(sample),
          path(bam),
          path(bai)

    output:
    path "${sample}.coverage.txt", emit: coverage

    script:
    """
    samtools coverage ${bam} > ${sample}.coverage.txt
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
    genome_ch = Channel.fromPath("references/*.fna")
    index = BOWTIE2_INDEX(genome_ch)
    aligned = BOWTIE2(trimmed.trimmed_reads, index.bowtie2_index)
    bam = SAMTOOLS_SORT(aligned.sam)
    flagstat = SAMTOOLS_FLAGSTAT(bam.sorted_bam)
    stats = SAMTOOLS_STATS(bam.sorted_bam)
    coverage = SAMTOOLS_COVERAGE(bam.sorted_bam)

}
