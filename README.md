# V2 — tesis-arbol-alcanzabilidad

[![Python](https://img.shields.io/badge/python-3.13%2B-blue)](#requisitos)
[![Poetry](https://img.shields.io/badge/build-poetry%20install-blueviolet)](#instalación)
[![Tests](https://img.shields.io/badge/tests-8%20passed-success)](#tests)

Segunda versión del algoritmo. Migra el trabajo a Python, agrega parsing
PNML/JSON, una baseline secuencial y una implementación paralela inicial
con extracción de matrices por subred (`extract_subnet_matrices`).

## Relación con el resto de la tesis

- **V1** — `JP2620/ThesisPetrinet` — prototipo Python, división por plazas I/O.
- **V2** (este repo) — Python con parsing PNML/JSON y paralelismo inicial.
- **V3** — `juanchula/reachability-tree` — Java con `OptimizedSubnetDivider`.
- **V4** — `juanchula/reachability-tree-algo` — versión final (Java v10 + C).
- **Tesis LaTeX** — `juanchula/tesis-latex` — documento final.

V2 se usa como evidencia de transición entre el prototipo V1 y las
versiones Java/C posteriores. No es el baseline final contra TINA: su
valor principal es mostrar la migración a estructuras de datos más
limpias, parsing reproducible y primeros intentos de paralelismo.

## Requisitos

- Python 3.13+ (`pyproject.toml`).
- Poetry.
- Graphviz (`dot`) para exportar SVG si se usa el `justfile`.
- Opcional: `just` para ejecutar recetas históricas.

## Instalación

```bash
poetry install --no-root
```

## Tests

```bash
poetry run pytest -q
```

## Uso

### Algoritmo baseline

```bash
poetry run python src/baseline/baseline.py data/nets/net_1.json data/tmp/our_graph_net_1.dot
```

### Pipeline con TINA/Graphviz (histórico)

El `justfile` documenta el flujo original:

```bash
just tina_process net_1
just our_process net_1
just compare_pipelines net_1
```

> `src/tina` debe existir y ser ejecutable para las recetas con TINA.

### Script reproducible para revisión

```bash
./scripts/run_reproducible.sh
```

Genera en `benchmark_results/<timestamp>/`:

- `summary.md` — resumen de estado, duración y archivos generados.
- DOT del algoritmo propio.
- Log de tests.
- Log opcional de TINA si hay binario disponible.

Opciones:

```bash
./scripts/run_reproducible.sh --net net_1 --output /tmp/v2_run
./scripts/run_reproducible.sh --skip-tests
```

## Estructura del repositorio

```
.
├── README.md
├── pyproject.toml
├── poetry.lock
├── justfile                        # Recetas históricas
├── data/
│   ├── nets/                       # Redes de prueba (JSON, PNML, PFLOW)
│   └── tmp/                        # Salidas temporales (gitignored)
├── src/
│   ├── baseline/                   # baseline.py, parallel.py
│   ├── common/                     # petri_net, parsing
│   ├── test/                       # test_engine, test_parse_input
│   └── tina/                       # ejecutable TINA
├── scripts/
│   └── run_reproducible.sh         # Flujo agregado de reproducibilidad
├── docs/
│   ├── internals/                  # Análisis y notas internas
│   └── evidence/                   # Evidencia cruda de campañas
└── benchmark_results/              # Salidas de run_reproducible.sh (gitignored)
```

## Documentación adicional

- [`docs/internals/ANALISIS_V2.md`](docs/internals/ANALISIS_V2.md) — análisis
  técnico del V2. No canónico; ver la tesis para la narrativa definitiva.

## Estado del proyecto

V2 es histórico pero reproducible. Se mantiene porque:

- `src/baseline/baseline.py` se usa como baseline metodológico en las
  campañas comparativas.
- La suite `src/test/` valida el motor y el parser PNML.
- La última campaña S3PR cross-version (junio 2026) está documentada en
  `docs/evidence/`.
