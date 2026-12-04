#' Tratamiento de casos nulos
#'
#' Calcula, tabula y grafica los casos nulos de una base de datos.
#'
#' @param casen Base de datos que será procesada.
#' @param entrada Directorio de entrada.
#' @param procesamiento Directorio de procesamiento.
#' @param salida Directorio de salida.
#'
#' @export
tratar_casos_nulos <- function(casen, entrada, procesamiento, salida) {
# Calculando casos nulos.
# -----------------------
nulos <- data.frame( # Creando dataframe con los casos nulos y su porcentaje.
    variable = names(casen),
    casos_nulos = unname(colSums(is.na(casen))),
    porcentaje_nulos = unname(colMeans(is.na(casen))) * 100
)

# Tabulándolos.
# ---------
kbl(nulos, # Estilizando una tabla con lo anterior.
    align = "c",
    col.names = c("Variable", "Casos Perdidos", "%")
) %>%
kable_styling(
    bootstrap_options = c("hover", "bordered")
) %>%
save_kable(file.path(salida, "Casos Nulos.html"))
print("Guardado en: Casos Nulos.html")

# Graficandolos.
# --------------
ggplot(
    data = nulos,
    mapping = aes(variable, porcentaje_nulos)
) +
geom_col(
    fill = "#6828FC"
) +
scale_y_continuous(
    breaks = seq(0, 100, by = 10),
    limits = c(0, 100)
) +
scale_x_discrete(
    labels = c("Edad", "Hijos", "Nivel Educacional", "Pareja", "Sexo", "TD Exclusivo")
) +
geom_text(
    mapping = aes(label = paste(as.character(round(porcentaje_nulos, digits = 1)), "%")),
    vjust = -1
) +
geom_text(
    mapping = aes(label = casos_nulos),
    vjust = 2,
    color = "white"
) +
xlab("Variable") +
ylab("% de Casos Nulos")
ggsave(file.path(salida, "Casos Nulos.png"))
print("Guardado en: Casos Nulos.png")

# Tratamiento listwise.
# ---------------------
casen <- na.omit(casen)
print("Casos Nulos Omitidos")
}