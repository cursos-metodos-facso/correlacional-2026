#' Visualización TDE y Nivel Educativo.
#'
#' Genera un gráfico de columnas entre Trabajo Doméstico Exclusivo y el Nivel Educativo.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
visualizar_tde_nivel_educativo <- function(casen, salida) {
# Visualizando trabajo doméstico exclusivo y nivel educativo.
# ------------------------------------------------
prevalencia <- casen %>%
group_by(nivel_educacional) %>%
summarise( # Obteniendo prevalencia por nivel educacional.
    total_trabajo = sum(trabajo_domestico_ex == 1), # Cantidad de observaciones en trabajo.
    total_muestra = n() # Cantidad de observaciones en muestra.
) %>%
mutate(
    distr_trabajo = total_trabajo / sum(total_trabajo), # Densidad de observaciones en trabajo.
    distr_muestra = total_muestra / sum(total_muestra) # Densidad de observaciones en muestra.
)

pivot_longer(
    data = prevalencia,
    cols = c(distr_trabajo, distr_muestra),
    names_to = "grupo",
    values_to = "porcentaje"
) %>%
ggplot( # Creando un gráfico de columnas agrupadas.
    mapping = aes(
        x = factor(nivel_educacional),
        y = porcentaje,
        fill = grupo
    )
) + 
geom_col(
    position = "dodge"
) +
scale_y_continuous(
    labels = scales::label_percent() # En porcentaje.
) +
scale_x_discrete(
    labels = c(
        "Ninguno",
        "Sala cuna",
        "Jardín Infantil",
        "Prekínder-Kínder",
        "Educación Básica",
        "Educación Media",
        "Técnico",
        "Profesional",
        "Magíster",
        "Doctorado"
    )
) +
scale_fill_manual(
    values = c(
        distr_trabajo = "#75BFC2",
        distr_muestra = "#F58C76"
    ),
    labels = c("Muestra", "TDE")
) +
labs(
    x = "Nivel Educativo",
    y = "Prevalencia de Trabajo Doméstico Exclusivo",
    fill = "Grupos de Comparación"
) +
theme_minimal() +
theme(
    axis.text.x = element_text(
        angle = 45, # Rotar el texto 45°
        hjust = 1
    )
)
ggsave(file.path(salida, "Visualización Nivel Educativo.png"))
print("Guardado en: Visualización Nivel Educativo.png")
}