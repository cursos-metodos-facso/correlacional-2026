#' Tabla de descriptivos para variables categóricas.
#'
#' Genera una tabla con los principales descriptivos para las variables categóricas.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
tabla_descriptivos_categóricas <- function(casen, salida) {
# Calculamos el N total.
# ----------------------
N_total <- nrow(casen)

# TABLA 2: Descriptivos de categóricas.
# -------------------------------------
casen %>%
  select(sexo, pareja, nivel_educacional, trabajo_domestico_ex) %>%
  mutate(
    sexo = as.character(factor(sexo, levels = c(1, 2), labels = c("Hombre", "Mujer"))),
    pareja = as.character(factor(pareja, levels = c(0, 1), labels = c("Sin Pareja", "Con Pareja"))),
    nivel_educacional = as.character(nivel_educacional), 
    trabajo_domestico_ex = as.character(factor(trabajo_domestico_ex, levels = c(0, 1), labels = c("No realiza TDE", "Realiza TDE")))
  ) %>%
  pivot_longer(everything(), names_to = "Variable", values_to = "Categoria") %>%
  count(Variable, Categoria) %>%
  group_by(Variable) %>%
  mutate(Porcentaje = round((n / sum(n)) * 100, 1)) %>%
  kbl(caption = paste0("Tabla 2: Frecuencias de variables categóricas (N = ", N_total, ")")) %>%
  kable_styling(bootstrap_options = c("hover", "bordered")) %>%
  save_kable(file.path(salida, "Tabla de Descriptivos Categórica.html"))
  print("Guardado en: Tabla de Descriptivos Categórica.html")

# IC para TDE.
# ------------
prop.test(table(casen$trabajo_domestico_ex)["1"], nrow(casen), conf.level = 0.95)
}