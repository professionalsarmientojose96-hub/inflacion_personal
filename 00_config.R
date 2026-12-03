# =====================================================================
# 00_config.R — Base del proyecto: paquetes, configuración y datos
# =====================================================================
# Lo usan todos los módulos con source("00_config.R").
# Aquí va todo lo que más de un módulo necesita:
#   - categorias: cada categoría de gasto y su indicador del INEGI
#   - gastos:     cuánto gastas al mes en cada categoría
#   - pesos:      qué parte de tu gasto es cada categoría (suman 1)
#   - inpc:       los índices descargados (NULL si aún no se descargan)
#
# Primera vez:
#   install.packages(c("readr", "dplyr", "ggplot2", "scales", "httr2"))
# =====================================================================

library(readr)    # leer y escribir CSV
library(dplyr)    # transformar datos
library(ggplot2)  # gráficas
library(scales)   # formato de porcentajes en los ejes
library(httr2)    # llamar a la API del INEGI

# ---------------------------------------------------------------------
# 1. Configuración
# ---------------------------------------------------------------------
# Indicador del INPC general (índice mensual, nacional).
# Se usa para comparar y como respaldo de las categorías sin indicador.
ID_INPC_GENERAL <- "628194"

# El token se lee de .Renviron (ver .Renviron.example). Nunca va en el código.
INEGI_TOKEN <- Sys.getenv("INEGI_TOKEN")

# ---------------------------------------------------------------------
# 2. Categorías y gastos
# ---------------------------------------------------------------------
# col_types: texto (c) para que los ids no se conviertan en números.
categorias <- read_csv("datos/categorias.csv", col_types = "cc")

# Igual que en el rastreador: si existen tus gastos reales se usan;
# si no (por ejemplo, al clonar el repositorio), se usan los de ejemplo.
archivo_gastos <- if (file.exists("datos/gastos.csv")) {
  "datos/gastos.csv"
} else {
  "datos/gastos_ejemplo.csv"
}
message("Usando gastos de: ", archivo_gastos)

gastos <- read_csv(archivo_gastos, col_types = "cd")

# Categorías del CSV de gastos que no existen en categorias.csv
# (casi siempre es un error de escritura o un acento)
desconocidas <- setdiff(gastos$categoria, categorias$categoria)
if (length(desconocidas) > 0) {
  stop("Estas categorías de gastos no están en datos/categorias.csv: ",
       paste(desconocidas, collapse = ", "))
}

# ---------------------------------------------------------------------
# 3. Pesos: qué tanto pesa cada categoría en TU gasto
# ---------------------------------------------------------------------
# Si una categoría todavía no tiene indicador, se usa el INPC general
# para ella (así el análisis corre desde el primer día).
pesos <- gastos |>
  left_join(categorias, by = "categoria") |>
  mutate(
    id_inegi = coalesce(na_if(id_inegi, ""), ID_INPC_GENERAL),
    peso     = gasto_mensual / sum(gasto_mensual)
  )

# ---------------------------------------------------------------------
# 4. INPC descargado (lo crea 01_descarga_inpc.R)
# ---------------------------------------------------------------------
inpc <- if (file.exists("datos/inpc.csv")) {
  read_csv("datos/inpc.csv", col_types = "cDd")
} else {
  NULL
}

# Para los módulos que necesitan el INPC
requiere_inpc <- function() {
  if (is.null(inpc)) {
    stop("No existe datos/inpc.csv. Corre primero source(\"01_descarga_inpc.R\")")
  }
}
