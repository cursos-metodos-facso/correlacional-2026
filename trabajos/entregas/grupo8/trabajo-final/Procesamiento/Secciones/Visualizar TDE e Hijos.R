#' Visualización TDE e Hijos.
#'
#' Genera un gráfico de densidad entre Trabajo Doméstico Exclusivo y  cantidad de Hijos.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
visualizar_tde_hijos <- function(casen, salida) {
# Visualizando trabajo doméstico exclusivo e hijos.
# ------------------------------------------------
ggplot( # Creando un gráfico de densidad utilizando la función de Kernel.
    data = na.omit(casen), # Omitiendo casos nulos de "hijos".
    mapping = aes(x = hijos, fill = factor(trabajo_domestico_ex))
) +
geom_density(
    alpha = 0.4, # Trasparencia del relleno.
    bw = 1 # Suavizado a 1 año de edad (básicamente sin suavizado).
) +
geom_density(
    mapping = aes(y = after_stat(density)),
    fill = NA,
    color = "#9D86AD",
    linewidth = 1,
    bw = 1
) +
labs(
    x = "Hijos",
    y = "Densidad de Probabilidad",
    fill = "Trabajo Doméstico Exclusivo"
) +
scale_fill_discrete( # Nombres de la Dicotómica.
  labels = c("No realiza", "Realiza")
) +
theme_minimal() # Fondo mucho más ameno.
ggsave(file.path(salida, "Visualización Hijos.png"))
print("Guardado en: Visualización Hijos.png")
}