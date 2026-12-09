#!/bin/bash

# Objetivo: agrupar las secuencias proteicas de PRNP
# Entrada: archivos FASTA originales de data/
# Salida: tres archivos FASTA agrupados
# Ejecución: bash scripts/01_preparacion.sh

set -euo pipefail

# Cambiar a la raíz del proyecto
cd "$(dirname "$0")/.."

# Agrupar las secuencias bovinas
cat data/Bos_taurus_A6YK35.fasta \
    data/Bos_taurus_P10279.fasta \
    data/Bos_taurus_sequence_2.fasta \
    data/Bos_taurus_sequence.fasta \
    > data/bos_taurus_all.fasta

# Agrupar las secuencias humanas
cat data/human_Creutzfeldt_Jakob.fasta \
    data/human_healthy.fasta \
    data/human_insomnio.fasta \
    > data/human_all.fasta

# Agrupar ambas especies
cat data/bos_taurus_all.fasta \
    data/human_all.fasta \
    > data/all.fasta

# Verificar el número de secuencias
grep -c "^>" data/bos_taurus_all.fasta
grep -c "^>" data/human_all.fasta
grep -c "^>" data/all.fasta

# Obtener estadísticas de las secuencias
seqkit stats -a \
    data/bos_taurus_all.fasta \
    data/human_all.fasta \
    data/all.fasta

