# ¿Mi inflación es igual a la oficial?

Proyecto en **R** que calcula tu **inflación personal** según lo que gastas de verdad y la compara con la
inflación oficial de México (INPC del INEGI).

La inflación oficial es un promedio de lo que gasta todo el país. Si tú gastas más en comida, renta o
transporte que el promedio, tu inflación puede ser muy distinta. Este proyecto la calcula.

> El repositorio incluye `datos/gastos_ejemplo.csv` con gastos **ficticios**.
> Tus gastos reales van en `datos/gastos.csv`, que no se sube a GitHub; si existe, se usa en lugar del ejemplo.

## Cómo se calcula

1. Se descarga el INPC de cada categoría de gasto desde la API del INEGI.
2. Se calcula la inflación anual de cada una: el índice de este mes contra el del mismo mes del año pasado.
3. Se pondera con tu gasto: si 40% de tu dinero se va en comida y la comida subió 8%, aporta 3.2 puntos.

```
tu inflación = Σ (peso de la categoría en tu gasto × inflación de la categoría)
```

## Requisitos

- [R](https://cran.r-project.org/) 4.x y VS Code con la extensión **R** (REditorSupport), o Positron / RStudio
- Paquetes:

```r
install.packages(c("readr", "dplyr", "ggplot2", "scales", "httr2"))
```

- Un **token gratis** de la [API de indicadores del INEGI](https://www.inegi.org.mx/servicios/api_indicadores.html)
- Para el reporte (opcional): [Quarto](https://quarto.org/)

## Uso

1. Copia `.Renviron.example` como `.Renviron` y pon tu token. Reinicia R.
2. (Opcional) Copia `datos/gastos_ejemplo.csv` como `datos/gastos.csv` y pon tus gastos reales.
3. Abre la carpeta como proyecto y corre:

```r
source("analisis.R")
```

La primera vez descarga el INPC a `datos/inpc.csv`. Para actualizarlo cada mes:

```r
source("01_descarga_inpc.R")
```

**Reporte HTML:**
```bash
quarto render reporte/reporte.qmd
```

## Estructura

```
├── analisis.R              # Principal: corre todo en orden
├── 00_config.R             # Paquetes, token, categorías, gastos y pesos
├── 01_descarga_inpc.R      # Descarga el INPC de la API → datos/inpc.csv
├── 02_inflacion_oficial.R  # Inflación anual oficial y su gráfica
├── 03_inflacion_personal.R # Tu inflación ponderada contra la oficial
├── datos/
│   ├── categorias.csv      # Categoría de gasto → id del indicador del INEGI
│   └── gastos_ejemplo.csv  # Gastos ficticios (los reales van en gastos.csv, local)
├── reporte/reporte.qmd     # Reporte en Quarto
├── salidas/                # Gráficas generadas
└── .Renviron.example       # Plantilla para el token (el real no se sube)
```

Igual que en el rastreador de precios, cada módulo empieza con `source("00_config.R")` y depende solo de él.

## Formato de los datos

`datos/gastos.csv`, una fila por categoría con tu gasto mensual promedio en pesos:

```csv
categoria,gasto_mensual
Alimentos y bebidas no alcoholicas,6500
Transporte,3200
```

Las categorías deben escribirse igual que en `datos/categorias.csv` (sin acentos).

### Indicadores del INEGI

`datos/categorias.csv` relaciona cada categoría con su indicador del INPC. Mientras una categoría no tenga
id, se usa el INPC general para ella, así que el análisis corre desde el primer día (pero tu inflación será
igual a la oficial hasta que llenes los ids).

Para encontrar los ids: en la página de la API del INEGI abre el **Constructor de consultas**, busca
"Índice Nacional de Precios al Consumidor" → por objeto del gasto, y copia el número del indicador de cada
categoría.

## Hoja de ruta

- [x] Estructura del proyecto
- [ ] Descargar y graficar la inflación oficial
- [ ] Llenar los indicadores de cada categoría y calcular la inflación personal
- [ ] Reporte en Quarto
- [ ] Publicar el reporte con GitHub Pages
- [ ] Actualizar el reporte cada mes con GitHub Actions
- [ ] Agregar el tipo de cambio de Banxico (API SIE)

## Licencia

[MIT](LICENSE)
