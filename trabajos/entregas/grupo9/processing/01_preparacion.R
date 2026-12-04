# ESTADÍSTICA CORRELACIONAL 2026 · PREPARACIÓN DE DATOS
# Completar desde la carpeta raíz del proyecto (donde está index.qmd).
# No modificar la base original. Utilizar rutas relativas.

# 1. Cargar los paquetes necesarios
if (!require("pacman")) install.packages("pacman")
pacman::p_load(
  tidyverse,   # Manipulación de datos (dplyr, tidyr)
  haven,       # Lectura de bases .dta / .sav
  sjlabelled   # Etiquetado de variables
)

# 2. Importar los datos desde input/data/original/
#    Identificar el formato real (p. ej., .csv, .rds, .dta, .RData).
casen2024 <- read_dta("input/data/original/casen_2024.dta")

n_original <- nrow(casen2024)
message("N original: ", n_original)

# 3. Seleccionar las variables de interés y los casos pertinentes
#    Conservar un concepto central y al menos dos variables explicativas.
casen2024_subset <- casen2024 %>%
  select(folio, id_persona, edad, sexo, y5i_preg, ytotcor, ytrabajocor, expr)

# Liberar memoria eliminando la base completa sin tocar el archivo original
rm(casen2024)
gc()

# 4. Revisar valores perdidos y códigos especiales de no respuesta
#    Documentar N original, criterios de exclusión y N analítico.
perdidos_iniciales <- colSums(is.na(casen2024_subset %>% select(sexo, y5i_preg, ytotcor, ytrabajocor)))
print(perdidos_iniciales)

casen2024_subset <- casen2024_subset %>%
  mutate(
    across(
      c(sexo, y5i_preg, ytotcor, ytrabajocor),
      ~ ifelse(.x %in% c(-88, -99, -66), NA, .x)
    )
  )

# 5. Recodificar y etiquetar las variables según el cuestionario
#    Justificar las transformaciones y respetar el nivel de medición.
casen2024_subset <- casen2024_subset %>%
  mutate(
    # 5.1 Variable dependiente: Beneficio de sala cuna o guardería (y5i_preg)
    # Original CASEN: 1 = Sí, 2 = No -> Recodificada de menos a más: 0 = No recibe, 1 = Sí recibe
    sala_cuna = case_when(
      y5i_preg == 2 ~ 0,
      y5i_preg == 1 ~ 1,
      TRUE ~ NA_real_
    ),
    sala_cuna_fac = factor(
      sala_cuna,
      levels = c(0, 1),
      labels = c("No recibe", "Sí recibe")
    ),
    # 5.2 Variable independiente 1: Ingreso individual total corregido (ytotcor)
    ingreso_ind = as.numeric(ytotcor),
    ingreso_ind_miles = ingreso_ind / 1000,
    ingreso_trab = as.numeric(ytrabajocor),
    # 5.3 Variable independiente 2: Sexo recodificado de menos a más (dummy Mujer)
    # Original CASEN: 1 = Hombre, 2 = Mujer -> Recodificada: 0 = Hombre, 1 = Mujer
    sexo_mujer = case_when(
      sexo == 1 ~ 0,
      sexo == 2 ~ 1,
      TRUE ~ NA_real_
    ),
    sexo_fac = factor(
      sexo_mujer,
      levels = c(0, 1),
      labels = c("Hombre", "Mujer")
    )
  ) %>%
  select(
    folio, id_persona, edad,
    sala_cuna, sala_cuna_fac,
    ingreso_ind, ingreso_ind_miles, ingreso_trab,
    sexo_mujer, sexo_fac, expr
  ) %>%
  drop_na(sala_cuna, ingreso_ind, sexo_mujer) %>%
  var_labels(
    sala_cuna = "Beneficio de guardería o sala cuna mes pasado (0 = No recibe, 1 = Sí recibe)",
    ingreso_ind = "Ingreso total individual corregido (CLP mensuales)",
    ingreso_ind_miles = "Ingreso total individual corregido (miles de CLP)",
    ingreso_trab = "Ingreso del trabajo individual corregido (CLP mensuales)",
    sexo_mujer = "Sexo (0 = Hombre, 1 = Mujer)"
  )

n_analitico <- nrow(casen2024_subset)
message("N analítico: ", n_analitico)

# 6. Guardar la base procesada en input/data/proc/
#    Mantener intacto el archivo original.
if (!dir.exists("input/data/proc")) dir.create("input/data/proc", recursive = TRUE)
save(casen2024_subset, file = "input/data/proc/casen2024_subset.Rdata")
