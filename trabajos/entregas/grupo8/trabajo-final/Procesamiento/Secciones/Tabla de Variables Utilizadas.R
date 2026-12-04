#' Tabla de Variables Utilizadas.
#'
#' Genera una tabla que contiene las variables utilizadas, su codificación y una pequeña descripción.
#'
#' @param salida Directorio de salida.
#'
#' @export
tabla_variables_utilizadas <- function(salida) {
# Variables Utilizadas.
# ---------------------
data.frame(
    variable = c("Sexo", "Edad", "Nivel educacional", "Hijos", "Pareja"),
    código = c("sexo", "edad", "e6a", "s5", "pareja"),
    nivel_medición = c("Razón", "Razón", "Ordinal", "Razón", "Nominal"),
    categoría_rango = c(
        "1 = Hombres; 2 = Mujer.",
        "0 a 107 años.",
        "Códigos de 1 a 15: desde nunca asistió hasta doctorado, incluyendo educación básica, media, técnico-profesional y superior.",
        "0 a 23 hijos nacidos vivos.",
        "1 = con pareja (ecivil 1, 2 y 3); 0 = Sin pareja (ecivil 4, 5, 6, 7 y 8)."
    ),
    operacionalización = c(
        "Sexo registrado en CASEN.",
        "Edad de la persona, medida en años.",
        "Nivel al que asiste o nivel más alto al que asistió.",
        "Número de hijos o hijas nacidos vivos.",
        "Variable dicotómica derivada de ecivil: 1 para casado(a), conviviente o conviviente civil (códigos 1, 2 y 3); 0 para las demás categorías."
    )
) %>%
kbl(
    align = c("c", "c", "c", "l", "l"),
    col.names = c("Variable", "Código", "Nivel de Medición", "Categoría/Rango", "Operacionalización")
) %>%
kable_styling(
    bootstrap_options = c("hover", "bordered")
) %>%
save_kable(file.path(salida, "Tabla de Variables Utilizadas.html"))
print("Guardado en: Tabla de Variables Utilizadas.html")
}



