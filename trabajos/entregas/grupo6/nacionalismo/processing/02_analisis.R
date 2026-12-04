# ESTADÍSTICA CORRELACIONAL 2026 · ANÁLISIS BIVARIADO
# Completar desde la carpeta raíz del proyecto (donde está index.qmd).
# Elegir las técnicas según las hipótesis, los niveles de medición y supuestos.

# 1. Cargar la base procesada desde input/data/proc/ -----------------------
library(pacman)
pacman::p_load(
  dplyr,    
  tidyr,    
  ggplot2,  
  ggrepel,  
  sjPlot,   
  sjmisc,   
  psych,
  broom
)
 
load("input/data/proc/issp2023_proc.RData")
 
# 2. Estadísticos descriptivos ---------------------------------------------
# N, frecuencias, porcentajes, tendencia central y dispersión
 
# 2.1 Frecuencias y porcentajes de las variables categóricas / ordinales
frec_nacionalismo <- datos_proc |>
  dplyr::filter(!is.na(nacionalismo)) |>
  dplyr::count(nacionalismo) |>
  dplyr::mutate(Porcentaje = round(100 * n / sum(n), 1),
                Acumulado  = cumsum(Porcentaje))
frec_nacionalismo
 
frec_edad_cat <- datos_proc |>
  dplyr::filter(!is.na(edad_cat)) |>
  dplyr::count(edad_cat) |>
  dplyr::mutate(Porcentaje = round(100 * n / sum(n), 1),
                Acumulado  = cumsum(Porcentaje))
frec_edad_cat
 
# 2.2 Descriptivos generales (todos los países)
resumen_general <- function(df, var) {
  df |>
    # Calculamos el tamaño, la media, la mediana, la desviación estándar y el rango
    dplyr::summarise(
      Variable = var,
      N       = sum(!is.na(.data[[var]])),
      Media   = mean(.data[[var]], na.rm = TRUE),
      Mediana = median(.data[[var]], na.rm = TRUE),
      SD      = sd(.data[[var]], na.rm = TRUE),
      Min     = min(.data[[var]], na.rm = TRUE),
      Max     = max(.data[[var]], na.rm = TRUE)
    )
}
 
desc_general <- dplyr::bind_rows(
  lapply(c("nacionalismo", "orgullo", "educacion", "edad"),
         resumen_general, df = datos_proc)
) |>
  dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 2)))
desc_general


# Tabla formateada
tabla_desc_general <- desc_general |>
  dplyr::mutate(Variable = dplyr::recode(Variable,
    nacionalismo = "Nacionalismo (1-5)",
    orgullo      = "Orgullo general (1-4)",
    educacion    = "Años de educación",
    edad         = "Edad (años)"))
 
sjPlot::tab_df(
  tabla_desc_general,
  title = "Estadísticos descriptivos generales (todos los países)",
  footnote = "N: casos válidos. SD: desviación estándar. Negativos tratados como NA.",
  show.footnote = TRUE
)
# 2.3 Descriptivos por país (nacionalismo, orgullo y educación; edad solo general)
resumen_pais <- function(df, var) {
  df |>
    # Separamos los datos según país
    dplyr::group_by(pais) |>
    # Calculamos el tamaño del grupo, la media, la mediana y la desviación estándar
    dplyr::summarise(
      N       = sum(!is.na(.data[[var]])),
      Media   = mean(.data[[var]], na.rm = TRUE),
      Mediana = median(.data[[var]], na.rm = TRUE),
      SD      = sd(.data[[var]], na.rm = TRUE)
    ) |>
    dplyr::arrange(dplyr::desc(Media)) |>
    dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 2)))
}
 
vars_pais <- c("nacionalismo", "orgullo", "educacion")
desc_pais <- lapply(vars_pais, resumen_pais, df = datos_proc)
names(desc_pais) <- vars_pais
desc_pais$nacionalismo
 
