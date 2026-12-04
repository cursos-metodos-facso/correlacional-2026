#' Tabla de Correlación entre TDE e Hijos Tenidos.
#'
#' Genera una tabla de correlación correspondiente a TDE e Hijos Tenidos.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
tabla_correlación_tde_hijos <- function(casen, salida) {
# Calculando correlación y significancia.
# --------------------------------
hijos_cor <- cor.test(casen$trabajo_domestico_ex, casen$hijos, method = "pearson")

# Creando Tabla.
# --------------
cor_tab <- data.frame(
    variable = c( # Variable correlacionada.
        "Hijos"
    ),
    correlación = c( # Correlación estimada.
        unname(hijos_cor[["estimate"]])
    ),
    valor_p = c( # Valor P (para significancia).
        hijos_cor[["p.value"]] %>% { if_else(. < 0.00000001, "< 0.00000001", as.character(round(., digits = 8))) }
    ),
    intervalo_inferior = c(
        hijos_cor[["conf.int"]][1]
    ),
    intervalo_superior = c(
        hijos_cor[["conf.int"]][2]
    ),
    método_cor = c(
        hijos_cor[["method"]]
    ),
    método_sig = c(
        "Student's t-test"
    )
) %>%
kbl(
    align = "c",
    col.names = c("Variable", "Correlación", "Valor P", "Inferior", "Superior", "Coeficiente", "Prueba"),
    format.args = list(scientific = FALSE)
) %>%
column_spec(
    column = 3,
    extra_css = "white-space:nowrap;" # Tercera columna ocupa solo una linea.
) %>%
kable_styling(
    bootstrap_options = c("hover", "bordered")
) %>%
add_header_above(
    c(" " = 3, "Intervalo de Confianza" = 2, " " = 2)
) %>%
save_kable(file.path(salida, "Tabla de Correlación Hijos y TDE.html"))
print("Guardado en: Tabla de Correlación Hijos y TDE.html")
}