# ESTADÍSTICA CORRELACIONAL 2026 · ANÁLISIS BIVARIADO
# Completar desde la carpeta raíz del proyecto (donde está index.qmd).
# Elegir las técnicas según las hipótesis, los niveles de medición y supuestos.

# 1. Cargar la base procesada desde input/data/proc/
if (!require("pacman")) install.packages("pacman")
pacman::p_load(
  tidyverse,   # Manipulación y visualización
  kableExtra,  # Tablas formateadas
  scales,      # Escalas numéricas y moneda
  effectsize   # Tamaños del efecto (V de Cramer y d de Cohen)
)

load("input/data/proc/casen2024_subset.Rdata")

# Funciones auxiliares de formato y tema gráfico uniforme
fmt_num <- function(x, dec = 1) {
  format(round(x, dec), big.mark = ".", decimal.mark = ",", scientific = FALSE)
}

tema_facso <- theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(color = "gray35", size = 10),
    panel.grid.minor = element_blank(),
    legend.position = "none"
  )

# 2. Estadísticos descriptivos: N, frecuencias, porcentajes,
#    medidas de tendencia central y dispersión según corresponda

# 2.1 Tabla 1 (Sección 2.2): Descriptivos básicos
n_total <- nrow(casen2024_subset)

desc_cat <- bind_rows(
  casen2024_subset %>%
    count(categoria = as.character(sala_cuna_fac)) %>%
    mutate(
      variable = "Beneficio sala cuna (y5i_preg, VD)",
      nivel = "Nominal dicotómica",
      estadistico = paste0(fmt_num(n, 0), " (", fmt_num(n / sum(n) * 100, 2), "%)")
    ),
  casen2024_subset %>%
    count(categoria = as.character(sexo_fac)) %>%
    mutate(
      variable = "Sexo (VI 2)",
      nivel = "Nominal dicotómica",
      estadistico = paste0(fmt_num(n, 0), " (", fmt_num(n / sum(n) * 100, 2), "%)")
    )
) %>%
  select(
    Variable = variable,
    `Nivel de medición` = nivel,
    Categoría = categoria,
    `Estadístico (n / % o Media / DE)` = estadistico
  )

desc_ing <- casen2024_subset %>%
  summarise(
    Variable = "Ingreso individual total (ytotcor, VI 1)",
    `Nivel de medición` = "Continua (razón, CLP)",
    Categoría = "Mensual individual",
    `Estadístico (n / % o Media / DE)` = paste0(
      "Media = $", fmt_num(mean(ingreso_ind), 0),
      " (DE = $", fmt_num(sd(ingreso_ind), 0), ") | ",
      "Mediana = $", fmt_num(median(ingreso_ind), 0),
      " (RIQ = $", fmt_num(IQR(ingreso_ind), 0), ")"
    )
  )

tabla_1 <- bind_rows(desc_cat, desc_ing)

# 2.2 Tabla 2 (Sección 3.1): Categóricas con IC al 95%
ic_proporcion <- function(data, var_grupo, nombre_var) {
  data %>%
    count(categoria = {{ var_grupo }}) %>%
    mutate(
      n_tot = sum(n),
      pct = (n / n_tot) * 100,
      ic_inf = map2_dbl(n, n_tot, ~ prop.test(.x, .y)$conf.int[1] * 100),
      ic_sup = map2_dbl(n, n_tot, ~ prop.test(.x, .y)$conf.int[2] * 100),
      Variable = nombre_var
    ) %>%
    select(
      Variable,
      Categoría = categoria,
      `Frecuencia (n)` = n,
      `Porcentaje (%)` = pct,
      `IC 95% Inferior (%)` = ic_inf,
      `IC 95% Superior (%)` = ic_sup
    )
}

tabla_2 <- bind_rows(
  ic_proporcion(casen2024_subset, sala_cuna_fac, "Beneficio de sala cuna"),
  ic_proporcion(casen2024_subset, sexo_fac, "Sexo")
)

# 2.3 Tabla 3 (Sección 3.1): Ingreso individual continuo con IC al 95%
t_ing <- t.test(casen2024_subset$ingreso_ind, conf.level = 0.95)

tabla_3 <- casen2024_subset %>%
  summarise(
    N = n(),
    Media = mean(ingreso_ind),
    `DE (Desv. Est.)` = sd(ingreso_ind),
    `IC 95% Inf. (Media)` = t_ing$conf.int[1],
    `IC 95% Sup. (Media)` = t_ing$conf.int[2],
    Mediana = median(ingreso_ind),
    `RIQ (Rango intercuartil)` = IQR(ingreso_ind),
    Mínimo = min(ingreso_ind),
    Máximo = max(ingreso_ind)
  ) %>%
  mutate(across(-N, ~ paste0("$", fmt_num(.x, 0))))

