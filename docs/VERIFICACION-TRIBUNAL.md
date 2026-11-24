# Verificación ejecutada — V2 (2026-11-24)

Máquina: macOS (Apple Silicon). Entorno: Python 3.14 vía `uv python find 3.14`,
Poetry con `poetry env use`, pytest 8.3.5.

## Suite pytest (real, ejecutada)

```bash
cd "V2 - tesis-arbol-alcanzabilidad"
poetry env use "$(uv python find 3.14)"
poetry install --no-root
poetry run pytest src/test/ -v
```

Salida literal:

```
src/test/test_baseline_cli.py::test_baseline_retains_discovery_tree[net1-...] PASSED
src/test/test_baseline_cli.py::test_baseline_retains_discovery_tree[net2-...] PASSED
src/test/test_baseline_cli.py::test_counter_rejects_empty_or_missing_dot PASSED
src/test/test_engine.py::test_fire_transition PASSED
src/test/test_engine.py::test_fire_transition_with_omega PASSED
src/test/test_engine.py::test_get_enabled_transitions_multiple PASSED
src/test/test_engine.py::test_get_enabled_transitions_single PASSED
src/test/test_engine.py::test_get_enabled_transitions_omega PASSED
src/test/test_engine.py::test_update_marking_with_omegas PASSED
src/test/test_engine.py::test_update_marking_without_omegas PASSED
src/test/test_parse_input.py::test_parse_input PASSED
======================== 11 passed, 1 warning in 1.15s =========================
```

Cobertura real: disparo y habilitación de transiciones con la matriz de
incidencia (incluido el centinela -1 de ω), `update_marking` con y sin ω,
parsing de JSON de entrada, y la CLI baseline de punta a punta (corre
`src/baseline/baseline.py` sobre una red temporaria, parsea el DOT con pydot y
verifica nodos y arcos exactos; además verifica el contador sobre DOT y el
rechazo de DOT vacío o inexistente).
