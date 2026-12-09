#!/bin/bash

# Objetivo: generar alineamientos múltiples de PRNP
# Entrada: archivos FASTA agrupados
# Salida: alineamientos CLUSTAL y FASTA
# Ejecución: bash scripts/02_alineamientos.sh

set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p alineamientos resultados

# Alineamientos bovinos

clustalo \
    -i data/bos_taurus_all.fasta \
    -o alineamientos/PRNP_clustalo.aln \
    --outfmt=clu \
    --threads=1

mafft \
    --localpair \
    --maxiterate 1000 \
    --thread 1 \
    data/bos_taurus_all.fasta \
    > alineamientos/PRNP_mafft.fasta \
    2> resultados/PRNP_mafft.log

# Alineamientos humanos

clustalo \
    -i data/human_all.fasta \
    -o alineamientos/prnp_humanos_clustalo.aln \
    --outfmt=clu \
    --threads=1

mafft \
    --localpair \
    --maxiterate 1000 \
    --thread 1 \
    data/human_all.fasta \
    > alineamientos/prnp_humanos_mafft.fasta \
    2> resultados/prnp_humanos_mafft.log

# Alineamientos interespecíficos

clustalo \
    -i data/all.fasta \
    -o alineamientos/todas_clustalo.aln \
    --outfmt=clu \
    --threads=1

mafft \
    --localpair \
    --maxiterate 1000 \
    --thread 1 \
    data/all.fasta \
    > alineamientos/todas_mafft.fasta \
    2> resultados/todas_mafft.log
