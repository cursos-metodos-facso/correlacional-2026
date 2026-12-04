#' Visualización TDE y Edad
#'
#' Genera un gráfico de densidad entre Trabajo Doméstico Exclusivo y Edad.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
visualizar_tde_edad <- function(casen, salida) {
# Visualizando trabajo doméstico exclusivo y edad.
# ------------------------------------------------
ggplot( # Creando un gráfico de densidad utilizando la función de Kernel.
    data = casen,
    mapping = aes(x = edad, fill = factor(trabajo_domestico_ex))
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
    x = "Edad",
    y = "Densidad de Probabilidad",
    fill = "Trabajo Doméstico Exclusivo"
) +
scale_fill_discrete( # Nombres de la Dicotómica.
  labels = c("No realiza", "Realiza")
) +
scale_x_continuous( # Escala del Eje X.
    breaks = seq(0, 110, by = 5)
) +
theme_minimal() # Fondo mucho más ameno.
ggsave(file.path(salida, "Visualización Edad.png"))
print("Guardado en: Visualización Edad.png")
}
