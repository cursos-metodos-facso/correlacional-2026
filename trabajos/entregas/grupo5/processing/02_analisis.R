# ESTADÍSTICA CORRELACIONAL 2026 · ANÁLISIS BIVARIADO
# Completar desde la carpeta raíz del proyecto (donde está index.qmd).
# Elegir las técnicas según las hipótesis, los niveles de medición y supuestos.
library(dplyr)
library(survey)
library(ggplot2)


# 1. Cargar la base procesada desde input/data/proc/
datos <- readRDS("input/data/proc/cep96_proc.rds")
datos_validos <- readRDS("input/data/proc/cep96_casos_completos.rds")
n_total <- nrow(datos)
n_validos <- nrow(datos_validos)
faltantes <- colSums(is.na(datos[c("confianza", "eval_democracia", "ingresos")]))

# Diseño de la encuesta CEP: ponderador, estratos y conglomerados.
diseno_total <- svydesign(ids = ~secu, strata = ~estrato,
                          weights = ~pond, data = datos, nest = TRUE)
diseno <- subset(diseno_total, caso_valido)
gl_diseno <- degf(diseno)

# Resultados con coma decimal en el informe.
formato <- function(x, decimales = 2) {
  formatC(x, digits = decimales, format = "f", decimal.mark = ",")
}


# 2. Estadísticos descriptivos: N, frecuencias, porcentajes,
#    medidas de tendencia central y dispersión según corresponda
media_conf <- svymean(~confianza, diseno)
de_conf <- sqrt(as.numeric(svyvar(~confianza, diseno)))
mediana_conf <- median(datos_validos$confianza) 

# Consistencia interna de los cinco ítems de confianza (alfa sin ponderar).
items_confianza <- c("conf_partidos", "conf_congreso", "conf_gobierno",
                     "conf_tribunales", "conf_minpublico")
alfa <- psych::alpha(datos_validos[, items_confianza],
                     check.keys = FALSE)$total$raw_alpha

# Distribuciones de las variables ordinales.
cuenta_dem <- table(datos_validos$eval_dem_lab)
cuenta_ing <- table(datos_validos$ingresos_cat)
porc_dem <- 100 * prop.table(svytable(~eval_dem_lab, diseno))
porc_ing <- 100 * prop.table(svytable(~ingresos_cat, diseno))

frec_dem <- data.frame(Categoria = names(cuenta_dem), N = as.integer(cuenta_dem),
                       Porcentaje_ponderado = as.numeric(porc_dem))
frec_ing <- data.frame(Categoria = names(cuenta_ing), N = as.integer(cuenta_ing),
                       Porcentaje_ponderado = as.numeric(porc_ing))

distribucion_conf <- 100 * prop.table(svytable(~confianza, diseno))

descriptivos_basicos <- data.frame(
  Variable = c("Confianza institucional", "Evaluación de la democracia",
               "Suficiencia de ingresos"),
  N = rep(n_validos, 3),
  Escala = c("1 a 4 (índice)", "1 a 5 (ordinal)", "1 a 4 (ordinal)"),
  Resumen = c(
    paste0("Media = ", formato(coef(media_conf)),
           "; DE = ", formato(de_conf),
           "; mediana sin ponderar = ", formato(mediana_conf)),
    paste0("Categoría más frecuente: ",
           frec_dem$Categoria[which.max(frec_dem$Porcentaje_ponderado)]),
    paste0("Categoría más frecuente: ",
           frec_ing$Categoria[which.max(frec_ing$Porcentaje_ponderado)])
  )
)


# 3. Análisis bivariado entre variables categóricas
#    Tablas de contingencia, prueba de hipótesis y tamaño del efecto pertinente
# H3: cruce de dos variables categóricas
# Ingresos: 4 categorías. Evaluación democrática: 3 categorías.
tabla_n <- table(datos_validos$ingresos_cat, datos_validos$eval_dem_cat)
tabla_pond <- svytable(~ingresos_cat + eval_dem_cat, diseno)
tabla_pct <- 100 * prop.table(tabla_pond, margin = 1)
# Prueba chi-cuadrado ajustada al diseño de la encuesta (Rao-Scott).
prueba_h3 <- svychisq(~ingresos_cat + eval_dem_cat, diseno,
                      statistic = "F")

