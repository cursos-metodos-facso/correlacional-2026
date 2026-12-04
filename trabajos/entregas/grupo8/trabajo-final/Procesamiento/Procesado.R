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

# Importando partes del trabajo.
# ------------------------------
lista_secciones <- list.files(path = secciones) # Vector con los nombres de cada archivo.

for(i in seq_along(lista_secciones)){
    print("Cargando la sección:" %>% paste(lista_secciones[i]))
    source(paste(sep = "/", secciones, lista_secciones[i])) # Cargando la sección listada como una función.
}

# Definiendo operaciones a llevar a cabo.
# ---------------------------------------
operaciones <- data.frame( # Rellenar con TRUE o FALSE según si se requieren o no ciertas operaciones.
    casos_nulos = T, # Nota: si está desactivado, no se eliminarán los casos nulos.
    tab_descrp_cont = T,
    tab_descrp_cat = T,
    vtde_edad = T,
    vtde_hijos = T,
    vtde_niveleducativo = T,
    vtde_pareja = T,
    vtde_sexo = T,
    csexo_pareja = T,
    cor_tab = T,
    cor_tab_edad = T,
    cor_tab_hijos = T,
    cor_tab_niveleducativo = T,
    cor_tab_pareja = T,
    cor_tab_pareja_por_sexo = T,
    cor_tab_sexo = T,
    cohen_tab = T,
    var_tab = T
)

# Calculando, tabulando, graficando y eliminando casos nulos.
# -----------------------------------------------------------
if(operaciones$casos_nulos) tratar_casos_nulos(casen, entrada, procesamiento, salida)

# Calculando y tabulando descriptivos para variables continuas.
# -------------------------------------------------------------
if(operaciones$tab_descrp_cont) tabla_descriptivos_continuas(casen, salida)

# Calculando y tabulando descriptivos apra variables categóricas.
# ---------------------------------------------------------------
if(operaciones$tab_descrp_cat) tabla_descriptivos_categóricas(casen, salida)

# Graficando la relación entre TDE y edad.
# ----------------------------------------
if(operaciones$vtde_edad) visualizar_tde_edad(casen, salida)

# Graficando la relación entre TDE e hijos.
# -----------------------------------------
if(operaciones$vtde_hijos) visualizar_tde_hijos(casen, salida)

# Graficando la relación entre TDE y nivel educativo.
# ---------------------------------------------------
if(operaciones$vtde_niveleducativo) visualizar_tde_nivel_educativo(casen, salida)

# Graficando la relación entre TDE y pareja.
# ------------------------------------------
if(operaciones$vtde_pareja) visualizar_tde_pareja(casen, salida)

# Graficando la relación entre TDE y sexo.
# ----------------------------------------
if(operaciones$vtde_sexo) visualizar_tde_sexo(casen, salida)

# Creando tabla de contingencia de TDE entre sexo y pareja.
# ---------------------------------------------------------
if(operaciones$csexo_pareja) contingencia_sexo_pareja(casen, salida)

# Creando tabla de correlaciones de TDE.
# --------------------------------------
if(operaciones$cor_tab) tabla_correlaciones_tde(casen, salida)

# Creando tabla de correlación entre TDE y edad.
# ----------------------------------------------
if(operaciones$cor_tab_edad) tabla_correlación_tde_edad(casen, salida)

# Creando tabla de correlación entre TDE e hijos.
# -----------------------------------------------
if(operaciones$cor_tab_hijos) tabla_correlación_tde_hijos(casen, salida)

# Creando tabla de correlación entre TDE y nivel educativo.
# ---------------------------------------------------------
if(operaciones$cor_tab_niveleducativo) tabla_correlación_tde_nivel_educativo(casen, salida)

# Creando tabla de correlación entre TDE y pareja.
# ------------------------------------------------
if(operaciones$cor_tab_pareja) tabla_correlación_tde_pareja(casen, salida)

# Creando tabla de correlación entre TDE y pareja diferenciada por sexo.
# ----------------------------------------------------------------------
if(operaciones$cor_tab_pareja_por_sexo) tabla_correlación_pareja_por_sexo(casen, salida)

# Creando tabla de correlación entre TDE y sexo.
# ----------------------------------------------
if(operaciones$cor_tab_pareja_por_sexo) tabla_correlación_tde_sexo(casen, salida)

# Generando tabla permanente de criterios de Cohen.
# -------------------------------------------------
if(operaciones$cohen_tab) tabla_cohen(salida)

# Generando tabla permanente con variables utilizadas.
# ----------------------------------------------------
if(operaciones$var_tab) tabla_variables_utilizadas(salida)