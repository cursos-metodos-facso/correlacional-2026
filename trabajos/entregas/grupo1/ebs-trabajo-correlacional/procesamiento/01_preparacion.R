# ESTADÍSTICA CORRELACIONAL 2026 · PREPARACIÓN DE DATOS
# Completar desde la carpeta raíz del proyecto (donde está index.qmd).
# No modificar la base original. Utilizar rutas relativas.

# 1. Cargar los paquetes necesarios
library(dplyr)
library(kableExtra)
 
library("pacman")
pacman::p_load(tidyverse,    
               summarytools, 
               sjmisc,       
               haven,
               readxl) 

# 2. Importar los datos desde input/data/original/
#    Identificar el formato real (p. ej., .csv, .rds, .dta, .RData).
load("input/data/original/datos")

# 3. Seleccionar las variables de interés y los casos pertinentes
#    Conservar un concepto central y al menos dos variables explicativas.

datos <- EBS_2023_vp |> transmute(
  satif_vida = a1,                      # Variable dependiente (tema, respuesta)
  veces_deporte = ss8,                  # Variable independiente (explicativa)
  ev_medioambiente = g2,                # Variable independiente (explicativa)
  tcuidados = tcuidados                 # Variable independiente (explicativa)  
) |>
  sjmisc::set_na(na = c(-99, -88, -89)) # Codificar como NA a -99, -88, -89

# 4. Revisar valores perdidos y códigos especiales de no respuesta
#    Documentar N original, criterios de exclusión y N analítico.

# 5. Recodificar y etiquetar las variables según el cuestionario
#    Justificar las transformaciones y respetar el nivel de medición.

# 6. Guardar la base procesada en input/data/proc/
#    Mantener intacto el archivo original.
save(datos, file = "input/data/proc/base_procesada.RData")
