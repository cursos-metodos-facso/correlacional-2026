# ESTADÍSTICA CORRELACIONAL 2026 · PREPARACIÓN DE DATOS
# Completar desde la carpeta raíz del proyecto (donde está index.qmd).
# No modificar la base original. Utilizar rutas relativas.

# 1. Cargar los paquetes necesarios
library(dplyr)


# 2. Importar los datos desde input/data/original/
#    Identificar el formato real (p. ej., .csv, .rds, .dta, .RData).
base96 <- readRDS("input/data/original/base96.RDS")
n_original <- nrow(base96)


# 3. Seleccionar las variables de interés y los casos pertinentes
#    Conservar un concepto central y al menos dos variables explicativas.
items_confianza <- c("conf_partidos", "conf_congreso", "conf_gobierno",
                     "conf_tribunales", "conf_minpublico")

datos <- base96 %>%
  select(
    conf_partidos   = confianza_6_j,
    conf_congreso   = confianza_6_k,
    conf_gobierno   = confianza_6_i,
    conf_tribunales = confianza_6_d,
    conf_minpublico = confianza_6_p,
    eval_democracia = democracia_20,
    ingresos        = bienestar_21,
    pond, estrato, secu
  ) %>%
  mutate(across(everything(), ~ as.numeric(haven::zap_labels(.x))))

# 4. Revisar valores perdidos y códigos especiales de no respuesta
#    Documentar N original, criterios de exclusión y N analítico.
cat("Respuestas -8 o -9 en las preguntas de confianza:\n")
print(sapply(datos[items_confianza],
             function(x) sum(x %in% c(-8, -9), na.rm = TRUE)))

# 5. Recodificar y etiquetar las variables según el cuestionario
#    Justificar las transformaciones y respetar el nivel de medición.
datos <- datos %>%
  mutate(
    across(all_of(items_confianza),
           ~ ifelse(.x %in% 1:4, 5 - .x, NA_real_)),
    eval_democracia = ifelse(eval_democracia %in% 1:5,
                            eval_democracia, NA_real_),
    ingresos = ifelse(ingresos %in% 1:4, 5 - ingresos, NA_real_),
    confianza = rowMeans(across(all_of(items_confianza)), na.rm = FALSE),
    eval_dem_lab = factor(eval_democracia, levels = 1:5,
                          labels = c("Muy mal", "Mal", "Regular", "Bien", "Muy bien")),
    eval_dem_cat = cut(eval_democracia, breaks = c(0, 2, 3, 5),
                       labels = c("Mal o muy mal", "Regular", "Bien o muy bien")),
    ingresos_cat = factor(ingresos, levels = 1:4,
                          labels = c("Grandes dificultades", "Algunas dificultades",
                                     "Les alcanza justo", "Les alcanza bien")),
    alcanza = factor(ifelse(is.na(ingresos), NA_real_,
                            ifelse(ingresos >= 3, 1, 0)),
                     levels = c(0, 1),
                     labels = c("No les alcanza", "Les alcanza"))
  )
# identificar casos completos
datos <- datos %>%
  mutate(caso_valido = complete.cases(confianza, eval_democracia, ingresos))

datos_validos <- datos %>% filter(caso_valido)

cat("Casos perdidos por variable de análisis:\n")
print(colSums(is.na(datos[, c("confianza", "eval_democracia", "ingresos")])))
cat("N original:", n_original, "\n")
cat("Casos excluidos:", sum(!datos$caso_valido), "\n")
cat("N analítico:", nrow(datos_validos), "\n")

# 6. Guardar la base procesada en input/data/proc/
#    Mantener intacto el archivo original.
dir.create("input/data/proc", recursive = TRUE, showWarnings = FALSE)
saveRDS(datos, "input/data/proc/cep96_proc.rds")
saveRDS(datos_validos, "input/data/proc/cep96_casos_completos.rds")


