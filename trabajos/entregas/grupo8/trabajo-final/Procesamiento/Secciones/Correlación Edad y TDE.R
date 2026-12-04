#' Tabla de Correlación entre TDE y Edad.
#'
#' Genera una tabla de correlación correspondiente a TDE y Edad.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
tabla_correlación_tde_edad <- function(casen, salida) {
# Calculando correlación y significancia.
# --------------------------------
edad_sig <- fisher.test(casen$trabajo_domestico_ex, casen$edad, simulate.p.value = TRUE, B = 10000)
edad_cor <- cramerV(table(casen$trabajo_domestico_ex, casen$edad))

# Creando Tabla.
# --------------
cor_tab <- data.frame(
    variable = c( # Variable correlacionada.
        "Edad"
    ),
    correlación = c( # Correlación estimada.
        unname(edad_cor)
    ),
    valor_p = c( # Valor P (para significancia).
        edad_sig[["p.value"]] %>% { if_else(. < 0.00000001, "< 0.00000001", as.character(round(., digits = 8))) }
    ),
    método_cor = c(
        "Cramér's V"
    ),
    método_sig = c(
        edad_sig[["method"]]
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
save_kable(file.path(salida, "Tabla de Correlación Edad y TDE.html"))
print("Guardado en: Tabla de Correlación Edad y TDE.html")
}