# 2.4 Gráficos descriptivos: distribución general, ranking de promedios
#     por país y distribución de respuestas dentro de cada país
graficos <- function(df, var, titulo) {
 
  d <- df |> dplyr::filter(!is.na(.data[[var]]))
 
  # Orden de países según su promedio
  orden <- d |>
    dplyr::group_by(pais) |>
    dplyr::summarise(Media = mean(.data[[var]])) |>
    dplyr::arrange(Media)
 
  d <- d |> dplyr::mutate(pais = factor(pais, levels = orden$pais))
  media_global <- mean(d[[var]])
 
  list(
 
    # a) Distribución general
    general = ggplot(d, aes(x = .data[[var]])) +
      geom_histogram(fill = "steelblue", bins = 20) +
      geom_vline(xintercept = media_global, color = "firebrick",
                 linetype = "dashed", linewidth = 1) +
      labs(title = paste("Distribución general:", titulo),
           subtitle = "Línea punteada: promedio de todos los encuestados",
           x = titulo, y = "Frecuencia") +
      theme_minimal(),
 
    # b) Ranking de promedios por país
    ranking = ggplot(orden, aes(x = Media, y = factor(pais, levels = pais))) +
      geom_col(fill = "steelblue") +
      geom_text(aes(label = round(Media, 2)), hjust = -0.2, size = 3) +
      geom_vline(xintercept = media_global, color = "firebrick", linetype = "dashed") +
      scale_x_continuous(expand = expansion(mult = c(0, 0.1))) +
      labs(title = paste("Promedio por país:", titulo),
           subtitle = "Línea punteada: promedio de todos los encuestados",
           x = "Promedio", y = NULL) +
      theme_minimal(),
 
    # c) Barras apiladas por país (países ordenados por su promedio)
    apiladas = d |>
      dplyr::mutate(categoria = factor(round(.data[[var]]))) |>
      dplyr::count(pais, categoria) |>
      dplyr::group_by(pais) |>
      dplyr::mutate(prop = n / sum(n)) |>
      ggplot(aes(x = prop, y = pais, fill = categoria)) +
      geom_col() +
      scale_x_continuous(labels = scales::percent) +
      scale_fill_brewer(palette = "RdYlBu", direction = -1, name = titulo) +
      labs(title = paste("Distribución de respuestas por país:", titulo),
           subtitle = "Países ordenados por su promedio",
           x = "Porcentaje dentro del país", y = NULL) +
      theme_minimal()
  )
}
 
g_vars <- list(
  nacionalismo = graficos(datos_proc, "nacionalismo", "Nacionalismo"),
  orgullo      = graficos(datos_proc, "orgullo",      "Orgullo general"),
  educacion    = graficos(datos_proc, "educacion",    "Años de educación")
)
 
g_vars$nacionalismo$general
g_vars$nacionalismo$ranking
g_vars$nacionalismo$apiladas
 
# 3. Análisis bivariado entre variables categóricas ------------------------
# Edad categorizada (nominal/ordinal, 3 categorías) y nacionalismo (ordinal, 5 categorías)
 
# 3.1 Tabla de contingencia con frecuencias y porcentajes (fila y columna)
sjPlot::sjt.xtab(
  var.row = datos_proc$nacionalismo,
  var.col = datos_proc$edad_cat,
  show.summary = F,
  emph.total = T,
  show.row.prc = T,   # porcentaje fila
  show.col.prc = T    # porcentaje columna: distribución del nacionalismo dentro de cada grupo de edad
)
 
# 3.2 Correlación policórica
# Ambas variables son ordinales (edad_cat: 3 categorías; nacionalismo: 5 categorías),
# por lo que se usa la correlación policórica, que estima la correlación entre las
# variables continuas latentes que subyacen a las categorías ordenadas.
# Oscila entre -1 y 1; indica dirección y fuerza de la asociación.
matriz_pol <- datos_proc |>
  dplyr::select(nacionalismo, edad_cat) |>
  dplyr::mutate(dplyr::across(dplyr::everything(), as.numeric))   # creamos matriz con var de interés
 
cor_pol <- psych::polychoric(matriz_pol, na.rm = TRUE)
cor_pol
# Los valores tau son los umbrales de la normal subyacente que separan las
# categorías; NO se interpretan como asociación.
 
# 3.3 Tamaño del efecto: el propio coeficiente, según los criterios de Cohen
# 0,10 pequeño; 0,30 moderado; 0,50 grande
cohen <- function(r) {
  dplyr::case_when(
    abs(r) < 0.10 ~ "Muy pequeño / nulo",
    abs(r) < 0.30 ~ "Pequeño",
    abs(r) < 0.50 ~ "Moderado",
    TRUE          ~ "Grande"
  )
}
 
