#' Tabla de Contingencia de TDE entre Sexo y Pareja.
#'
#' Genera una tabla de contingencia que muestra la prevalencia de Trabajo Doméstico Exclusivo entre Sexo y Pareja.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
contingencia_sexo_pareja <- function(casen, salida) {
# Generando tabla de contingencia entre pareja y sexo.
# ----------------------------------------------------
pasex <- casen %>%
group_by( # Agrupar por sexo y pareja.
    factor(
        x = sexo,
        levels = c(1, 2),
        labels = c("Hombre", "Mujer")
    ),
    factor(
        x = pareja,
        levels = c(0, 1),
        labels = c("Sin Pareja", "Con Pareja")
    )
) %>% 
summarise( # Resumir para obtener el total por grupo, el TDE y la prevalencia.
    total = n(),
    TDE = sum(trabajo_domestico_ex == 1),
    prevalencia_d = TDE / total,
    prevalencia_p = paste(round(prevalencia_d * 100, digits = 2), "%", sep = ""),
    .groups = "drop" # Deshacer los grupos.
)

data.frame( # Creando tabla de contingencia.
    filas = c("Hombre", "Mujer"), # Primera columna es sexo.
    pareja_sin = c(pasex$prevalencia_p[1], pasex$prevalencia_p[3]), # Segunda columna es sin pareja.
    pareja_con = c(pasex$prevalencia_p[2], pasex$prevalencia_p[4]) # Tercera columna es con pareja.
) %>%
kbl(
    col.names = c("Sexo", "Sin Pareja", "Con Pareja"),
    align = "c"
) %>%
kable_styling(
    bootstrap_options = c("hover", "bordered", "striped")
) %>%
add_header_above(
    header = c(" " = 1, "Pareja" = 2)
) %>%
save_kable(file.path(salida, "Tabla de Contingencia Sexo-Pareja.html"))
print("Guardado en: Tabla de Contingencia Sexo-Pareja.html")
}