# 2.4 Tablas descriptivas bivariadas (Sección 3.1)
tabla_4 <- casen2024_subset %>%
  group_by(`Beneficio sala cuna` = sala_cuna_fac) %>%
  summarise(
    n = n(),
    `Porcentaje (%)` = round(n() / nrow(casen2024_subset) * 100, 2),
    Media = mean(ingreso_ind),
    DE = sd(ingreso_ind),
    `IC 95% Inf.` = t.test(ingreso_ind)$conf.int[1],
    `IC 95% Sup.` = t.test(ingreso_ind)$conf.int[2],
    Mediana = median(ingreso_ind),
    RIQ = IQR(ingreso_ind),
    .groups = "drop"
  ) %>%
  mutate(across(c(Media, DE, `IC 95% Inf.`, `IC 95% Sup.`, Mediana, RIQ), ~ paste0("$", fmt_num(.x, 0))))

tabla_5 <- casen2024_subset %>%
  group_by(Sexo = sexo_fac) %>%
  summarise(
    `Total n` = n(),
    `Sí recibe (n)` = sum(sala_cuna == 1),
    `No recibe (n)` = sum(sala_cuna == 0),
    `% Sí recibe` = mean(sala_cuna == 1) * 100,
    `IC 95% Inf. (%)` = prop.test(sum(sala_cuna == 1), n())$conf.int[1] * 100,
    `IC 95% Sup. (%)` = prop.test(sum(sala_cuna == 1), n())$conf.int[2] * 100,
    .groups = "drop"
  )

# 2.5 Gráficos descriptivos (Sección 3.1)
grafico_1 <- tabla_2 %>%
  filter(Variable == "Beneficio de sala cuna") %>%
  ggplot(aes(x = Categoría, y = `Porcentaje (%)`, fill = Categoría)) +
  geom_col(width = 0.5, alpha = 0.9) +
  geom_errorbar(
    aes(ymin = `IC 95% Inferior (%)`, ymax = `IC 95% Superior (%)`),
    width = 0.15, linewidth = 0.7
  ) +
  geom_text(
    aes(y = `IC 95% Superior (%)`, label = paste0(fmt_num(`Porcentaje (%)`, 2), "%")),
    vjust = -0.9, fontface = "bold", size = 4
  ) +
  scale_fill_manual(values = c("No recibe" = "#7f8c8d", "Sí recibe" = "#1f618d")) +
  scale_y_continuous(limits = c(0, 112), labels = function(x) paste0(x, "%")) +
  labs(
    title = "Gráfico 1. Recepción del beneficio laboral de sala cuna (y5i_preg)",
    subtitle = "Porcentaje muestral e IC al 95% en población asalariada (CASEN, 2024)",
    x = "Recepción de beneficio de guardería o sala cuna",
    y = "Porcentaje (%)",
    caption = "Fuente: Elaboración propia en base a Encuesta CASEN 2024."
  ) +
  tema_facso

grafico_2 <- casen2024_subset %>%
  ggplot(aes(x = sala_cuna_fac, y = ingreso_ind_miles, fill = sala_cuna_fac)) +
  geom_boxplot(alpha = 0.75, outlier.alpha = 0.2, width = 0.45) +
  stat_summary(fun = mean, geom = "point", shape = 18, size = 3.5, color = "#c0392b") +
  scale_fill_manual(values = c("No recibe" = "#95a5a6", "Sí recibe" = "#2980b9")) +
  scale_y_continuous(
    labels = label_dollar(prefix = "$", big.mark = ".", decimal.mark = ","),
    limits = c(0, quantile(casen2024_subset$ingreso_ind_miles, 0.98, na.rm = TRUE))
  ) +
  labs(
    title = "Gráfico 2. Ingreso individual total según beneficio de sala cuna",
    subtitle = "En miles de CLP mensuales (rombo rojo = media; línea = mediana)",
    x = "Recepción de beneficio de sala cuna",
    y = "Ingreso individual total (miles de CLP)",
    caption = "Fuente: Elaboración propia en base a CASEN 2024 (eje Y acotado al percentil 98)."
  ) +
  tema_facso

