#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="batch_results"
mkdir -p "${OUT_DIR}/clean_fq" "${OUT_DIR}/fastp_reports" "${OUT_DIR}/fastqc" "${OUT_DIR}/logs"


echo "===[$(date '+%F %T')] 开始批量质控流程 ==="

while read -r SAMPLE; do
     [ -z "${SAMPLE}" ] && continue
     echo ">>> 正在处理样本:${SAMPLE}"

     fastp \
          -i "${SAMPLE}_R1.fastq.gz" \
          -I "${SAMPLE}_R2.fastq.gz" \
          -o "${OUT_DIR}/clean_fq/${SAMPLE}_clean_R1.fastq.gz" \
          -O "${OUT_DIR}/clean_fq/${SAMPLE}_clean_R2.fastq.gz" \
          -h "${OUT_DIR}/fastp_reports/${SAMPLE}_fastp.html" \
          -j "${OUT_DIR}/fastp_reports/${SAMPLE}_fastp.json" \
          --thread 4 \
          2> "${OUT_DIR}/logs/${SAMPLE}_fastp.log"

     fastqc -t 4 --outdir "${OUT_DIR}/fastqc" \
         "${OUT_DIR}/clean_fq/${SAMPLE}_clean_R1.fastq.gz" \
         "${OUT_DIR}/clean_fq/${SAMPLE}_clean_R2.fastq.gz" \
         > "${OUT_DIR}/logs/${SAMPLE}_fastqc.log" 2>&1

done < samples.txt

echo ">>> 正在用 MultiQC 汇总全批次报告..."
multiqc -f -o "${OUT_DIR}" -n batch_multiqc_summary.html "${OUT_DIR}/fastp_reports" "${OUT_DIR}/fastqc"

echo "===[$(date '+%F %T')] 全部样本质控完成! ==="
