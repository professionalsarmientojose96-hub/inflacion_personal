# 02_inflacion_oficial.R — ¿Cómo se ha movido la inflación oficial?
source("00_config.R")
requiere_inpc()

# Inflación anual = cuánto subió el índice contra el mismo mes del año anterior.
# En SQL sería: valor / LAG(valor, 12) OVER (ORDER BY fecha) - 1
inflacion_oficial <- inpc |>
  filter(id_inegi == ID_INPC_GENERAL) |>
  arrange(fecha) |>
  mutate(inflacion_anual = valor / lag(valor, 12) - 1) |>
  filter(!is.na(inflacion_anual))

print(tail(inflacion_oficial, 12))

grafica_oficial <- ggplot(inflacion_oficial, aes(x = fecha, y = inflacion_anual)) +
  geom_line(linewidth = 0.9, color = "#2b6cb0") +
  geom_hline(yintercept = 0.03, linetype = "dashed", color = "grey50") +
  annotate("text", x = min(inflacion_oficial$fecha), y = 0.03,
           label = "Meta de Banxico: 3%", hjust = 0, vjust = -0.5,
           size = 3.5, color = "grey40") +
  scale_y_continuous(labels = percent_format(accuracy = 1)) +
  labs(
    title = "Inflación anual en México (INPC general)",
    x     = NULL,
    y     = "Inflación anual"
  ) +
  theme_minimal(base_size = 12)

print(grafica_oficial)

ggsave("salidas/inflacion_oficial.png", grafica_oficial,
       width = 10, height = 5, dpi = 150, bg = "white")
cat("Gráfica guardada en salidas/inflacion_oficial.png\n")