grafico_3 <- tabla_5 %>%
  ggplot(aes(x = Sexo, y = `% Sí recibe`, fill = Sexo)) +
  geom_col(width = 0.5, alpha = 0.9) +
  geom_errorbar(
    aes(ymin = `IC 95% Inf. (%)`, ymax = `IC 95% Sup. (%)`),
    width = 0.15, linewidth = 0.7
  ) +
  geom_text(
    aes(y = `IC 95% Sup. (%)`, label = paste0(fmt_num(`% Sí recibe`, 2), "%")),
    vjust = -0.9, fontface = "bold", size = 4
  ) +
  scale_fill_manual(values = c("Hombre" = "#5d6d7e", "Mujer" = "#2874a6")) +
  scale_y_continuous(
    limits = c(0, max(tabla_5$`IC 95% Sup. (%)`) * 1.45),
    labels = function(x) paste0(fmt_num(x, 2), "%")
  ) +
  labs(
    title = "Gráfico 3. Recepción de beneficio de sala cuna según sexo",
    subtitle = "Porcentaje por fila e intervalos de confianza al 95% (CASEN, 2024)",
    x = "Sexo de la persona asalariada",
    y = "Porcentaje que recibe beneficio (%)",
    caption = "Fuente: Elaboración propia en base a CASEN 2024."
  ) +
  tema_facso

# 3. Análisis bivariado entre variables categóricas
#    Tablas de contingencia, prueba de hipótesis y tamaño del efecto pertinente
tab_contingencia <- table(casen2024_subset$sexo_fac, casen2024_subset$sala_cuna_fac)
prueba_chi2 <- chisq.test(tab_contingencia)
efecto_cramer <- cramers_v(tab_contingencia)

tabla_6_chi2 <- tibble(
  Cruce = "Sexo × Beneficio de sala cuna",
  `Chi-cuadrado (χ²)` = round(prueba_chi2$statistic, 2),
  `gl` = prueba_chi2$parameter,
  `Valor p` = ifelse(prueba_chi2$p.value < 0.001, "< 0,001", round(prueba_chi2$p.value, 4)),
  `V de Cramér` = round(efecto_cramer$Cramers_v_adjusted, 3),
  `IC 95% V de Cramér` = paste0(
    "[", round(efecto_cramer$CI_low, 3), " ; ", round(efecto_cramer$CI_high, 3), "]"
  )
)

# 4. Análisis bivariado entre variable continua y categórica
#    Elegir la técnica adecuada y reportar incertidumbre y tamaño del efecto
prueba_t <- t.test(ingreso_ind ~ sala_cuna_fac, data = casen2024_subset, var.equal = FALSE)
efecto_cohen <- cohens_d(ingreso_ind ~ sala_cuna_fac, data = casen2024_subset, pooled_sd = FALSE)

tabla_7_ttest <- tibble(
  Cruce = "Ingreso individual × Beneficio de sala cuna",
  `Media No recibe` = paste0("$", fmt_num(prueba_t$estimate[1], 0)),
  `Media Sí recibe` = paste0("$", fmt_num(prueba_t$estimate[2], 0)),
  `Estadístico t (Welch)` = round(prueba_t$statistic, 2),
  `gl` = round(prueba_t$parameter, 1),
  `Valor p` = ifelse(prueba_t$p.value < 0.001, "< 0,001", round(prueba_t$p.value, 4)),
  `d de Cohen` = round(efecto_cohen$Cohens_d, 3),
  `IC 95% d de Cohen` = paste0(
    "[", round(efecto_cohen$CI_low, 3), " ; ", round(efecto_cohen$CI_high, 3), "]"
  )
)

# 5. Exportar tablas a output/tables/ y gráficos a output/graphs/
#    Utilizar títulos, etiquetas y denominadores claros.
if (!dir.exists("output/tables")) dir.create("output/tables", recursive = TRUE)
if (!dir.exists("output/graphs")) dir.create("output/graphs", recursive = TRUE)

save(
  tabla_1, tabla_2, tabla_3, tabla_4, tabla_5, tabla_6_chi2, tabla_7_ttest,
  file = "output/tables/tablas_reporte.Rdata"
)

ggsave("output/graphs/grafico_1_sala_cuna.png", plot = grafico_1, width = 7, height = 4.2, dpi = 300)
ggsave("output/graphs/grafico_2_ingreso_sala_cuna.png", plot = grafico_2, width = 7, height = 4.5, dpi = 300)
ggsave("output/graphs/grafico_3_sexo_sala_cuna.png", plot = grafico_3, width = 7, height = 4.2, dpi = 300)