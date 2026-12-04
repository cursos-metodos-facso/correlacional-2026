#' Visualización TDE y Sexo.
#'
#' Genera un gráfico de barras apiladas entre Trabajo Doméstico Exclusivo y sexo.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
visualizar_tde_sexo <- function(casen, salida) {
# Visualizando trabajo doméstico exclusivo y sexo.
# ------------------------------------------------
ggplot(
    data = casen,
    mapping = aes(
        x = factor( # Sexo categórica.
            x = sexo,
            levels = c(1, 2),
            labels = c("Hombre", "Mujer")
        ),
        fill = factor(trabajo_domestico_ex) # TDE categórica.
    )
) +
geom_bar(
    position = "fill" # Barras al 100%
) +
labs(
    x = "Sexo",
    y = "Distribución Porcentual",
    fill = "Trabajo Doméstico Exclusivo"
) +
scale_y_continuous(
    labels = scales::label_percent() # Etiquetas de porcentaje desde decimales.
) +
scale_fill_manual(
    values = c(
        "0" = "#F58C76",
        "1" = "#75BFC2"
    ),
    labels = c(
        "0" = "No realiza TDE",
        "1" = "Realiza TDE"
    )
) +
geom_text(
    mapping = aes( # Etiquetas de porcentaje. Divide frecuencias por total de barra.
        label = scales::percent(after_stat(count / ave(count, x, FUN = sum)))
    ),
    stat = "count", # Genera el estadístico count.
    position = position_fill(vjust = 0.5) # Deslinea por 0.5 .
) +
theme_minimal()
ggsave(file.path(salida, "Visualización Sexo.png"))
print("Guardado en: Visualización Sexo.png")
}