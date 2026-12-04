# ¿Mi inflación es igual a la oficial?

[![Publicar reporte](https://github.com/professionalsarmientojose96-hub/inflacion_personal/actions/workflows/publicar-reporte.yml/badge.svg)](https://github.com/professionalsarmientojose96-hub/inflacion_personal/actions/workflows/publicar-reporte.yml)

**📊 [Ver el reporte](https://professionalsarmientojose96-hub.github.io/inflacion_personal/)** · se actualiza solo cada mes con datos del INEGI.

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

- Un **token gratis** de la [API de indicadores del INEGI](https://www.inegi.org.mx/servicios/api-indicadores/)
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

### Reporte publicado

El workflow `.github/workflows/publicar-reporte.yml` genera el reporte en GitHub Actions y lo publica en
GitHub Pages cada vez que se sube un cambio a `main` y el día 12 de cada mes. Como `datos/gastos.csv` no está
en el repositorio, **la versión publicada usa los gastos de ejemplo**; tu reporte con gastos reales se genera
solo en tu computadora.

Para activarlo en tu copia del repositorio:

1. **Settings → Secrets and variables → Actions → New repository secret**: `INEGI_TOKEN` con tu token.
2. **Settings → Pages → Source**: *GitHub Actions*.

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
├── reporte/
│   ├── reporte.qmd         # Reporte en Quarto
│   └── estilos.scss        # Estilos del reporte
├── .github/workflows/      # Publica el reporte en GitHub Pages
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

`datos/categorias.csv` relaciona cada categoría de gasto con un indicador del INPC.

La API del INEGI (Banco de Información Económica, INPC con canasta 2024) **no publica el índice por objeto
del gasto**; solo el índice general y sus cuatro componentes. Por eso cada categoría usa el componente más
parecido (columna `componente_inpc`):

| id | Componente | Qué incluye (aprox.) | Categorías que lo usan |
|---|---|---|---|
| 910392 | Índice general | Toda la canasta | (referencia) |
| 910394 | Mercancías (subyacente) | Alimentos procesados, ropa, muebles, artículos personales | Bebidas y tabaco, ropa, muebles, cuidado personal |
| 910395 | Servicios (subyacente) | Renta, restaurantes, educación, salud, telecomunicaciones | Vivienda, salud, comunicaciones, recreación, educación, restaurantes |
| 910397 | Agropecuarios | Frutas, verduras, carne, huevo | Alimentos |
| 910398 | Energéticos y tarifas del gobierno | Gasolina, gas, luz, agua, transporte público | Luz/gas/agua, gasolina y transporte |

Es una aproximación: por ejemplo, la comida procesada está en Mercancías y no en Agropecuarios. Si una
categoría se deja sin id, usa el INPC general.

Los ids se buscan en el [Constructor de consultas](https://www.inegi.org.mx/app/querybuilder2/default.html):
Banco de Información Económica (BIE) → Indicadores económicos de coyuntura → Índices de precios → INPC …
Actualización de Canasta y Ponderadores 2024 → Mensual → Índice.

## Hoja de ruta

- [x] Estructura del proyecto
- [x] Descargar y graficar la inflación oficial
- [x] Calcular la inflación personal con los componentes del INPC
- [x] Reporte en Quarto
- [x] Publicar el reporte con GitHub Pages
- [x] Actualizar el reporte cada mes con GitHub Actions
- [ ] Agregar el tipo de cambio de Banxico (API SIE)

## Licencia

[MIT](LICENSE)
