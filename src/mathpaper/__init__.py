"""mathpaper — Typst math problem authoring with Manim figures."""

__version__ = "0.2.0"

from mathpaper.figures.manim import ManimFigure
from mathpaper.figures.geometry import TriangleDiagram, LadderDiagram

__all__ = [
    "ManimFigure",
    "TriangleDiagram",
    "LadderDiagram",
]
