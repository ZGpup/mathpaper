from pathlib import Path

from mathpaper.figures.graphs import PiecewiseGraph

HERE = Path(__file__).parent / Path(__file__).stem
dest = HERE

PiecewiseGraph(
    pieces=[
        (lambda x: 2 * x + 1,      [0, 3]),
        (lambda x: -4/3 * x + 11,  [3, 7]),
    ],
    x_range=[0, 7],
    y_range=[0, 8],
    x_step=1,
    y_step=1,
    include_numbers=True,
    grid_lines=True,
    end_arrows=True,
    arrow_tip_length=.3
).render_to(dest / "piecewise_graph.png")
print(f"Saved: {dest / 'piecewise_graph.png'}")
