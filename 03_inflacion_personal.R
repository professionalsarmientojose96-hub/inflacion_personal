# 03_inflacion_personal.R — ¿Mi inflación es igual a la oficial?
source("00_config.R")
requiere_inpc()

# ---------------------------------------------------------------------
# 1. Inflación anual de cada indicador
# ---------------------------------------------------------------------
inflacion_por_indicador <- calcular_inflacion_anual(inpc)

# ---------------------------------------------------------------------
# 2. Inflación personal = promedio ponderado por tu gasto
# ---------------------------------------------------------------------
# Si gastas 40% en comida y la comida subió 8%, aporta 0.40 × 8% = 3.2 puntos.
# Varias categorías pueden usar el mismo indicador: se suman sus pesos.
pesos_por_indicador <- pesos |>
  group_by(id_inegi) |>
  summarise(peso = sum(peso), .groups = "drop")

inflacion_personal <- inflacion_por_indicador |>
  inner_join(pesos_por_indicador, by = "id_inegi") |>
  group_by(fecha) |>
  # solo fechas donde todos tus indicadores tienen dato
  filter(n() == nrow(pesos_por_indicador)) |>
  summarise(personal = sum(peso * inflacion_anual), .groups = "drop")

# ---------------------------------------------------------------------
# 3. Comparar contra la oficial
# ---------------------------------------------------------------------
comparacion <- inflacion_por_indicador |>
  filter(id_inegi == ID_INPC_GENERAL) |>
  select(fecha, oficial = inflacion_anual) |>
  inner_join(inflacion_personal, by = "fecha") |>
  mutate(diferencia = personal - oficial)

ultimo <- slice_max(comparacion, fecha, n = 1)

cat("\n", format(ultimo$fecha, "%B %Y"), "\n",
    "  Inflación oficial: ", percent(ultimo$oficial, accuracy = 0.1), "\n",
    "  Tu inflación:      ", percent(ultimo$personal, accuracy = 0.1), "\n",
    "  Diferencia:        ", sprintf("%+.1f puntos", ultimo$diferencia * 100), "\n\n",
    sep = "")

sin_indicador <- categorias$categoria[is.na(categorias$id_inegi) | categorias$id_inegi == ""]
sin_indicador <- intersect(sin_indicador, gastos$categoria)
if (length(sin_indicador) > 0) {
  message("Ojo: estas categorías usan el INPC general porque no tienen indicador ",
          "en datos/categorias.csv: ", paste(sin_indicador, collapse = ", "))
}

# ---------------------------------------------------------------------
# 4. Gráfica
# ---------------------------------------------------------------------
# Pasar de formato ancho (oficial, personal) a largo para graficar 2 líneas.
# Solo años recientes: la hiperinflación de los 80 aplasta la escala.
desde <- as.Date("2015-01-01")
comparacion_larga <- filter(comparacion, fecha >= desde)
comparacion_larga <- bind_rows(
  transmute(comparacion_larga, fecha, serie = "Oficial (INPC)", inflacion = oficial),
  transmute(comparacion_larga, fecha, serie = "Tu inflación",   inflacion = personal)
)

grafica_personal <- ggplot(comparacion_larga,
                           aes(x = fecha, y = inflacion, color = serie)) +
  geom_line(linewidth = 1) +
  scale_y_continuous(labels = percent_format(accuracy = 1)) +
  scale_color_manual(values = c("Oficial (INPC)" = "grey55", "Tu inflación" = "#c53030")) +
  labs(
    title    = "Tu inflación contra la oficial",
    subtitle = paste("Ponderada con tus gastos de", archivo_gastos),
    x        = NULL,
    y        = "Inflación anual",
    color    = NULL
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

print(grafica_personal)

ggsave("salidas/inflacion_personal.png", grafica_personal,
       width = 10, height = 5, dpi = 150, bg = "white")
cat("Gráfica guardada en salidas/inflacion_personal.png\n")
