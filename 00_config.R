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
# Indicador del INPC general (índice mensual, nacional, base 2Q jul 2018,
# canasta actualizada en 2024). El id anterior, 628194, dejó de
# actualizarse en julio de 2024.
# Se usa para comparar y como respaldo de las categorías sin indicador.
ID_INPC_GENERAL <- "910392"

# El token se lee de .Renviron (ver .Renviron.example). Nunca va en el código.
INEGI_TOKEN <- Sys.getenv("INEGI_TOKEN")

# ---------------------------------------------------------------------
# 2. Categorías y gastos
# ---------------------------------------------------------------------
# col_types: texto (c) para que los ids no se conviertan en números.
categorias <- read_csv("datos/categorias.csv", col_types = "ccc")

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
  left_join(select(categorias, categoria, id_inegi), by = "categoria") |>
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

# ---------------------------------------------------------------------
# 5. Inflación anual: índice de este mes contra el MISMO MES del año pasado
# ---------------------------------------------------------------------
# Se une por fecha y no con lag(valor, 12), porque lag cuenta filas: si a la
# serie le falta un mes, compararía contra el mes equivocado.
# En SQL: JOIN inpc AS anterior ON anterior.fecha = inpc.fecha - 1 año
calcular_inflacion_anual <- function(datos) {
  anterior <- datos |>
    transmute(id_inegi,
              fecha = seq_fecha_mas_un_anio(fecha),
              valor_anterior = valor)

  datos |>
    inner_join(anterior, by = c("id_inegi", "fecha")) |>
    mutate(inflacion_anual = valor / valor_anterior - 1) |>
    arrange(id_inegi, fecha)
}

# Suma un año a cada fecha (todas son día 1, así que no hay problema con el 29 de febrero)
seq_fecha_mas_un_anio <- function(fechas) {
  as.Date(paste0(as.integer(format(fechas, "%Y")) + 1, format(fechas, "-%m-%d")))
}

# Para los módulos que necesitan el INPC
requiere_inpc <- function() {
  if (is.null(inpc)) {
    stop("No existe datos/inpc.csv. Corre primero source(\"01_descarga_inpc.R\")")
  }
}
