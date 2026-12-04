#' Tabla de Correlación de TDE por Sexo.
#'
#' Genera una tabla que contiene la correlación entre el Trabajo Doméstico Exclusivo y los dos sexos por separado.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
tabla_correlación_pareja_por_sexo <- function(casen, salida) {
    # Generando tabla de correlación de pareja diferenciada por sexo.
# ---------------------------------------------------------------
casen_hombre <- filter( # Filtrar por hombres.
    .data = casen,
    sexo == 1
)

casen_mujer <- filter( # Filtrar por mujeres.
    .data = casen,
    sexo == 2
)

# Correlación pareja hombre.
h_pareja_sig <- chisq.test(casen_hombre$trabajo_domestico_ex, casen_hombre$pareja)
h_pareja_cor <- cramerV(table(casen_hombre$trabajo_domestico_ex, casen_hombre$pareja))
# Correlación pareja mujer.
m_pareja_sig <- chisq.test(casen_mujer$trabajo_domestico_ex, casen_mujer$pareja)
m_pareja_cor <- cramerV(table(casen_mujer$trabajo_domestico_ex, casen_mujer$pareja))

cor_sexo_tab <- data.frame(
    sexo = c(
        "Hombre",
        "Mujer"
    ),
    correlación = c(
        h_pareja_cor,
        m_pareja_cor
    ),
    valor_p = c(
        h_pareja_sig[["p.value"]] %>% { if_else(. < 0.00000001, "< 0.00000001", as.character(.)) },
        m_pareja_sig[["p.value"]] %>% { if_else(. < 0.00000001, "< 0.00000001", as.character(.)) }
    ),
    tamaño = c(
        dim(casen_hombre)[1],
        dim(casen_mujer)[1]
    ),
    método = c(
        "Chi Cuadrado + V de Cramer",
        "Chi Cuadrado + V de Cramer"
    )
) %>%
kbl(
    align = "c",
    col.names = c("Sexo", "Correlación", "Valor P", "N", "Método"),
    format.args = list(scientific = FALSE)
) %>%
kable_styling(
    bootstrap_options = c("hover", "bordered")
) %>%
save_kable(file.path(salida, "Tabla de Pareja Filtrada por Sexo.html"))
print("Guardado en: Tabla de Pareja Filtrada por Sexo.html")
}