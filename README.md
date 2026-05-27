# V2 - tesis-arbol-alcanzabilidad

Segunda versión del algoritmo de árbol de alcanzabilidad. Migra el trabajo a Python, agrega parsing PNML/JSON, una baseline secuencial y una implementación paralela inicial con extracción de matrices por subred (`extract_subnet_matrices`).

## Requisitos

- Python compatible con el proyecto (`pyproject.toml` declara Python 3.13).
- Poetry.
- Graphviz (`dot`) para exportar SVG si se usa el `justfile`.
- Opcional: `just` para ejecutar recetas históricas.

Instalación:

```bash
poetry install --no-root
```

## Tests

```bash
poetry run pytest -q
```

## Ejecutar algoritmo baseline

```bash
poetry run python src/baseline/baseline.py data/nets/net_1.json data/tmp/our_graph_net_1.dot
```

## Pipeline con TINA/Graphviz (histórico)

El `justfile` documenta el flujo original:

```bash
just tina_process net_1
just our_process net_1
just compare_pipelines net_1
```

`src/tina` debe existir y ser ejecutable para las recetas con TINA.

## Script reproducible agregado

```bash
./scripts/run_reproducible.sh
```

Genera:

- `benchmark_results/<timestamp>/summary.md`.
- DOT del algoritmo propio.
- Log de tests.
- Log opcional de TINA si hay binario disponible.

Opciones:

```bash
./scripts/run_reproducible.sh --net net_1 --output /tmp/v2_run
./scripts/run_reproducible.sh --skip-tests
```

## Relación con el informe

V2 se usa como evidencia de transición entre el prototipo V1 y las versiones Java/C posteriores. No es el baseline final contra TINA: su valor principal es mostrar la migración a estructuras de datos más limpias, parsing reproducible y primeros intentos de paralelismo.
