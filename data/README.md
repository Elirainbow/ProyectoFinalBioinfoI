# Procedencia de los datos

## Descripción general

Los datos utilizados en este proyecto corresponden a siete registros de la proteína priónica PrP, codificada por el gen PRNP, obtenidos de las bases de datos públicas NCBI RefSeq, UniProt y Protein Data Bank (PDB).

Se utilizaron cuatro registros de *Bos taurus* y tres de *Homo sapiens* para realizar comparaciones intraespecíficas e interespecíficas de las secuencias de aminoácidos.

## Secuencias originales

| Archivo | Especie | Base de datos | Accesión | Longitud |
|---|---|---|---|---:|
| Bos_taurus_A6YK35.fasta | Bos taurus | UniProt | A6YK35 (SV=1) | 264 |
| Bos_taurus_P10279.fasta | Bos taurus | UniProt | P10279 (SV=2) | 264 |
| Bos_taurus_sequence.fasta | Bos taurus | NCBI RefSeq | NP_851358.2 | 264 |
| Bos_taurus_sequence_2.fasta | Bos taurus | NCBI RefSeq | NP_001258555.1 | 264 |
| human_healthy.fasta | Homo sapiens | NCBI RefSeq | NP_000302.1 | 253 |
| human_Creutzfeldt_Jakob.fasta | Homo sapiens | PDB | 1FKC, cadena A | 142 |
| human_insomnio.fasta | Homo sapiens | PDB | 3HEQ, cadena B | 142 |

## Fechas de descarga

- Secuencias bovinas: 1 de diciembre del 2026.
- Secuencias humanas: 2 de diciembre del 2026.

## Procedimiento de obtención

Las secuencias se descargaron en formato FASTA desde las bases de datos correspondientes, utilizando sus números de accesión.

Se consultó UniProt mediante la accesión P10279, se seleccionó la opción de descarga en formato FASTA y se almacenó el archivo como data/Bos_taurus_P10279.fasta.

## Archivos derivados

- `bos_taurus_all.fasta`: contiene los cuatro registros bovinos.
- `human_all.fasta`: contiene los tres registros humanos.
- `all.fasta`: contiene los siete registros utilizados en la comparación interespecífica.

## Integridad de los archivos

Se calcularon los checksums MD5 de los archivos FASTA mediante:

`md5sum data/*.fasta`

Los resultados se encuentran almacenados en `data/checksums.md5`.

## Consideraciones sobre los datos

Los registros de las bases de datos no representan necesariamente individuos biológicos independientes. No se dispone de información clínica suficiente para clasificar todos los registros como procedentes de individuos sanos o enfermos.

Los registros estructurales de PDB presentan longitudes inferiores a las proteínas precursoras completas, lo que debe considerarse durante la interpretación de los alineamientos.