# V de Cramér descriptiva sobre proporciones ponderadas (0 a 1).

proporciones <- prop.table(tabla_pond)
esperadas <- outer(rowSums(proporciones), colSums(proporciones))
V_cramer <- sqrt(sum((proporciones - esperadas)^2 / esperadas) /
                 (min(dim(proporciones)) - 1))
# 4. Análisis bivariado entre variable continua y categórica
#    Elegir la técnica adecuada y reportar incertidumbre y tamaño del efecto
# H2: variable continua e ingresos en dos grupos
# Confianza institucional (índice 1 a 4) según si los ingresos alcanzan.
prueba_h2 <- svyttest(confianza ~ alcanza, design = diseno)
medias_h2 <- svyby(~confianza, ~alcanza, diseno, svymean)
ic_h2 <- confint(medias_h2, df = gl_diseno)
tabla_h2 <- data.frame(
  Categoria = as.character(medias_h2$alcanza),
  N = as.integer(table(datos_validos$alcanza)),
  Media = as.numeric(coef(medias_h2)),
  IC_95_inferior = ic_h2[, 1],
  IC_95_superior = ic_h2[, 2]
)
# Tamaño de efecto: diferencia de medias entre los dos grupos.
diferencia <- tabla_h2$Media[2] - tabla_h2$Media[1]
# Diferencia estandarizada descriptiva, dividida por la DE ponderada total.
d_estandarizado <- diferencia / de_conf
# H2 es direccional: se espera mayor media en el grupo "Les alcanza".
# Se obtiene el valor p de una cola a partir de la prueba bilateral.
p_h2 <- if (diferencia > 0) prueba_h2$p.value / 2 else 1 - prueba_h2$p.value / 2

# H1: relación entre evaluación democrática y confianza institucional
# Spearman se calcula sin ponderar, como en los prácticos del curso.
prueba_h1 <- cor.test(datos_validos$eval_democracia,
                      datos_validos$confianza,
                      method = "spearman", exact = FALSE,
                      alternative = "greater")
rho <- as.numeric(prueba_h1$estimate)
p_h1 <- prueba_h1$p.value

# Comprobación con diseño complejo: tendencia mediante regresión lineal.
# Su pendiente no debe interpretarse como si fuera el rho de Spearman.
modelo_h1 <- svyglm(confianza ~ eval_democracia, design = diseno)
pendiente_h1 <- as.numeric(coef(modelo_h1)["eval_democracia"])
p_bilateral_h1 <- summary(modelo_h1)$coefficients[
  "eval_democracia", "Pr(>|t|)"]
p_tendencia_h1 <- if (pendiente_h1 > 0) p_bilateral_h1 / 2 else 1 - p_bilateral_h1 / 2

medias_h1 <- svyby(~confianza, ~eval_dem_lab, diseno, svymean)
ic_h1 <- confint(medias_h1, df = gl_diseno)
tabla_h1 <- data.frame(
  Categoria = as.character(medias_h1$eval_dem_lab),
  N = as.integer(table(datos_validos$eval_dem_lab)),
  Media = as.numeric(coef(medias_h1)),
  IC_95_inferior = ic_h1[, 1],
  IC_95_superior = ic_h1[, 2]
)


# 5. Exportar tablas a output/tables/ y gráficos a output/graphs/
#    Utilizar títulos, etiquetas y denominadores claros.
dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)
dir.create("output/graphs", recursive = TRUE, showWarnings = FALSE)
flujo_muestra <- data.frame(
  Etapa = c("Casos originales", "Casos con algún dato faltante",
            "Casos completos"),
  N = c(n_total, n_total - n_validos, n_validos)
)

resultados_hipotesis <- data.frame(
  Hipotesis = c("H1", "H1 (ajustada)", "H2", "H3"),
  Prueba = c("Spearman (una cola)", "Tendencia lineal CEP (una cola)",
             "Prueba t CEP (una cola)", "Chi-cuadrado de Rao-Scott"),
  Ajuste = c("Sin ponderar", "Con diseño", "Con diseño", "Con diseño"),
  N = rep(n_validos, 4),
  Medida = c("Rho", "Pendiente", "Diferencia de medias", "V de Cramér descriptiva"),
  Valor = c(rho, pendiente_h1, diferencia, V_cramer),
  Valor_p = c(p_h1, p_tendencia_h1, p_h2, prueba_h3$p.value)
)

