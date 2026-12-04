#' Tabla de descriptivos para variables continuas.
#'
#' Genera una tabla con los principales descriptivos para las variables continuas.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
tabla_descriptivos_continuas <- function(casen, salida) {
# Calculamos el N total.
# ----------------------
N_total <- nrow(casen)

# TABLA 1: Descriptivos de variables continuas.
# ---------------------------------------------
tabla_continuas <- tibble(
  Variable = c("Edad", "Hijos tenidos"),
  Media = c(mean(casen$edad, na.rm = TRUE), mean(casen$hijos, na.rm = TRUE)),
  Desv_Est = c(sd(casen$edad, na.rm = TRUE), sd(casen$hijos, na.rm = TRUE)),
  Mediana = c(median(casen$edad, na.rm = TRUE), median(casen$hijos, na.rm = TRUE)),
  P25 = c(quantile(casen$edad, 0.25, na.rm = TRUE), quantile(casen$hijos, 0.25, na.rm = TRUE)),
  P75 = c(quantile(casen$edad, 0.75, na.rm = TRUE), quantile(casen$hijos, 0.75, na.rm = TRUE)),
  Min = c(min(casen$edad, na.rm = TRUE), min(casen$hijos, na.rm = TRUE)),
  Max = c(max(casen$edad, na.rm = TRUE), max(casen$hijos, na.rm = TRUE)),
  N_Valido = c(sum(!is.na(casen$edad)), sum(!is.na(casen$hijos)))
) %>%
  mutate(across(where(is.numeric), ~round(.x, 1)))

tabla_continuas %>%
  kbl(caption = "Tabla 1: Descriptivos de variables continuas") %>%
  kable_styling(bootstrap_options = c("hover", "bordered")) %>%
  save_kable(file.path(salida, "Tabla de Descriptivos Continua.html"))
  print("Guardado en: Tabla de Descriptivos Continua.html")

# IC para Edad
# ------------
t.test(casen$edad, conf.level = 0.95)
}