tabla_poli <- tibble::tibble(
  par      = "nacionalismo - edad_cat",
  N        = sum(stats::complete.cases(matriz_pol)),
  rho_pol  = round(cor_pol$rho[1, 2], 3),
  magnitud = cohen(cor_pol$rho[1, 2])
)
tabla_poli
sjPlot::tab_df(
  tabla_poli,
  title ="Tabla de correlación policórica entre edad y nacionalismo")
# 4. Análisis bivariado entre variable continua y categórica ---------------
# Se correlaciona nacionalismo con educación y con orgullo general.
# Nivel individual: Spearman (variables ordinales / promedio de ítems Likert).
# Nivel país: Pearson (promedios por país). Se reporta IC 95% y tamaño del efecto.
 
# 4.1 Bases de análisis
datos_cor <- datos_proc |>
  dplyr::select(pais, nacionalismo, educacion, orgullo) |>
  tidyr::drop_na()
 
datos_pais <- datos_proc |>
  dplyr::group_by(pais) |>
  dplyr::summarise(
    nacionalismo = mean(nacionalismo, na.rm = TRUE),
    educacion    = mean(educacion, na.rm = TRUE),
    orgullo      = mean(orgullo, na.rm = TRUE),
    n            = dplyr::n(),
    .groups = "drop"
  )
 
# Criterio de Cohen para interpretar el tamaño del efecto
cohen <- function(r) {
  dplyr::case_when(
    abs(r) < 0.10 ~ "Muy pequeño / nulo",
    abs(r) < 0.30 ~ "Pequeño",
    abs(r) < 0.50 ~ "Moderado",
    TRUE          ~ "Grande"
  )
}
 
# 4.2 Gráficos de dispersión individuales
disp_edu <- ggplot(datos_cor, aes(x = educacion, y = nacionalismo)) +
  geom_jitter(width = 0.4, height = 0.4, alpha = 0.3, color = "steelblue") +
  geom_smooth(method = "lm", color = "firebrick") +
  labs(title = "Nacionalismo y años de educación",
       subtitle = "Cada punto es un encuestado (con jitter)",
       x = "Años de educación", y = "Nacionalismo")+
  theme_minimal()
 
disp_org <- ggplot(datos_cor, aes(x = orgullo, y = nacionalismo)) +
  geom_jitter(width = 0.1, height = 0.4, alpha = 0.3, color = "steelblue") +
  geom_smooth(method = "lm", color = "firebrick") +
  labs(title = "Nacionalismo y orgullo general",
       subtitle = "Cada punto es un encuestado (con jitter)",
       x = "Orgullo general", y = "Nacionalismo") +
  theme_minimal()
 
disp_edu
disp_org
 
# 4.3 Correlaciones individuales (Spearman) con IC 95% y magnitud
spearman_ic <- function(df, x, y) {
  res <- psych::corr.test(df[, c(x, y)], method = "spearman")
  tibble::tibble(
    par      = paste(x, "-", y),
    N        = nrow(df),
    rho      = res$r[1, 2],
    IC_inf   = res$ci$lower,
    IC_sup   = res$ci$upper,
    p        = res$p[1, 2],
    magnitud = cohen(res$r[1, 2])
  )
}
 
tabla_individual <- dplyr::bind_rows(
  spearman_ic(datos_cor, "nacionalismo", "educacion"),
  spearman_ic(datos_cor, "nacionalismo", "orgullo")
) |>
  dplyr::mutate(dplyr::across(c(rho, IC_inf, IC_sup), ~ round(.x, 3)),
                p = format.pval(p, digits = 3, eps = 0.001))
tabla_individual
 
# Matriz de correlaciones
sjPlot::tab_corr(
  datos_cor |> dplyr::select(nacionalismo, educacion, orgullo),
  corr.method = "spearman",
  na.deletion = "listwise",
  triangle = "lower",
  title = "Matriz de correlaciones (Spearman)"
)
 
