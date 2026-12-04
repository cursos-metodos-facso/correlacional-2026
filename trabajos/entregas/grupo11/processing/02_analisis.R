# ESTADÍSTICA CORRELACIONAL 2026 · ANÁLISIS BIVARIADO

# 1. Cargar la base procesada desde input/data/proc/
load("~/Escritorio/Grupo_12_Trabajo_Final/input/data/proc/Datos_EBS_2023.RData")

# 2. Estadísticos descriptivos: N, frecuencias, porcentajes,

p_Dat <- print(Datos_EBS_2023)
n_Dat <- sum(complete.cases(Datos_EBS_2023))
                   
n_st <- sum(complete.cases(Datos_EBS_2023$satisfaccion_trabajo))
frq_st <- sjmisc::frq(Datos_EBS_2023$satisfaccion_trabajo)

n_sm <- sum(complete.cases(Datos_EBS_2023$salud_mental))
frq_sm <- sjmisc::frq(Datos_EBS_2023$salud_mental)

n_tt <- sum(complete.cases(Datos_EBS_2023$tiempo_trabajo))
suma_tt <- summary(Datos_EBS_2023$tiempo_trabajo)


# 3. Análisis bivariado entre variables categóricas

ct_st_sm <- cor.test(Datos_EBS_2023$satisfaccion_trabajo, Datos_EBS_2023$salud_mental, use = "pairwise.complete.obs")

tabc_st_sm <- sjPlot::sjt.xtab(var.row = Datos_EBS_2023$satisfaccion_trabajo,
                 var.col = Datos_EBS_2023$salud_mental,
                 show.summary = F, 
                 emph.total = T, 
                 show.row.prc = T, 
                 show.col.prc = T)


ggplot(Datos_EBS_2023, aes(
  x = salud_mental,
  y = satisfaccion_trabajo
)) + geom_jitter(width = 0.2, height = 0.2)


# 4. Análisis bivariado entre variable continua y categórica

ct_tt_sm <- cor.test(Datos_EBS_2023$tiempo_trabajo, Datos_EBS_2023$salud_mental, method = "pearson", use = "pairwise.complete.obs")




plot(Datos_EBS_2023$salud_mental ~ Datos_EBS_2023$tiempo_trabajo,
     main = "Grafico Scatterplot de variables Salud Mental y Tiempo de Trabajo", 
     xlab = "Tiempo de Trabajo", 
     ylab = "Salud Mental",
     pch = 16, col = rgb(0, 0, 1, 0.6))



mc_st_sm_tt <- sjPlot::tab_corr(Datos_EBS_2023,
                 corr.method = "pearson", 
                 na.deletion = "pairwise", 
                 triangle = "lower",        
                 title = "titulo")

# 5. Exportar tablas a output/tables/ y gráficos a output/graphs/





