#' Visualización TDE y Pareja.
#'
#' Genera un gráfico de barras apiladas entre Trabajo Doméstico Exclusivo y si se tiene o no pareja.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
visualizar_tde_pareja <- function(casen, salida) {
# Visualizando trabajo doméstico exclusivo y pareja.
# --------------------------------------------------
ggplot(
    data = casen,
    mapping = aes(
        x = factor(
            x = pareja,
            levels = c(0, 1),
            labels = c("Sin Pareja", "Con Pareja")
        ), # Sexo categórica.
        fill = factor(trabajo_domestico_ex) # TDE categórica.
    )
) +
geom_bar(
    position = "fill" # Barras al 100%
) +
labs(
    x = "Pareja",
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
ggsave(file.path(salida, "Visualización Pareja.png"))
print("Guardado en: Visualización Pareja.png")
}