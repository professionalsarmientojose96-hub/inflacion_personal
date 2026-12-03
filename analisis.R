# analisis.R — Principal: corre todo en orden
#
# El INPC solo se descarga si todavía no existe datos/inpc.csv.
# Para actualizarlo (cada mes), corre source("01_descarga_inpc.R").

if (!file.exists("datos/inpc.csv")) source("01_descarga_inpc.R")
source("02_inflacion_oficial.R")
source("03_inflacion_personal.R")
