source("packages.R")

dir.create("outputs", showWarnings = FALSE, recursive = TRUE)

# Normaliza nomes de colunas da mesma forma em qualquer SO e locale. Nao usa
# iconv(..., "ASCII//TRANSLIT"), cujo resultado muda com a plataforma (o sinal
# ordinal de "N\u00ba" vira "o" no Linux, por exemplo). Aqui ele e descartado.
normalize_names <- function(x) {
  accented <- paste0(
    "\u00e1\u00e0\u00e2\u00e3\u00e4\u00e9\u00e8\u00ea\u00eb\u00ed\u00ec\u00ee\u00ef",
    "\u00f3\u00f2\u00f4\u00f5\u00f6\u00fa\u00f9\u00fb\u00fc\u00e7\u00f1",
    "\u00c1\u00c0\u00c2\u00c3\u00c4\u00c9\u00c8\u00ca\u00cb\u00cd\u00cc\u00ce\u00cf",
    "\u00d3\u00d2\u00d4\u00d5\u00d6\u00da\u00d9\u00db\u00dc\u00c7\u00d1"
  )
  plain <- "aaaaaeeeeiiiiooooouuuucnAAAAAEEEEIIIIOOOOOUUUUCN"

  x <- chartr(accented, plain, enc2utf8(x))
  for (sign in c("\u00ba", "\u00aa", "\u00b0")) x <- gsub(sign, "", x, fixed = TRUE)
  x <- gsub("[^A-Za-z0-9]+", "_", x)
  x <- chartr(paste(LETTERS, collapse = ""), paste(letters, collapse = ""), x)
  gsub("^_|_$", "", x)
}

check_columns <- function(data, expected) {
  missing_columns <- setdiff(expected, names(data))
  if (length(missing_columns) > 0) {
    stop(
      "Colunas esperadas ausentes na planilha: ", paste(missing_columns, collapse = ", "),
      ". Colunas encontradas: ", paste(names(data), collapse = ", "), ".",
      call. = FALSE
    )
  }
}

data_path <- file.path("data", "raw", "descriptive_statistics_tables.xlsx")
base <- readxl::read_excel(data_path, sheet = "Tabela 1.1")
names(base) <- normalize_names(names(base))
check_columns(base, c(
  "estado_civil", "grau_de_instrucao", "n_de_filhos",
  "salario", "regiao_de_procedencia", "idade"
))

# Mantem os acentos no CSV (UTF-8) mesmo sob LC_ALL=C, em que write.csv
# gravaria "M<U+00E9>dio" no lugar de "Medio" com acento.
as_utf8_bytes <- function(x) {
  x <- enc2utf8(x)
  Encoding(x) <- "unknown"
  x
}

# Ausentes (NA) entram como categoria propria e contam no denominador.
frequency_table <- function(x) {
  counts <- table(x, useNA = "ifany")
  data.frame(
    category = as_utf8_bytes(names(counts)),
    count = as.integer(counts),
    percentage = round(as.numeric(prop.table(counts)) * 100, 2)
  )
}

write.csv(frequency_table(base$estado_civil), file.path("outputs", "estado_civil_frequency.csv"), row.names = FALSE)
write.csv(frequency_table(base$grau_de_instrucao), file.path("outputs", "grau_instrucao_frequency.csv"), row.names = FALSE)
write.csv(frequency_table(base$regiao_de_procedencia), file.path("outputs", "regiao_procedencia_frequency.csv"), row.names = FALSE)
write.csv(frequency_table(base$n_de_filhos), file.path("outputs", "numero_filhos_frequency.csv"), row.names = FALSE)

# Ausentes (NA) sao excluidos do calculo, nao tratados como zero: n e o total de
# valores usados e missing o de ausentes. Em numero_filhos so os casados tem valor.
numeric_summary <- data.frame(
  metric = c("idade", "salario", "numero_filhos"),
  n = c(sum(!is.na(base$idade)), sum(!is.na(base$salario)), sum(!is.na(base$n_de_filhos))),
  missing = c(sum(is.na(base$idade)), sum(is.na(base$salario)), sum(is.na(base$n_de_filhos))),
  mean = c(mean(base$idade, na.rm = TRUE), mean(base$salario, na.rm = TRUE), mean(base$n_de_filhos, na.rm = TRUE)),
  median = c(median(base$idade, na.rm = TRUE), median(base$salario, na.rm = TRUE), median(base$n_de_filhos, na.rm = TRUE)),
  variance = c(var(base$idade, na.rm = TRUE), var(base$salario, na.rm = TRUE), var(base$n_de_filhos, na.rm = TRUE)),
  sd = c(sd(base$idade, na.rm = TRUE), sd(base$salario, na.rm = TRUE), sd(base$n_de_filhos, na.rm = TRUE))
)

write.csv(numeric_summary, file.path("outputs", "numeric_summary.csv"), row.names = FALSE)

png(file.path("outputs", "estado_civil_barplot.png"), width = 1200, height = 800)
barplot(table(base$estado_civil), main = "Estado Civil", col = "steelblue")
dev.off()

png(file.path("outputs", "idade_histogram.png"), width = 1200, height = 800)
hist(base$idade, main = "Distribuicao de Idade", xlab = "Idade", col = "gray80", border = "white")
dev.off()

png(file.path("outputs", "salario_boxplot.png"), width = 1200, height = 800)
boxplot(base$salario, main = "Boxplot de Salario", col = "tomato")
dev.off()

cat("Analise descritiva concluida. Resultados salvos em outputs/.\n")
