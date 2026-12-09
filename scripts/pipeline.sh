#!/bin/bash

# Pipeline general del proyecto de proteínas priónicas
# Ejecutar en una copia limpia del repositorio
# Uso: bash scripts/pipeline.sh

set -euo pipefail

cd "$(dirname "$0")/.."

echo "Paso 1: preparación de secuencias"
bash scripts/01_preparacion.sh

echo "Paso 2: alineamientos multiples"
bash scripts/02_alineamientos.sh

echo "Paso 3: estadisticas descriptivas"
bash scripts/03_estadisticas.sh

echo "Paso 4: comparacion de algoritmos"
bash scripts/04_comparacion.sh

echo "Paso 5: analisis y visualizacion en R"
Rscript scripts/05_visualizacion.R

echo "Paso 6: renderizado del reporte"
quarto render

echo "Pipeline finalizado"

