# Comparación intra e interespecífica de las proteínas priónicas de Bos taurus y Homo sapiens

## Integrantes

- Ángel Alonso García Ramírez
- Elizabeth Jiménez Meráz
- Fernanda Venegas García

## Información académica

- Universidad Nacional Autónoma de México (UNAM).
- Escuela Nacional de Estudios Superiores, Unidad Juriquilla.
- Licenciatura en Ciencias Genómicas.
- Materia: Bioinformática I.
- Semestre: [indicar semestre].
- Fecha: diciembre de 2026.

## Descripción del proyecto

El proyecto tiene como finalidad comparar las secuencias de aminoácidos de la proteína priónica PrP, codificada por el gen PRNP, dentro de las especies Bos taurus y Homo sapiens, así como entre ambas especies.

Se emplearon herramientas bioinformáticas de alineamiento múltiple, estadísticas descriptivas y visualización gráfica para evaluar la identidad de las secuencias y la concordancia entre algoritmos.

## Pregunta de investigación

¿Cómo se diferencian intra e interespecíficamente las secuencias proteicas de PrP de Bos taurus y Homo sapiens?

## Resumen

[Incorporar la versión definitiva del abstract del reporte.]

## Reporte

- Fuente: `ProyectoFinalBioinfoI.qmd`.
- Reporte publicado: [incorporar enlace de GitHub Pages una vez comprobado].

## Archivos

| Archivo o directorio | Descripción |
|---|---|
| data/ | Secuencias originales y conjuntos FASTA. |
| data/README.md | Procedencia y accesiones de las secuencias. |
| data/checksums.md5 | Verificación de integridad de los archivos. |
| scripts/ | Scripts para reproducir el análisis. |
| alineamientos/ | Alineamientos de MAFFT y Clustal Omega. |
| resultados/ | Estadísticas y archivos intermedios. |
| tablas/ | Tablas de resultados finales. |
| figuras/ | Figuras del proyecto. |
| visualizacion/ | Visualizaciones de alineamientos. |
| ProyectoFinalBioinfoI.qmd | Fuente del reporte Quarto. |
| docs/ | Reporte HTML publicado. |

## Dependencias

- Bash.
- MAFFT.
- Clustal Omega.
- Easel.
- SeqKit.
- T-Coffee.
- Jalview.
- Python 3.
- R.
- ggplot2.
- dplyr.
- Quarto.

## Reproducción del análisis

Desde la raíz del repositorio, ejecutar los scripts en el siguiente orden, utilizando un entorno que contenga las dependencias necesarias:

1. `bash scripts/01_preparacion.sh`
2. `bash scripts/02_alineamientos.sh`
3. `bash scripts/03_estadisticas.sh`
4. `bash scripts/04_comparacion.sh`
5. `Rscript scripts/05_visualizacion.R`
6. `quarto render ProyectoFinalBioinfoI.qmd`

Se recomienda realizar la reproducción en una copia limpia del proyecto para evitar sobrescribir resultados existentes.

Las figuras de Jalview se generaron mediante la apertura de los alineamientos correspondientes y su exportación en formato SVG.

## Versiones de software

| Programa | Versión |
|---|---|
| MAFFT | 7.526 |
| Clustal Omega | 1.2.4 |
| SeqKit | 2.10.1 |
| Easel | [completar] |
| T-Coffee | [completar] |
| Jalview | 2.11.5.3|
| Python | [completar] |
| R | 4.6.1 |
| Quarto | 1.10.18 |

Las versiones de los paquetes de R se incluyen en la sección de reproducibilidad del reporte.

## Referencias

- Sievers et al. (2011). Fast, scalable generation of high-quality protein multiple sequence alignments using Clustal Omega. Molecular Systems Biology, 7, 539. DOI: 10.1038/msb.2011.75.
- Katoh y Standley (2013). MAFFT multiple sequence alignment software version 7: improvements in performance and usability. Molecular Biology and Evolution, 30(4), 772–780. DOI: 10.1093/molbev/mst010.
- Colby y Prusiner (2011). Prions. Cold Spring Harbor Perspectives in Biology, 3(1), a006833. DOI: 10.1101/cshperspect.a006833.


# ProyectoFinalBioinfoI
Este es un repositorio creado exclusivamente para colaborar en el Proyecto Final de la materia de Bioinformática I

#modulos y versiones usadas
mafft --version
v7.526 (2024/Apr/26)

clustalo --version
1.2.4

seqkit version
seqkit v2.10.1
