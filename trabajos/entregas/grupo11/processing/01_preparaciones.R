# ESTADÍSTICA CORRELACIONAL 2026 · PREPARACIÓN DE DATOS

# 1. Cargar los paquetes necesarios
if (!requireNamespace("pacman", quietly = TRUE)) install.packages("pacman")
pacman::p_load(tidyverse, 
               ggplot2,
               sjPlot,
               dplyr,
               ggpubr,
               sjmisc, 
               corrplot,  
               psych,
               haven, 
               broom,
               car,
               rempsyc)

options(scipen = 999) 
rm(list = ls()) 

# 2. Importar los datos desde input/data/original/
load("~/Escritorio/Grupo_12_Trabajo_Final/input/data/original/Base de datos EBS 2023.RData")

# 3. Seleccionar las variables de interés y los casos pertinentes
Datos_EBS_2023 <- dplyr::select(EBS_2023_vp, a4, u1_a, ss7_b)

# 4. Revisar valores perdidos y códigos especiales de no respuesta
Datos_EBS_2023$a4 <- recode(Datos_EBS_2023$a4, "c(-88,-99)=NA")
Datos_EBS_2023$u1_a <- recode(Datos_EBS_2023$u1_a, "c(-88,-99)=NA")
Datos_EBS_2023$ss7_b <- recode(Datos_EBS_2023$ss7_b, "c(-88,-99)=NA")

# 5. Recodificar y etiquetar las variables según el cuestionario
Datos_EBS_2023<- Datos_EBS_2023 %>% rename("satisfaccion_trabajo" = a4,
                                           "tiempo_trabajo" = u1_a,
                                           "salud_mental"= ss7_b)

# 6. Guardar la base procesada en input/data/proc/
save(Datos_EBS_2023, file = "~/Escritorio/Grupo_12_Trabajo_Final/input/data/proc/Datos_EBS_2023.RData")
     