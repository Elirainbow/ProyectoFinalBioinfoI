# ============================================================
# 05_visualizacion.R
# Proyecto final de Bioinformática I
# Análisis intra e interespecífico de PRNP
# Homo sapiens y Bos taurus
#
# Ejecución desde la raíz del repositorio:
# Rscript scripts/05_visualizacion.R
# ============================================================


# 1. Preparar el entorno --------------------------------------

library(ggplot2)
library(dplyr)

dir.create("tablas", showWarnings = FALSE)
dir.create("figuras", showWarnings = FALSE)


# 2. Tabla general de estadísticas ----------------------------

estadisticas <- data.frame(
  comparacion = c(
    "Humanos-humanos",
    "Bovinos-bovinos",
    "Conjunto completo"
  ),
  secuencias = c(3, 4, 7),
  columnas = c(253, 264, 264),
  residuos = c(537, 1056, 1593),
  identidad = c(99.1, 100, 95.1),
  concordancia = c(100, 100, 99.5)
)

print(estadisticas)

write.table(
  estadisticas,
  "tablas/estadisticas_alineamientos.tsv",
  sep = "\t",
  row.names = FALSE,
  quote = FALSE
)


# 3. Importar los resultados de concordancia ------------------

acuerdo <- read.delim(
  "resultados/acuerdo.tsv",
  na.strings = c("NA", "")
)

# Validar los datos

stopifnot(
  nrow(acuerdo) == 264,
  !anyDuplicated(acuerdo$columna),
  all(acuerdo$acuerdo >= 0 &
        acuerdo$acuerdo <= 1,
      na.rm = TRUE)
)

# Identificar columnas con concordancia menor al 50 %

desacuerdo <- acuerdo |>
  filter(acuerdo < 0.5)

print(desacuerdo)


# 4. Gráfica de concordancia entre algoritmos -----------------

p_acuerdo <- ggplot(
  acuerdo,
  aes(x = columna, y = acuerdo)
) +
  geom_line(
    color = "steelblue",
    linewidth = 0.7
  ) +
  geom_hline(
    yintercept = 0.5,
    linetype = "dashed",
    color = "grey50"
  ) +
  geom_point(
    data = desacuerdo,
    color = "red",
    size = 3
  ) +
  geom_text(
    data = desacuerdo,
    aes(label = columna),
    vjust = -1,
    color = "red"
  ) +
  scale_y_continuous(
    limits = c(0, 1.05),
    breaks = seq(0, 1, 0.25)
  ) +
  labs(
    title = "Concordancia entre MAFFT y Clustal Omega",
    subtitle = "Alineamiento de siete registros de PRNP",
    x = "Columna del alineamiento",
    y = "Proporción de pares concordantes",
    caption = "En rojo: columnas con concordancia inferior al 50 %."
  ) +
  theme_minimal()

print(p_acuerdo)

ggsave(
  "figuras/concordancia.png",
  plot = p_acuerdo,
  width = 8,
  height = 4,
  dpi = 300
)


# 5. Importar el alineamiento FASTA ---------------------------

leer_fasta <- function(archivo) {
  
  lineas <- readLines(archivo)
  lineas <- trimws(lineas)
  
  # Eliminar líneas vacías
  lineas <- lineas[nzchar(lineas)]
  
  # Localizar los encabezados
  encabezados <- which(startsWith(lineas, ">"))
  
  stopifnot(
    length(encabezados) > 0,
    encabezados[1] == 1
  )
  
  # Identificar el final de cada secuencia
  finales <- c(
    encabezados[-1] - 1,
    length(lineas)
  )
  
  # Unir las líneas de cada secuencia
  secuencias <- vapply(
    seq_along(encabezados),
    function(i) {
      
      if (finales[i] <= encabezados[i]) {
        stop("Se encontró una secuencia vacía.")
      }
      
      paste0(
        lineas[(encabezados[i] + 1):finales[i]],
        collapse = ""
      )
    },
    character(1)
  )
  
  # Extraer los identificadores
  ids <- sub("^>", "", lineas[encabezados])
  ids <- sub("[[:space:]].*$", "", ids)
  
  # Simplificar los identificadores de UniProt y PDB
  ids <- sub(
    "^(sp|tr|pdb)\\|([^|]+)\\|.*$",
    "\\2",
    ids
  )
  
  secuencias <- toupper(secuencias)
  names(secuencias) <- ids
  
  return(secuencias)
}


