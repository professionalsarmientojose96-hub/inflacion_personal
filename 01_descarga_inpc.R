# 01_descarga_inpc.R — Descarga el INPC desde la API del INEGI
# Guarda el resultado en datos/inpc.csv para no llamar a la API cada vez.
# Vuelve a correrlo cada mes, cuando el INEGI publique datos nuevos.
source("00_config.R")

if (INEGI_TOKEN == "") {
  stop("Falta el token. Copia .Renviron.example como .Renviron, ",
       "pon tu token y reinicia R.")
}

# ---------------------------------------------------------------------
# Descargar un indicador
# ---------------------------------------------------------------------
# URL de la API de indicadores del INEGI:
#   .../INDICATOR/{id}/es/{área}/{solo_el_último}/{fuente}/2.0/{token}
#   área 00 = nacional; false = toda la historia;
#   BIE-BISE = fuente de datos (el INEGI la cambió; antes era "BIE").
# Si la URL falla, compárala con la que genera el "Constructor de
# consultas" en https://www.inegi.org.mx/servicios/api-indicadores/
descargar_indicador <- function(id) {
  url <- paste0(
    "https://www.inegi.org.mx/app/api/indicadores/desarrolladores/jsonxml/",
    "INDICATOR/", id, "/es/00/false/BIE-BISE/2.0/", INEGI_TOKEN, "?type=json"
  )

  respuesta <- request(url) |>
    req_retry(max_tries = 3) |>   # reintenta si la API falla un momento
    req_perform() |>
    resp_body_json(simplifyVector = TRUE)

  # Cada observación trae TIME_PERIOD ("2026/10") y OBS_VALUE ("140.5")
  respuesta$Series$OBSERVATIONS[[1]] |>
    transmute(
      id_inegi = id,
      fecha    = as.Date(paste0(TIME_PERIOD, "/01"), format = "%Y/%m/%d"),
      valor    = as.numeric(OBS_VALUE)
    ) |>
    filter(!is.na(valor))
}

# ---------------------------------------------------------------------
# Descargar todos los indicadores que se usan (sin repetir)
# ---------------------------------------------------------------------
ids <- unique(c(ID_INPC_GENERAL, pesos$id_inegi))

inpc <- lapply(ids, function(id) {
  message("Descargando indicador ", id, "...")
  descargar_indicador(id)
}) |>
  bind_rows() |>
  arrange(id_inegi, fecha)

write_csv(inpc, "datos/inpc.csv")
cat("Guardado datos/inpc.csv:", nrow(inpc), "registros de", length(ids), "indicadores\n")
cat("Último dato:", format(max(inpc$fecha), "%B %Y"), "\n")
