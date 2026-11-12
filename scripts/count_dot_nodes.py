#!/usr/bin/env python3
"""Count explicitly labelled nodes in a baseline DOT, not labelled edges."""
import sys

import pydot


def main(path):
    graphs = pydot.graph_from_dot_file(path)
    if not graphs or len(graphs) != 1:
        raise ValueError("se esperaba un único grafo DOT")
    nodes = [node for node in graphs[0].get_nodes() if node.get("label") is not None]
    if not nodes:
        raise ValueError("el DOT no contiene nodos con etiqueta")
    print(len(nodes))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Uso: python scripts/count_dot_nodes.py archivo.dot")
    try:
        main(sys.argv[1])
    except (OSError, ValueError, TypeError) as exc:
        raise SystemExit(f"No se pudo contar el DOT: {exc}") from exc
