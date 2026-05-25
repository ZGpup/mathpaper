"""Render triangle_diagram.png next to this file.

Run once to generate the figure, then commit the PNG alongside the .typ.
Re-run only when you change the diagram parameters.

Usage:
    conda activate mathpaper-dev
    python problems/calculus/triangle_rate_001.py
"""
from pathlib import Path

from mathpaper.figures.geometry import TriangleDiagram

HERE = Path(__file__).parent / Path(__file__).stem

TriangleDiagram(
    a=4, b=5,
    a_label=r"a = 4",
    b_label=r"b = 5",
    theta_label=r"\theta",
).render_to(HERE / "triangle_diagram.png")

print(f"Saved: {HERE / 'triangle_diagram.png'}")
