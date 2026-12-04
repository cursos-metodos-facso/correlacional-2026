#' Tabla de Criterios de Cohen.
#'
#' Genera una tabla que contiene los criterios originales de Cohen para 1 grado de libertad.
#'
#' @param salida Directorio de salida.
#'
#' @export
tabla_cohen <- function(salida) {
# Criterios de Cohen.
# -------------------
data.frame(
    Intervalo = c("0.10-0.29", "0.30-0.49", "0.50-1.00"),
    Criterio = c("Pequeño", "Mediano", "Grande")
) %>%
kbl(
    align = "c",
    col.names = c("Intervalo", "Criterio")
) %>%
kable_styling(
    bootstrap_options = c("hover", "bordered")
) %>%
add_header_above(
    header = c("Criterios de Cohen" = 2)
) %>%
save_kable(file.path(salida, "Tabla de Criterios de Cohen.html"))
print("Guardado en: Tabla de Criterios de Cohen.html")
}