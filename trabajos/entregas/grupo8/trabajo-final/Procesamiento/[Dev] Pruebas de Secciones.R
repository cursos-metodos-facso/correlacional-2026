# Configurando Ambiente.
# -------------------
pacman::p_load(
    tidyverse, # Herramientas para ciencias sociales. https://tidyverse.org/
    haven, # Para importar otros tipos de archivo. https://haven.tidyverse.org/
    here, # Para encontrar la ubicación del proyecto. https://here.r-lib.org/
    kableExtra, # Para estilizar tablas. https://cran.r-project.org/web/packages/kableExtra/
    sjPlot, # Colección para visualización de datos. https://strengejacke.github.io/sjPlot/
    psych, # Herramientas para la psicología. https://cran.r-project.org/web/packages/psych/
    rcompanion, # Funciones para educación de extensión y estadística biológica. https://cran.r-project.org/web/packages/rcompanion/
    languageserver # Herramientas para funciones personalizadas.
)

options(scipen = 999)
rm(list = ls())

# Ubicaciones.
# ------------
here::i_am(file.path("Procesamiento", "Procesado.R"))
entrada <- file.path(here(), "Entrada")
procesamiento <- file.path(here(), "Procesamiento")
secciones <- file.path(procesamiento, "Secciones")
salida <- file.path(here(), "Salida", "Productos")

# Cargando y seleccionando datos.
# -------------------------------
print("Cargando base de datos...")
load(file.path(salida, "casen_procesada.RData"))
source(file.path(procesamiento, "Secciones", "Tratamiento de Casos Nulos.R"))
tratar_casos_nulos(casen, entrada, procesamiento, salida)

# Insertar código de prueba aquí abajo.
# -------------------------------------