# Importar el alineamiento de humanos y bovinos

secuencias <- leer_fasta(
  "alineamientos/todas_clustalo.fasta"
)

# Validar el alineamiento

stopifnot(
  length(secuencias) == 7,
  !anyDuplicated(names(secuencias)),
  all(nchar(secuencias) == 264)
)

print(names(secuencias))
print(nchar(secuencias))


# 6. Función para calcular identidad --------------------------

calcular_identidad <- function(seq1, seq2) {
  
  a <- strsplit(seq1, "")[[1]]
  b <- strsplit(seq2, "")[[1]]
  
  stopifnot(length(a) == length(b))
  
  # Excluir posiciones con gaps en cualquiera de las secuencias
  comparables <- !(a %in% c("-", ".")) &
    !(b %in% c("-", "."))
  
  if (!any(comparables)) {
    return(NA_real_)
  }
  
  identidad <- sum(
    a[comparables] == b[comparables]
  ) / sum(comparables) * 100
  
  return(identidad)
}


# 7. Función para contar posiciones comparables ---------------

contar_comparables <- function(seq1, seq2) {
  
  a <- strsplit(seq1, "")[[1]]
  b <- strsplit(seq2, "")[[1]]
  
  stopifnot(length(a) == length(b))
  
  sum(
    !(a %in% c("-", ".")) &
      !(b %in% c("-", "."))
  )
}


# 8. Construir la matriz de identidad -------------------------

n <- length(secuencias)

matriz <- matrix(
  NA_real_,
  nrow = n,
  ncol = n,
  dimnames = list(
    names(secuencias),
    names(secuencias)
  )
)

for (i in seq_len(n)) {
  
  for (j in seq_len(n)) {
    
    matriz[i, j] <- calcular_identidad(
      secuencias[i],
      secuencias[j]
    )
  }
}

print(round(matriz, 2))

write.table(
  round(matriz, 2),
  "tablas/identidad_por_pares.tsv",
  sep = "\t",
  quote = FALSE,
  col.names = NA
)


# 9. Construir un mapa de calor ------------------------------

identidad_larga <- as.data.frame(
  as.table(matriz)
)

colnames(identidad_larga) <- c(
  "secuencia1",
  "secuencia2",
  "identidad"
)

p_matriz <- ggplot(
  identidad_larga,
  aes(
    x = secuencia1,
    y = secuencia2,
    fill = identidad
  )
) +
  geom_tile(color = "white") +
  geom_text(
    aes(label = sprintf("%.1f", identidad)),
    size = 3.5
  ) +
  scale_fill_gradient(
    low = "#F7E7C6",
    high = "#32825C",
    limits = c(0, 100)
  ) +
  coord_equal() +
  labs(
    title = "Matriz de identidad de las secuencias de PRNP",
    subtitle = "Comparación intra e interespecífica",
    x = "Secuencia",
    y = "Secuencia",
    fill = "Identidad (%)",
    caption = "Se excluyeron las posiciones con gaps."
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(
      angle = 45,
      hjust = 1
    ),
    panel.grid = element_blank()
  )

print(p_matriz)

ggsave(
  "figuras/matriz_identidad.png",
  plot = p_matriz,
  width = 9,
  height = 7,
  dpi = 300
)


# 10. Identificar la especie de cada secuencia ----------------

