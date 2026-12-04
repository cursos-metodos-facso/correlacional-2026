# ESTADÍSTICA CORRELACIONAL 2026 · PREPARACIÓN DE DATOS
# Completar desde la carpeta raíz del proyecto (donde está index.qmd).
# No modificar la base original. Utilizar rutas relativas.

# 1. Cargar los paquetes necesarios ----------------------------------------
 
pacman::p_load(
  dplyr,      
  haven,      
  sjlabelled  
)
 
# 2. Importar los datos desde input/data/original/ -------------------------
# Formato real: .dta (ISSP 2023, National Identity III, ZA10010)
 
datos <- haven::read_dta("input/data/original/ZA10010_v1-0-0.dta")
 
n_original <- nrow(datos)
n_original
 
# 3. Seleccionar las variables de interés y los casos pertinentes ----------
# Concepto central: nacionalismo (v10)
# Variables explicativas: Años en sistema educativo (EDUCYRS), orgullo general (v14:v19)
# Variables de control/descripción: edad (AGE) y país (country)
# Se conservan todos los países y todos los casos.
 
datos_sel <- datos |>
  dplyr::select(country, EDUCYRS, AGE, v10, v14:v19) |>
  dplyr::mutate(
    pais = as.character(haven::as_factor(country)),  # etiqueta del país
    dplyr::across(c(EDUCYRS, AGE, v10, v14:v19), as.numeric)
  ) |>
  dplyr::select(-country)
 
# 4. Revisar valores perdidos y códigos especiales de no respuesta ---------
# En ISSP los códigos especiales son valores negativos (p. ej. -9, -8, -4, -1)
 
vars_num <- c("EDUCYRS", "AGE", "v10", paste0("v", 14:19))
 
# Cantidad de códigos negativos y de NA ya existentes, por variable
data.frame(
  variable  = vars_num,
  negativos = sapply(datos_sel[vars_num], function(x) sum(x < 0, na.rm = TRUE)),
  NA_previos = sapply(datos_sel[vars_num], function(x) sum(is.na(x))),
  row.names = NULL
)
 
# Los valores negativos se tratan como NA
datos_sel <- datos_sel |>
  dplyr::mutate(
    dplyr::across(dplyr::all_of(vars_num), ~ dplyr::if_else(.x < 0, NA_real_, .x))
  )
 
# Casos válidos por variable luego de la limpieza
sapply(datos_sel[vars_num], function(x) sum(!is.na(x)))
 
# 5. Recodificar y etiquetar las variables según el cuestionario -----------
 
# Justificación: en el cuestionario valores altos indican menor acuerdo/orgullo.
# Se invierte para que más = más nacionalismo / más orgullo.
# Importante: se invierte DESPUÉS de pasar los negativos a NA.
#   - v10 (nacionalismo): escala 1 a 5 -> 6 - x (1 pasa a 5)
#   - v14:v19 (orgullo):  escala 1 a 4 -> 5 - x (1 pasa a 4)
 
items_orgullo <- paste0("v", 14:19)
 
# Verificación de los rangos originales antes de invertir
rangos_nac <- range(datos_sel$v10, na.rm = TRUE)
rangos_org <- sapply(datos_sel[items_orgullo], range, na.rm = TRUE)
rangos_nac
rangos_org
stopifnot(all(rangos_nac == c(1, 5)),
          all(rangos_org[1, ] == 1), all(rangos_org[2, ] == 4))
 
datos_proc <- datos_sel |>
  dplyr::mutate(
    v10 = 6 - v10,
    dplyr::across(dplyr::all_of(items_orgullo), ~ 5 - .x)
  )
# 5.2 Orgullo general: promedio de los 6 ítems (NA si falta alguno)
datos_proc <- datos_proc |>
  dplyr::mutate(orgullo = rowMeans(dplyr::across(v14:v19)))
 
# 5.3 Edad categorizada: Joven 15-29, Adulto 30-59, Adulto mayor 60+
datos_proc <- datos_proc |>
  dplyr::mutate(
    edad_cat = dplyr::case_when(
      AGE >= 18 & AGE <= 29 ~ 1,
      AGE >= 30 & AGE <= 59 ~ 2,
      AGE >= 60             ~ 3,
      TRUE ~ NA_real_
    )
  )
 
# 5.4 Renombrar y ordenar variables finales
datos_proc <- datos_proc |>
  dplyr::select(
    pais,
    nacionalismo = v10,
    orgullo,
    educacion    = EDUCYRS,
    edad         = AGE,
    edad_cat
  )
 
# 5.5 Etiquetar variables y categorías
datos_proc$edad_cat <- sjlabelled::set_labels(
  datos_proc$edad_cat,
  labels = c("Joven (15-29)" = 1,
             "Adulto (30-59)" = 2,
             "Adulto mayor (60+)" = 3)
)
 
datos_proc$pais         <- sjlabelled::set_label(datos_proc$pais, label = "País")
datos_proc$nacionalismo <- sjlabelled::set_label(datos_proc$nacionalismo,
                             label = "Nacionalismo (v10, escala invertida 1-5)")
datos_proc$orgullo      <- sjlabelled::set_label(datos_proc$orgullo,
                             label = "Orgullo general (promedio v14-v19, escala invertida 1-5)")
datos_proc$educacion    <- sjlabelled::set_label(datos_proc$educacion,
                             label = "Años de educación (EDUCYRS)")
datos_proc$edad         <- sjlabelled::set_label(datos_proc$edad, label = "Edad en años")
datos_proc$edad_cat     <- sjlabelled::set_label(datos_proc$edad_cat, label = "Edad categorizada")
 
# Revisión de las variables procesadas
sjmisc::frq(datos_proc$nacionalismo)
sjmisc::frq(datos_proc$edad_cat)
summary(datos_proc$orgullo)
 
# 5.6 Documentación de N original, exclusiones y N analítico
# (la base procesada conserva todos los casos; el análisis excluye por listwise)
n_analitico <- datos_proc |>
  dplyr::filter(!is.na(nacionalismo), !is.na(educacion), !is.na(orgullo)) |>
  nrow()
 
data.frame(
  criterio = c("N original", "Excluidos por NA en nacionalismo, educación u orgullo",
               "N analítico (casos completos)"),
  n = c(n_original, n_original - n_analitico, n_analitico)
)
 
# 6. Guardar la base procesada en input/data/proc/ -------------------------
 
save(datos_proc, file = "input/data/proc/issp2023_proc.RData")
