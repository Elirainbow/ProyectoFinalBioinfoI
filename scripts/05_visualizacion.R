##prearar entorno
library(ggplot2)
library(dplyr)

dir.create("tablas", showWarnings = FALSE)
dir.create("figuras", showWarnings = FALSE)

##Tabla de resultados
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

estadisticas

write.table(
  estadisticas,
  "tablas/estadisticas_alineamientos.tsv",
  sep = "\t",
  row.names = FALSE,
  quote = FALSE
)

##Grafica de identidad
p_identidad <- ggplot(
  estadisticas,
  aes(
    x = comparacion,
    y = identidad,
    fill = comparacion
  )
) +
  geom_col(width = 0.65) +
  geom_text(
    aes(label = paste0(identidad, "%")),
    vjust = -0.5
  ) +
  scale_fill_manual(
    values = c(
      "Humanos-humanos" = "#4682B4",
      "Bovinos-bovinos" = "#32936F",
      "Conjunto completo" = "#E09F3E"
    )
  ) +
  scale_y_continuous(limits = c(0, 110)) +
  labs(
    title = "Identidad promedio de las secuencias de PRNP",
    x = "Grupo de comparación",
    y = "Identidad (%)"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

p_identidad

ggsave(
  "figuras/identidad_promedio.png",
  plot = p_identidad,
  width = 8,
  height = 5,
  dpi = 300
)

# Importación de la tabla de concordancia

acuerdo <- read.delim(
  "resultados/acuerdo.tsv",
  na.strings = c("NA", "")
)

# Validación de los datos

stopifnot(
  nrow(acuerdo) == 264,
  !anyDuplicated(acuerdo$columna),
  all(acuerdo$acuerdo >= 0 &
        acuerdo$acuerdo <= 1,
      na.rm = TRUE)
)

# Selección de columnas con baja concordancia

desacuerdo <- acuerdo |>
  filter(acuerdo < 0.5)
p_acuerdo <- ggplot(
  acuerdo,
  aes(x = columna, y = acuerdo)
) +
  geom_line(color = "steelblue") +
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
  labs(
    title = "Concordancia entre MAFFT y Clustal Omega",
    subtitle = "Alineamiento de siete registros de PRNP",
    x = "Columna del alineamiento",
    y = "Proporción de pares concordantes"
  ) +
  theme_minimal()

p_acuerdo

ggsave(
  "figuras/concordancia.png",
  plot = p_acuerdo,
  width = 8,
  height = 4,
  dpi = 300
)

##Crear una función de identidad
calcular_identidad <- function(seq1, seq2) {
  
  a <- strsplit(seq1, "")[[1]]
  b <- strsplit(seq2, "")[[1]]
  
  comparables <- !(a %in% c("-", ".")) &
    !(b %in% c("-", "."))
  
  if (!any(comparables)) {
    return(NA_real_)
  }
  
  sum(a[comparables] == b[comparables]) /
    sum(comparables) * 100
}

##Construir la matriz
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

round(matriz, 2)

write.table(
  round(matriz, 2),
  "tablas/identidad_por_pares.tsv",
  sep = "\t",
  quote = FALSE,
  col.names = NA
)

##Mapa de calor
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
    aes(label = round(identidad, 1)),
    size = 3
  ) +
  scale_fill_gradient(
    low = "#F7E7C6",
    high = "#32825C",
    limits = c(0, 100)
  ) +
  coord_equal() +
  labs(
    title = "Matriz de identidad de PRNP",
    x = "Secuencia",
    y = "Secuencia",
    fill = "Identidad (%)"
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(
      angle = 45,
      hjust = 1
    )
  )

p_matriz

ggsave(
  "figuras/matriz_identidad.png",
  plot = p_matriz,
  width = 9,
  height = 7,
  dpi = 300
)

#Matriz de identidad por especie
especies <- c(
  "A6YK35" = "Bovino",
  "P10279" = "Bovino",
  "NP_001258555.1" = "Bovino",
  "NP_851358.2" = "Bovino",
  "1FKC" = "Humano",
  "NP_000302.1" = "Humano",
  "3HEQ" = "Humano"
)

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

#documentar cantidad de posiciones
contar_comparables <- function(seq1, seq2) {
  
  a <- strsplit(seq1, "")[[1]]
  b <- strsplit(seq2, "")[[1]]
  
  sum(
    !(a %in% c("-", ".")) &
      !(b %in% c("-", "."))
  )
}

comparaciones$posiciones_comparables <- mapply(
  contar_comparables,
  secuencias[comparaciones$secuencia1],
  secuencias[comparaciones$secuencia2]
)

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

resumen

write.table(
  comparaciones,
  "tablas/comparaciones_por_pares.tsv",
  sep = "\t",
  row.names = FALSE,
  quote = FALSE
)

write.table(
  resumen,
  "tablas/identidad_por_especie.tsv",
  sep = "\t",
  row.names = FALSE,
  quote = FALSE
)