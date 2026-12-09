#!/bin/bash

# Objetivo: obtener estadísticas de los alineamientos
# Entrada: alineamientos .aln y .fasta
# Salida: estadísticas descriptivas en resultados/
# Ejecución: bash scripts/03_estadisticas.sh

set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p resultados

# Evaluar los tres grupos
for grupo in PRNP prnp_humanos todas
do
    # Estadísticas de Clustal Omega
    esl-alistat \
        "alineamientos/${grupo}_clustalo.aln" \
        > "resultados/${grupo}_clustalo_alistat.txt"

    # Estadísticas de MAFFT
    esl-alistat \
        "alineamientos/${grupo}_mafft.fasta" \
        > "resultados/${grupo}_mafft_alistat.txt"

    # Convertir CLUSTAL a FASTA alineado
    esl-reformat afa \
        "alineamientos/${grupo}_clustalo.aln" \
        > "alineamientos/${grupo}_clustalo.fasta"

    # Comparar estadísticas
    seqkit stats -a -T \
        "alineamientos/${grupo}_clustalo.fasta" \
        "alineamientos/${grupo}_mafft.fasta" \
        > "resultados/${grupo}_seqkit.tsv"
done

# Número de secuencias bovinas distintas
seqkit rmdup -s data/bos_taurus_all.fasta |
    grep -c "^>" \
    > resultados/bovinos_secuencias_unicas.txt
