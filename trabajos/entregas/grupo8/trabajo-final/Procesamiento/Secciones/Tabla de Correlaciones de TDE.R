#' Tabla de Correlaciones de TDE.
#'
#' Genera una tabla que contiene las correlaciones de Trabajo Doméstico Exclusivo con el resto de variables.
#'
#' @param casen Base de datos que será procesada.
#' @param salida Directorio de salida.
#'
#' @export
tabla_correlaciones_tde <- function(casen, salida) {
# Generando tabla de correlación.
# --------------------------------

# Dicotómica-Continua: Simulación de Monter Carlo y V de Cramer por valores esperados demasiado bajos.
edad_sig <- fisher.test(casen$trabajo_domestico_ex, casen$edad, simulate.p.value = TRUE, B = 10000)
edad_cor <- cramerV(table(casen$trabajo_domestico_ex, casen$edad))
# Dicotómica-Continua: Pearson Punto Biserial.
hijos_cor <- cor.test(casen$trabajo_domestico_ex, casen$hijos, method = "pearson")
# Dicotómica-Ordinal: Simulación de Monte Carlo y V de Cramer por valores esperados demasiado bajos.
educ_sig <- fisher.test(casen$trabajo_domestico_ex, casen$nivel_educacional, simulate.p.value = TRUE, B = 10000)
educ_cor <- cramerV(table(casen$trabajo_domestico_ex, casen$nivel_educacional))
# Dicotómica-Dicotómica: Chi Cuadrado y V de Cramer.
pareja_sig <- chisq.test(casen$trabajo_domestico_ex, casen$pareja)
pareja_cor <- cramerV(table(casen$trabajo_domestico_ex, casen$pareja))
# Dicotómica-Dicotómica: Chi Cuadrado y V de Cramer.
sexo_sig <- chisq.test(casen$trabajo_domestico_ex, casen$sexo)
sexo_cor <- cramerV(table(casen$trabajo_domestico_ex, casen$sexo))

cor_tab <- data.frame(
    variable = c( # Variable correlacionada.
        "Edad",
        "Hijos",
        "Nivel Educativo",
        "Pareja",
        "Sexo"
    ),
    correlación = c( # Correlación estimada.
        edad_cor,
        hijos_cor[["estimate"]],
        educ_cor,
        pareja_cor,
        sexo_cor
    ),
    valor_p = c( # Valor P (para significancia).
        edad_sig[["p.value"]] %>% { if_else(. < 0.00000001, "< 0.00000001", as.character(round(., digits = 8))) },
        hijos_cor[["p.value"]] %>% { if_else(. < 0.00000001, "< 0.00000001", as.character(round(., digits = 8))) },
        educ_sig[["p.value"]] %>% { if_else(. < 0.00000001, "< 0.00000001", as.character(round(., digits = 8))) },
        pareja_sig[["p.value"]] %>% { if_else(. < 0.00000001, "< 0.00000001", as.character(round(., digits = 8))) },
        sexo_sig[["p.value"]] %>% { if_else(. < 0.00000001, "< 0.00000001", as.character(round(., digits = 8))) }
    ),
    grados_libertad = c( # Grados de libertad (para magnitud)
        "No Aplica",
        hijos_cor[["parameter"]],
        "No Aplica",
        pareja_sig[["parameter"]],
        sexo_sig[["parameter"]]
    ),
    método = c( # Método estadístico utilizado.
        edad_sig[["method"]] %>% { paste("Cramér's V |", .) },
        hijos_cor[["method"]] %>% { paste(., "| Student's t-test") },
        educ_sig[["method"]] %>% { paste("Cramér's V |", .) },
        pareja_sig[["method"]] %>% { paste("Cramér's V |", .) },
        sexo_sig[["method"]] %>% { paste("Cramér's V |", .) }
    )
) %>%
kbl(
    align = "c",
    col.names = c("Variable", "Correlación", "Valor P", "GL", "Método"),
    format.args = list(scientific = FALSE)
) %>%
column_spec(
    column = 3,
    extra_css = "white-space:nowrap;" # Tercera columna ocupa solo una linea.
) %>%
kable_styling(
    bootstrap_options = c("hover", "bordered")
) %>%
save_kable(file.path(salida, "Tabla de Correlación.html"))
print("Guardado en: Tabla de Correlación.html")
}