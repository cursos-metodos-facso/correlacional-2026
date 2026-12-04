#' Tabla de Correlación entre TDE y Nivel Educativo.
#'
#' Genera una tabla de correlación correspondiente a TDE y Nivel Educativo.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
tabla_correlación_tde_nivel_educativo <- function(casen, salida) {
# Calculando correlación y significancia.
# --------------------------------
educ_sig <- fisher.test(casen$trabajo_domestico_ex, casen$nivel_educacional, simulate.p.value = TRUE, B = 10000)
educ_cor <- cramerV(table(casen$trabajo_domestico_ex, casen$nivel_educacional))

# Creando Tabla.
# --------------
cor_tab <- data.frame(
    variable = c( # Variable correlacionada.
        "Nivel Educativo"
    ),
    correlación = c( # Correlación estimada.
        unname(educ_cor)
    ),
    valor_p = c( # Valor P (para significancia).
        educ_sig[["p.value"]] %>% { if_else(. < 0.00000001, "< 0.00000001", as.character(round(., digits = 8))) }
    ),
    método_cor = c(
        "Cramér's V"
    ),
    método_sig = c(
        educ_sig[["method"]]
    )
) %>%
kbl(
    align = "c",
    col.names = c("Variable", "Correlación", "Valor P", "Coeficiente", "Prueba"),
    format.args = list(scientific = FALSE)
) %>%
column_spec(
    column = 3,
    extra_css = "white-space:nowrap;" # Tercera columna ocupa solo una linea.
) %>%
kable_styling(
    bootstrap_options = c("hover", "bordered")
) %>%
save_kable(file.path(salida, "Tabla de Correlación Nivel Educativo y TDE.html"))
print("Guardado en: Tabla de Correlación Nivel Educativo y TDE.html")
}