write.csv2(flujo_muestra, "output/tables/flujo_muestra.csv", row.names = FALSE)
write.csv2(descriptivos_basicos, "output/tables/descriptivos_basicos.csv", row.names = FALSE)
write.csv2(data.frame(N = n_validos, Alfa_Cronbach = alfa),
           "output/tables/consistencia_escala.csv", row.names = FALSE)
write.csv2(frec_dem, "output/tables/frec_evaluacion_democracia.csv", row.names = FALSE)
write.csv2(frec_ing, "output/tables/frec_suficiencia_ingresos.csv", row.names = FALSE)
write.csv2(tabla_h1, "output/tables/h1_confianza_segun_democracia.csv", row.names = FALSE)
write.csv2(tabla_h2, "output/tables/h2_confianza_segun_ingresos.csv", row.names = FALSE)
write.csv2(data.frame(Ingresos = rownames(tabla_n),
                      as.data.frame.matrix(tabla_n), check.names = FALSE),
           "output/tables/h3_frecuencias.csv", row.names = FALSE)
write.csv2(data.frame(Ingresos = rownames(tabla_pct),
                      as.data.frame.matrix(round(tabla_pct, 2)), check.names = FALSE),
           "output/tables/h3_porcentajes_por_fila.csv", row.names = FALSE)
write.csv2(resultados_hipotesis, "output/tables/resultados_hipotesis.csv",
           row.names = FALSE)




# 5. Crear y guardar los gráficos

library(ggplot2)

# Gráfico 1: confianza institucional

graf_conf <- data.frame(
  Puntaje = as.numeric(names(distribucion_conf)),
  Porcentaje = as.numeric(distribucion_conf)
)

ggplot(graf_conf, aes(x = Puntaje, y = Porcentaje)) +
  geom_col(fill = "plum") +
  labs(x = "Confianza institucional",
       y = "Porcentaje ponderado") +
  theme_minimal()

ggsave("output/graphs/fig_confianza.png")

# Gráfico 2: variables explicativas

graf_variables <- rbind(
  data.frame(Variable = "Evaluación de la democracia",
             Categoria = frec_dem$Categoria,
             Porcentaje = frec_dem$Porcentaje_ponderado),
  data.frame(Variable = "Suficiencia de ingresos",
             Categoria = frec_ing$Categoria,
             Porcentaje = frec_ing$Porcentaje_ponderado)
)

ggplot(graf_variables, aes(x = Categoria, y = Porcentaje)) +
  geom_col(fill = "plum") +
  facet_wrap(~Variable, scales = "free_x") +
  labs(x = "Categoría", y = "Porcentaje ponderado (%)") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 25, hjust = 1))

ggsave("output/graphs/fig_variables_explicativas.png",
       width = 11, height = 5)


# Gráfico 3: confianza según evaluación democrática
ggplot(tabla_h1, aes(x = Categoria, y = Media)) +
  geom_point() +
  geom_errorbar(aes(ymin = IC_95_inferior,
                    ymax = IC_95_superior)) +
  labs(x = "Evaluación democrática",
       y = "Confianza media")

ggsave("output/graphs/fig_h1.png")


# Gráfico 4: confianza según ingresos
ggplot(tabla_h2, aes(x = Categoria, y = Media)) +
  geom_point() +
  geom_errorbar(aes(ymin = IC_95_inferior,
                    ymax = IC_95_superior)) +
  labs(x = "Suficiencia de ingresos",
       y = "Confianza media")

ggsave("output/graphs/fig_h2.png")


# Gráfico 5: ingresos y evaluación democrática
graf_h3 <- as.data.frame(tabla_pct)
names(graf_h3) <- c("Ingresos", "Evaluacion", "Porcentaje")

ggplot(graf_h3, aes(x = Ingresos, y = Porcentaje,
                    fill = Evaluacion)) +
  geom_col() +
  labs(x = "Suficiencia de ingresos",
       y = "Porcentaje",
       fill = "Evaluación democrática")

ggsave("output/graphs/fig_h3.png")


cat("Análisis terminado. N =", n_validos,
    "| H1 rho =", round(rho, 3),
    "| H2 diferencia =", round(diferencia, 3),
    "| H3 V =", round(V_cramer, 3), "\n")
