"""Regression tests for the historical baseline's observable tree output."""
import ast
import json
from pathlib import Path
import subprocess
import sys

import pydot
import pytest

ROOT = Path(__file__).resolve().parents[2]
BASELINE = ROOT / "src/baseline/baseline.py"
COUNTER = ROOT / "scripts/count_dot_nodes.py"


def run(*args):
    return subprocess.run([sys.executable, *map(str, args)], capture_output=True, text=True, timeout=20)


def marking(name):
    return ast.literal_eval(name.strip('"'))


@pytest.mark.parametrize(
    "net,expected_nodes,expected_edges",
    [
        ({"M0": [1, 0, 0], "I_minus": [[1, 0, 0], [0, 1, 0], [0, 0, 1]],
          "I_plus": [[0, 0, 1], [1, 0, 0], [0, 1, 0]]},
         {(1, 0, 0), (0, 1, 0), (0, 0, 1)},
         {((1, 0, 0), (0, 1, 0)), ((0, 1, 0), (0, 0, 1))}),
        ({"M0": [1], "I_minus": [[1]], "I_plus": [[2]]},
         {(1,), (-1,)}, {((1,), (-1,))}),
    ],
)
def test_baseline_retains_discovery_tree(tmp_path, net, expected_nodes, expected_edges):
    input_path = tmp_path / "net.json"
    output_path = tmp_path / "tree.dot"
    input_path.write_text(json.dumps(net))
    result = run(BASELINE, input_path, output_path)
    assert result.returncode == 0, result.stderr
    graph = pydot.graph_from_dot_file(str(output_path))[0]
    nodes = {marking(node.get_name()) for node in graph.get_nodes() if node.get("label") is not None}
    edges = {(marking(edge.get_source()), marking(edge.get_destination())) for edge in graph.get_edges()}
    assert nodes == expected_nodes
    assert edges == expected_edges
    count = run(COUNTER, output_path)
    assert count.returncode == 0, count.stderr
    assert int(count.stdout) == len(expected_nodes)


def test_counter_rejects_empty_or_missing_dot(tmp_path):
    empty = tmp_path / "empty.dot"
    empty.write_text("digraph G {}\n")
    assert run(COUNTER, empty).returncode != 0
    assert run(COUNTER, tmp_path / "missing.dot").returncode != 0