# 4.4 Correlaciones a nivel país (Pearson sobre promedios)
grafico_pais <- function(df, x, y, xlab, ylab) {
  ggplot(df, aes(x = .data[[x]], y = .data[[y]])) +
    geom_point(aes(size = n), alpha = 0.7, color = "steelblue") +
    geom_smooth(method = "lm", se = TRUE, color = "firebrick") +
    ggrepel::geom_text_repel(aes(label = pais), size = 3) +
    labs(title = paste(ylab, "y", tolower(xlab), "(promedios por país)"),
         x = xlab, y = ylab, size = "N muestral") +
    theme_minimal()
}
 
pais_edu <- grafico_pais(datos_pais, "educacion", "nacionalismo",
                         "Años de educación promedio", "Nacionalismo promedio")
pais_org <- grafico_pais(datos_pais, "orgullo", "nacionalismo",
                         "Orgullo general promedio", "Nacionalismo promedio")
pais_edu
pais_org
 
pearson_ic <- function(df, x, y) {
  res <- cor.test(df[[x]], df[[y]], method = "pearson")
  tibble::tibble(
    par      = paste(x, "-", y),
    N_paises = nrow(df),
    r        = unname(res$estimate),
    IC_inf   = res$conf.int[1],
    IC_sup   = res$conf.int[2],
    p        = res$p.value,
    magnitud = cohen(res$estimate)
  )
}
 
tabla_pais <- dplyr::bind_rows(
  pearson_ic(datos_pais, "nacionalismo", "educacion"),
  pearson_ic(datos_pais, "nacionalismo", "orgullo")
) |>
  dplyr::mutate(dplyr::across(c(r, IC_inf, IC_sup), ~ round(.x, 3)),
                p = format.pval(p, digits = 3, eps = 0.001))
tabla_pais
 
# 5. Exportar tablas a output/tables/ y gráficos a output/graphs/ ----------
# Utilizar títulos, etiquetas y denominadores claros.
 
dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)
dir.create("output/graphs", recursive = TRUE, showWarnings = FALSE)
 
# 5.1 Tablas
write.csv(desc_general,      "output/tables/desc_general.csv",      row.names = FALSE)
write.csv(frec_nacionalismo, "output/tables/frec_nacionalismo.csv", row.names = FALSE)
write.csv(frec_edad_cat,     "output/tables/frec_edad_cat.csv",     row.names = FALSE)
write.csv(tabla_individual,  "output/tables/correlaciones_individuales.csv", row.names = FALSE)
write.csv(tabla_pais,        "output/tables/correlaciones_pais.csv", row.names = FALSE)
 
for (v in vars_pais) {
  write.csv(desc_pais[[v]], paste0("output/tables/desc_pais_", v, ".csv"), row.names = FALSE)
}
 
# Tabla de contingencia (HTML)
sjPlot::sjt.xtab(
  var.row = datos_proc$nacionalismo,
  var.col = datos_proc$edad_cat,
  show.summary = F, emph.total = T, show.row.prc = T, show.col.prc = T,
  file = "output/tables/tabla_edad_nacionalismo.html"
)
 
# Matriz de correlaciones (HTML)
sjPlot::tab_corr(
  datos_cor |> dplyr::select(nacionalismo, educacion, orgullo),
  corr.method = "spearman", na.deletion = "listwise", triangle = "lower",
  title = "Matriz de correlaciones (Spearman)",
  file = "output/tables/matriz_correlaciones.html"
)
 
# 5.2 Gráficos descriptivos (general, ranking y apiladas por variable)
for (v in names(g_vars)) {
  for (g in names(g_vars[[v]])) {
    ggsave(
      filename = paste0("output/graphs/", v, "_", g, ".png"),
      plot     = g_vars[[v]][[g]],
      width    = 8,
      height   = if (g == "general") 5 else 10,   # más alto para ~30 países
      dpi      = 300
    )
  }
}
 
# 5.3 Gráficos de dispersión
ggsave("output/graphs/dispersion_nac_educacion.png",      disp_edu, width = 8, height = 6, dpi = 300)
ggsave("output/graphs/dispersion_nac_orgullo.png",        disp_org, width = 8, height = 6, dpi = 300)
ggsave("output/graphs/dispersion_pais_nac_educacion.png", pais_edu, width = 9, height = 7, dpi = 300)
ggsave("output/graphs/dispersion_pais_nac_orgullo.png",   pais_org, width = 9, height = 7, dpi = 300)
 
# Estos cálculos NO usan ponderadores