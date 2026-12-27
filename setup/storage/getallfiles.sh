#!/bin/bash

# Create the data directory if it doesn't exist
mkdir -p data

# Base URL
BASE_URL="https://chi.uc.chameleoncloud.org:7480/swift/v1/AUTH_e0c856ee4ad246d98d3b56069fd16e2f/genscale-store"

# List of files to download
FILES=(
    "100MB_R1.fastq.gz"
    "100MB_R2.fastq.gz"
    "1250MB_R1.fastq.gz"
    "1250MB_R2.fastq.gz"
    "1500MB_R1.fastq.gz"
    "1500MB_R2.fastq.gz"
    "1750MB_R1.fastq.gz"
    "1750MB_R2.fastq.gz"
    "200MB_R1.fastq.gz"
    "200MB_R2.fastq.gz"
    "2250MB_R1.fastq.gz"
    "2250MB_R2.fastq.gz"
    "2500MB_R1.fastq.gz"
    "2500MB_R2.fastq.gz"
    "2750MB_R1.fastq.gz"
    "2750MB_R2.fastq.gz"
    "3000MB_R1.fastq.gz"
    "3000MB_R2.fastq.gz"
    "300MB_R1.fastq.gz"
    "300MB_R2.fastq.gz"
    "3250MB_R1.fastq.gz"
    "3250MB_R2.fastq.gz"
    "400MB_R1.fastq.gz"
    "400MB_R2.fastq.gz"
    "725MB_R1.fastq.gz"
    "725MB_R2.fastq.gz"
    "850MB_R1.fastq.gz"
    "850MB_R2.fastq.gz"
    "GRCh38.d1.vd1.dict"
    "GRCh38.d1.vd1.fa"
    "GRCh38.d1.vd1.fa.amb"
    "GRCh38.d1.vd1.fa.ann"
    "GRCh38.d1.vd1.fa.bwt"
    "GRCh38.d1.vd1.fa.fai"
    "GRCh38.d1.vd1.fa.pac"
    "GRCh38.d1.vd1.fa.sa"
    "GRCh38.d1.vd1.tar.gz"
    "SRR062634_1500MB.bam"
    "SRR062634_bqsr.grp"
    "SRR062641_1.filt.fastq.gz"
    "SRR062641_2.filt.fastq.gz"
    "SRR24039105_1.fastq.gz"
    "SRR24039105_2.fastq.gz"
    "SRR24039108_150MB_1.fastq"
    "SRR24039108_150MB_2.fastq"
    "dbsnp_144.hg38.vcf.gz"
    "dbsnp_144.hg38.vcf.gz.tbi"
)

# Download each file
for file in "${FILES[@]}"; do
    wget -P data "$BASE_URL/$file"
done

echo "All files have been downloaded to the 'data' folder."