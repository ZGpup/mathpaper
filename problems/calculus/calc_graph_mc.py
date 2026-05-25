from pathlib import Path

from mathpaper.figures.graphs import FunctionGraph

HERE = Path(__file__).parent / Path(__file__).stem

CHOICES = [
    dict(label="a", func=lambda x: x**2,                      x_range=[0, 3], y_range=[0, 9]),
    dict(label="b", func=lambda x: (x - 3)**2,                x_range=[0, 3], y_range=[0, 9]),
    dict(label="c", func=lambda x: (1/2)*(1.3*x - 2)**3 + 5,  x_range=[0, 3], y_range=[0, 9]),
    dict(label="d", func=lambda x: -x**2 + 9,                 x_range=[0, 3], y_range=[0, 9]),
    dict(label="e", func=lambda x: -(x - 3)**2 + 9,           x_range=[0, 3], y_range=[0, 9]),
]

for choice in CHOICES:
    dest = HERE / f"graph_{choice['label']}.png"
    FunctionGraph(
        func=choice["func"],
        x_range=choice["x_range"],
        y_range=choice["y_range"],
        filename=dest.name,
        grid_stroke_width=1
    ).render_to(dest)
    print(f"Saved: {dest}")
