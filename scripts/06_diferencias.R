library(dplyr)

leer_fasta <- function(ruta) {
  lineas <- readLines(ruta)
  inicio <- grep("^>", lineas)
  fin <- c(inicio[-1] - 1, length(lineas))
  seqs <- mapply(function(i, f) paste(lineas[(i + 1):f], collapse = ""), inicio, fin)
  nombres <- sub("\\s.*$", "", sub("^>", "", lineas[inicio]))
  nombres <- ifelse(grepl("\\|", nombres),
                    sapply(strsplit(nombres, "\\|"), `[`, 2), nombres)
  setNames(toupper(seqs), nombres)
}

secuencias <- leer_fasta("alineamientos/todas_mafft.fasta")
names(secuencias)   # confirma los identificadores

ref_bovino <- "P10279"
ref_humano <- "NP_000302.1"

b <- strsplit(secuencias[[ref_bovino]], "")[[1]]
h <- strsplit(secuencias[[ref_humano]], "")[[1]]

# Numeración propia de cada secuencia, sin contar gaps
pos_b <- cumsum(!(b %in% c("-", ".")))
pos_h <- cumsum(!(h %in% c("-", ".")))

comparables <- !(b %in% c("-", ".")) & !(h %in% c("-", "."))
distintas   <- comparables & b != h

diferencias <- data.frame(
  columna        = which(distintas),
  pos_bovino     = pos_b[distintas],
  residuo_bovino = b[distintas],
  pos_humano     = pos_h[distintas],
  residuo_humano = h[distintas]
) |>
  mutate(cambio = paste0(residuo_bovino, pos_bovino, " / ",
                         residuo_humano, pos_humano))

diferencias

write.table(diferencias, "tablas/diferencias_humano_bovino.tsv",
            sep = "\t", row.names = FALSE, quote = FALSE)