especies <- c(
  "A6YK35" = "Bovino",
  "P10279" = "Bovino",
  "NP_001258555.1" = "Bovino",
  "NP_851358.2" = "Bovino",
  "1FKC" = "Humano",
  "NP_000302.1" = "Humano",
  "3HEQ" = "Humano"
)

# Comprobar que todas las secuencias estén clasificadas

stopifnot(
  all(names(secuencias) %in% names(especies))
)


# 11. Obtener las comparaciones únicas ------------------------

pares <- which(
  upper.tri(matriz),
  arr.ind = TRUE
)

comparaciones <- data.frame(
  secuencia1 = rownames(matriz)[pares[, 1]],
  secuencia2 = colnames(matriz)[pares[, 2]],
  identidad = matriz[pares]
)

comparaciones <- comparaciones |>
  mutate(
    especie1 = unname(especies[secuencia1]),
    especie2 = unname(especies[secuencia2]),
    
    grupo = case_when(
      
      especie1 == "Bovino" &
        especie2 == "Bovino" ~ "Bovinos-bovinos",
      
      especie1 == "Humano" &
        especie2 == "Humano" ~ "Humanos-humanos",
      
      TRUE ~ "Humanos-bovinos"
    )
  )


# Añadir el número de posiciones comparables

comparaciones$posiciones_comparables <- mapply(
  contar_comparables,
  secuencias[comparaciones$secuencia1],
  secuencias[comparaciones$secuencia2]
)

print(comparaciones)

write.table(
  comparaciones,
  "tablas/comparaciones_por_pares.tsv",
  sep = "\t",
  row.names = FALSE,
  quote = FALSE
)


# 12. Resumir la identidad por grupo --------------------------

resumen <- comparaciones |>
  group_by(grupo) |>
  summarise(
    numero_pares = n(),
    
    identidad_promedio = mean(
      identidad,
      na.rm = TRUE
    ),
    
    identidad_minima = min(
      identidad,
      na.rm = TRUE
    ),
    
    identidad_maxima = max(
      identidad,
      na.rm = TRUE
    ),
    
    .groups = "drop"
  )

resumen$grupo <- factor(
  resumen$grupo,
  levels = c(
    "Humanos-humanos",
    "Bovinos-bovinos",
    "Humanos-bovinos"
  )
)

resumen <- resumen |>
  arrange(grupo)

print(resumen)

write.table(
  resumen,
  "tablas/identidad_por_especie.tsv",
  sep = "\t",
  row.names = FALSE,
  quote = FALSE
)


# 13. Gráfica de identidad por grupo --------------------------

p_identidad <- ggplot(
  resumen,
  aes(
    x = grupo,
    y = identidad_promedio,
    fill = grupo
  )
) +
  geom_col(width = 0.65) +
  geom_text(
    aes(
      label = sprintf(
        "%.2f%%",
        identidad_promedio
      )
    ),
    vjust = -0.5,
    size = 4
  ) +
  scale_fill_manual(
    values = c(
      "Humanos-humanos" = "#4682B4",
      "Bovinos-bovinos" = "#32936F",
      "Humanos-bovinos" = "#E09F3E"
    )
  ) +
  scale_y_continuous(
    limits = c(0, 110),
    breaks = seq(0, 100, 20)
  ) +
  labs(
    title = "Identidad promedio de las secuencias de PRNP",
    subtitle = "Comparación intra e interespecífica",
    x = "Grupo de comparación",
    y = "Identidad promedio (%)",
    caption = "Identidad calculada entre pares, excluyendo gaps."
  ) +
  theme_minimal() +
  theme(
    legend.position = "none",
    panel.grid.major.x = element_blank()
  )

print(p_identidad)

ggsave(
  "figuras/identidad_promedio.png",
  plot = p_identidad,
  width = 8,
  height = 5,
  dpi = 300
)


# 14. Finalización --------------------------------------------

message("Análisis y visualización finalizados correctamente.")