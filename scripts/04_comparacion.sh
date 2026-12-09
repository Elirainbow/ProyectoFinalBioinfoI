#!/bin/bash

# Objetivo: evaluar la concordancia entre MAFFT y Clustal Omega
# Entrada: alineamientos de ambos programas
# Salida: estadísticas de concordancia y tabla TSV
# Ejecución: bash scripts/04_comparacion.sh

set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p resultados

# Concordancia global mediante T-Coffee
for grupo in PRNP prnp_humanos todas
do
    t_coffee -other_pg aln_compare \
        -al1 "alineamientos/${grupo}_clustalo.aln" \
        -al2 "alineamientos/${grupo}_mafft.fasta" \
        > "resultados/${grupo}_comparacion.txt"
done

# Concordancia por columna para el conjunto completo
python3 scripts/acuerdo_por_columna.py \
    alineamientos/todas_clustalo.aln \
    alineamientos/todas_mafft.fasta \
    --ref NP_000302.1 \
    --umbral 0.5 \
    > resultados/acuerdo.tsv \
    2> resultados/acuerdo_regiones.txt
