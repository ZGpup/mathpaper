from pathlib import Path

from mathpaper.figures.graphs import FunctionGraph

HERE = Path(__file__).parent / Path(__file__).stem


def f(x):
    # Cubic with local max at (2, 3) and local min at (5, 1)
    # f'(x) = (4/9)(x-2)(x-5), so critical points at x=2 and x=5
    return (4 / 27) * x**3 - (14 / 9) * x**2 + (40 / 9) * x - 23 / 27


FunctionGraph(
    func=f,
    x_length=7,
    y_length=4,
    x_range=[0, 7],
    y_range=[-1, 5],
    x_step=1,
    y_step=1,
    include_numbers=True,
    grid_lines=True,
    end_arrows=True,
    arrow_tip_length=0.25,
    filename="polynomial_graph.png",
).render_to(HERE / "polynomial_graph.png")
print(f"Saved: {HERE / 'polynomial_graph.png'}")
