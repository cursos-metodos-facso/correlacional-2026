#' Tabla de Correlación entre TDE y Sexo.
#'
#' Genera una tabla de correlación correspondiente a TDE y Sexo.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
tabla_correlación_tde_sexo <- function(casen, salida) {
# Calculando correlación y significancia.
# --------------------------------
sexo_sig <- chisq.test(casen$trabajo_domestico_ex, casen$sexo)
sexo_cor <- cramerV(table(casen$trabajo_domestico_ex, casen$sexo))

# Creando Tabla.
# --------------
cor_tab <- data.frame(
    variable = c( # Variable correlacionada.
        "Sexo"
    ),
    correlación = c( # Correlación estimada.
        unname(sexo_cor)
    ),
    valor_p = c( # Valor P (para significancia).
        sexo_sig[["p.value"]] %>% { if_else(. < 0.00000001, "< 0.00000001", as.character(round(., digits = 8))) }
    ),
    método_cor = c(
        "Cramér's V"
    ),
    método_sig = c(
        sexo_sig[["method"]]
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
save_kable(file.path(salida, "Tabla de Correlación Sexo y TDE.html"))
print("Guardado en: Tabla de Correlación Sexo y TDE.html")
}