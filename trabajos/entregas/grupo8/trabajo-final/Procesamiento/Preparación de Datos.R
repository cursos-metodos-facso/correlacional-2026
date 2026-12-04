# Configurando Ambiente.
# -------------------
pacman::p_load(
    tidyverse, # Herramientas para ciencias sociales.
    haven, # Para importar otros tipos de archivo.
    here # Para encontrar la ubicación del proyecto.
)

options(scipen = 999)
rm(list = ls())

# Ubicaciones.
# ------------
here::i_am(file.path("Procesamiento", "Preparación de Datos.R"))
entrada <- file.path(here(), "Entrada")
procesamiento <- file.path(here(), "Procesamiento")
salida <- file.path(here(), "Salida", "Productos")

# Cargando y seleccionando datos.
# -------------------------------
print("Cargando base de datos...")
load(file.path(entrada, "casen_2024.RData"))

print("Seleccionando las variables a trabajar...")
casen <- casen_2024 %>%
filter(
    edad >= 15 # Edad laboral mínima.
) %>%
mutate(.keep = "none",
    trabajo_domestico_ex = if_else(o7 %in% c( # Es trabajador(a) de hogar exclusivo(a) si...
        3, # Si no trabaja porque tiene que cuidar a niños o niñas.
        4, # Si no trabaja porque tiene que cuidar a algún adulto mayor.
        5, # Si no trabaja porque tiene que cuidar a otro familiar.
        10 # Si no trabaja porque tiene quehaceres del hogar.
        ), true = 1, false = 0),

    sexo = zap_labels(sexo), # Selecciona sexo. "1" es hombre, "2" es mujer.

    edad = zap_labels(edad), # Selecciona edad.

    nivel_educacional = recode_values(zap_labels(e6a), # Selecciona nivel educacional.
        1 ~ 1, # Nunca asistió. | Nunca asistió.
        2 ~ 2, # Sala cuna. | Sala cuna.
        3 ~ 3, # Jardín infantil. | Jardín infantil.
        4 ~ 4, # Prekínder-kínder. | Prekínder-kinder.
        5 ~ 5, # Educación especial (diferencial). | Educación básica,
        6 ~ 5, # Primaria del sistema antiguo. | Educación básica.
        7 ~ 5, # Educación básica. | Educación básica.
        8 ~ 6, # Humanidades del sistema antiguo. | Educación media.
        9 ~ 6, # Educación media científico-humanista. | Educación media.
        10 ~ 6, # Técnica, comercial, industrial o normalista de sistema antiguo. | Educación media.
        11 ~ 6, # Educación media técnica profesional. | Educación media.
        12 ~ 7, # Técnico Nivel Superior. | Técnico.
        13 ~ 8, # Profesional. | Profesional.
        14 ~ 9, # Magíster. | Magíster.
        15 ~ 10 # Doctorado. | Doctorado.
    ), 

    hijos = zap_labels(s5) %>% na_if(-88), # Selecciona hijos tenidos.
    
    pareja = if_else(ecivil %in% c( # Tiene pareja si...
        1, # Si es casado.
        2, # Si tiene conviviente o pareja sin acuerdo de unión civil.
        3  # Si tiene conviviente o pareja con acuerdo de unión civil.
        ), true = 1, false = 0)
)

# Guardando la base de datos acotada.
# -----------------------------------
print("Guardando los datos a utilizar...")
save(casen, file = file.path(salida, "casen_procesada.RData"))