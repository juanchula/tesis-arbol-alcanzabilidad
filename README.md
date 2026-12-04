# V2 — tesis-arbol-alcanzabilidad

[![Python](https://img.shields.io/badge/python-3.13%2B-blue)](#requisitos)
[![Poetry](https://img.shields.io/badge/build-poetry%20install-blueviolet)](#instalación)

Segunda versión del algoritmo. Migra el trabajo a Python, agrega parsing
PNML/JSON, una baseline secuencial y una implementación paralela inicial
con extracción de matrices por subred (`extract_subnet_matrices`).

## Relación con las otras versiones

- **V1** — `JP2620/ThesisPetrinet` — prototipo Python, división por plazas I/O.
- **V2** (este repo) — Python con parsing PNML/JSON y paralelismo inicial.
- **V3** — `juanchula/reachability-tree` — Java con `OptimizedSubnetDivider`.
- **V4** — `juanchula/reachability-tree-algo` — versión final (Java v10 + C).
- **Informe LaTeX** — `juanchula/tesis-latex` — documento final.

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

En la ejecución local del 12-11-2026 pasaron 11 pruebas. Entre ellas, las
pruebas de CLI comprueban un ciclo acotado, una red mínima con ω y el conteo
de nodos en DOT. No implican que todos los casos con ω estén validados.

### Plataformas verificadas

| Sistema | Python | Qué se comprobó |
|---|---|---|
| macOS (Apple M4), 12-11-2026 | 3.14 | `poetry install --no-root` y `poetry run pytest -q`: 11 pruebas pasan |
| Debian 13 (contenedor arm64), 4-12-2026 | 3.13.5 | Clon limpio, Poetry instalado con `pip` dentro de un `venv`, `poetry install --no-root` y `poetry run pytest -q src/test/`: 11 pruebas pasan |

En Debian hace falta `python3-venv` (`sudo apt install python3-venv python3-pip`). La prueba de Debian está documentada
en el repositorio de la tesis, `overleaf/docs/evidence/demo-debian-20261204`.

## Uso

### Algoritmo baseline

```bash
poetry run python src/baseline/baseline.py data/nets/net_1.json data/tmp/our_graph_net_1.dot
```

### Pipeline con TINA/Graphviz (histórico)

El `justfile` conserva el flujo original, pero no es el camino verificado de
esta guía. Las recetas de TINA requieren un ejecutable en `src/tina` y un PNML
de la red. TINA no viene en el repositorio: descárguela de
<https://projects.laas.fr/tina/> y copie el ejecutable `tina` de su sistema a
`src/tina` (está en `.gitignore`). Además, `net_1.pnml` no está en `data/nets/`.
`just our_process` convierte PNML y puede sobrescribir el JSON de la red;
no lo ejecute sobre archivos que desee conservar sin antes revisar la receta.
`just clean_tmp` elimina archivos y tampoco es necesario para esta guía.

### Script reproducible para revisión

```bash
./scripts/run_reproducible.sh
```

Ejecute desde la raíz del repositorio. El script invoca `poetry install --no-root`
antes de ejecutar; puede necesitar acceso a las dependencias. Genera en
`benchmark_results/<timestamp>/`:

- `summary.md` — resumen de estado, duración y archivos generados.
- DOT del algoritmo propio.
- Log de tests.
- Log opcional de TINA si el binario y el PNML existen; la salida **no se
  compara automáticamente** con V2. Si se intenta ejecutar TINA y falla, el
  resumen conserva el código de error y el script termina con código distinto
  de cero. Si falta el binario o el PNML, se informa que se omitió.

Opciones:

```bash
./scripts/run_reproducible.sh --net net_1 --output benchmark_results/jurado-01
./scripts/run_reproducible.sh --skip-tests
```

Use un directorio de salida nuevo: el script puede sobrescribir sus logs. Con
`net_1` en la ejecución local se obtuvieron **11 nodos y 10 enlaces** en el
DOT; el resumen cuenta solo los nodos, no las etiquetas de las aristas. El
tiempo de una ejecución aislada no constituye un benchmark.

## Alcances y límites

- El DOT guarda enlaces que descubren un marcado nuevo; no contiene todos los
  disparos hacia marcados ya visitados. Por ejemplo, en un ciclo de tres
  marcados conserva dos enlaces, no el arco de vuelta.
- En esta implementación `update_marking` compara con marcados conocidos
  globalmente, no solo con ancestros del camino. El caso mínimo con ω pasa la
  prueba, pero eso no demuestra que el tratamiento sea correcto para todas las
  redes ni equivale a una validación formal de Karp–Miller.
- Las comparaciones con TINA o PIPE requieren entradas equivalentes y verificar
  los resultados observados; el conteo de nodos por sí solo no prueba igualdad.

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
│   └── test/                       # motor, parser y pruebas de CLI
├── scripts/
│   └── run_reproducible.sh         # Flujo agregado de reproducibilidad
│       count_dot_nodes.py          # Cuenta nodos etiquetados, sin arcos
├── docs/
│   ├── internals/                  # Análisis y notas internas
│   └── evidence/                   # Evidencia cruda de campañas
└── benchmark_results/              # Salidas de run_reproducible.sh (gitignored)
```

## Documentación adicional

- [`docs/internals/ANALISIS_V2.md`](docs/internals/ANALISIS_V2.md) — análisis
  técnico del V2. No canónico; ver la tesis para la narrativa definitiva.

## Estado del proyecto

V2 es histórico y sus ejemplos locales se pueden volver a ejecutar. Se mantiene porque:

- `src/baseline/baseline.py` se usa como baseline metodológico en las
  campañas comparativas.
- La suite `src/test/` prueba casos concretos del motor, parser PNML y CLI; no
  constituye una demostración de corrección general.
- La última campaña S3PR cross-version (junio 2026) está documentada en
  `docs/evidence/`.

## Licencia

MIT (ver [`LICENSE`](LICENSE)), © 2025-2026 Juan Ignacio Fernandez y Juan Pablo Saucedo Añez. Es la misma
licencia de MinConVec, de Gabriel Valenzuela.

Desarrollado como parte del Proyecto Integrador de Ingeniería en Computación de la Facultad de Ciencias
Exactas, Físicas y Naturales (FCEFyN), Universidad Nacional de Córdoba.

TINA no forma parte del repositorio ni de esta licencia. Es propiedad del LAAS-CNRS y su licencia permite instalarla
y usarla, no redistribuirla. Por eso el 4-12-2026 se quitó el binario Linux x86-64 que estaba en `src/tina`.
