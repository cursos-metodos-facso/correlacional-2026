# ESTADÍSTICA CORRELACIONAL 2026 · ANÁLISIS BIVARIADO
# Completar desde la carpeta raíz del proyecto (donde está index.qmd).
# Elegir las técnicas según las hipótesis, los niveles de medición y supuestos.

# 1. Cargar la base procesada desde input/data/proc/

# CARGAR LIBRERÍAS
pacman::p_load(tidyverse,
               sjmisc,
               knitr,
               kableExtra,
               sjPlot,
               stargazer,
               janitor,
               crosstable,
               table1,
               haven,
               car,
               psych,
               summarytools,
               ggplot2,
               dplyr,
               broom
) 

# 2. Estadísticos descriptivos: N, frecuencias, porcentajes,
#    medidas de tendencia central y dispersión según corresponda
descriptivos <- datos |>
  dplyr::select(tcuidados, veces_deporte, satif_vida, ev_medioambiente)
tab_descriptivos <- psych::describe(descriptivos) |>
  kable() |>
  kable_styling(full_width = TRUE)
tab_descriptivos

# 3. Análisis bivariado entre variables categóricas
#    Tablas de contingencia, prueba de hipótesis y tamaño del efecto pertinente
# Correlacion Spearman entre variable ev_medioambiente y satis_vida
y <- datos$satif_vida 
x <- datos$ev_medioambiente
spearman <- cor.test(x, y, method = "spearman", exact = FALSE)
spearman
  # Organizamos los resultados en una tabla
resultados <- data.frame(
  Coeficiente = c("Spearman"),
  Resultado = round(c(spearman$estimate), 3),
  p = format.pval(c(spearman$p.value),
                  digits = 3, eps = 0.001
  ),
  N = nrow(datos)
)

knitr::kable(resultados, row.names = FALSE)



# 4. Análisis bivariado entre variable continua y categórica
#    Elegir la técnica adecuada y reportar incertidumbre y tamaño del efecto

# 5. Exportar tablas a output/tables/ y gráficos a output/graphs/
#    Utilizar títulos, etiquetas y denominadores claros.
library(kableExtra)

save_kable(tab1, file = "output/tablas/tab1.html")
save_kable(tab2, file = "output/tablas/tab2.html")
save_kable(tab3, file = "output/tablas/tab3.html")
save_kable(tab4, file = "output/tablas/tab4.html")

# Nota: si la encuesta tiene diseño complejo o requiere ponderaciones,
# adaptar los procedimientos antes de interpretar estimaciones poblacionales.
