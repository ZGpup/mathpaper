"""Function-graph figures for math problems, backed by ManimCE."""
from __future__ import annotations

from mathpaper.figures.manim import ManimFigure


def _arrow_tip(graph, at_start: bool, tip_length: float, color):
    """Return a filled-triangle arrowhead aligned to a plotted curve's endpoint."""
    import numpy as np
    from manim import Polygon

    pts = graph.get_points()
    if len(pts) < 4:
        return None

    if at_start:
        base_pos = pts[0]
        raw = pts[0] - pts[1]        # tangent pointing outward at start
    else:
        base_pos = pts[-1]
        raw = pts[-1] - pts[-2]      # tangent pointing outward at end

    norm = float(np.linalg.norm(raw))
    if norm < 1e-10:
        return None
    direction = raw / norm
    perp = np.array([-direction[1], direction[0], 0.0])

    # Base sits at the curve endpoint; pointed tip extends outward beyond it.
    tip_point = base_pos + direction * tip_length
    return Polygon(
        tip_point,
        base_pos + perp * (tip_length * 0.45),
        base_pos - perp * (tip_length * 0.45),
        fill_color=color,
        fill_opacity=1.0,
        stroke_width=0,
    )


class FunctionGraph(ManimFigure):
    """Single-function Cartesian graph on clean axes.

    Args:
        func:              Callable f(x) -> y to plot.
        x_range:           [x_min, x_max] for the axes and plot domain.
        y_range:           [y_min, y_max] for the axes.
        x_step:            Axis tick interval along x (default 1).
        y_step:            Axis tick interval along y (default 1).
        x_length:          Axis length in Manim units (default 5).
        y_length:          Axis length in Manim units (default 5).
        color:             Manim color for the curve (default RED).
        stroke_width:      Stroke width of the curve (default 8).
        axis_stroke_width: Stroke width of the axes (default 4).
        include_numbers:   Show tick-mark numbers (default False).
        grid_lines:        Draw grid lines at each tick (default False).
        grid_color:        Color for grid lines (default BLACK).
        grid_stroke_width: Stroke width of grid lines (default 1.0).
        end_arrows:        Add arrowheads at curve ends that reach the axis
                           boundary, indicating the function continues (default False).
        arrow_tip_length:  Size of the end arrowheads in Manim units (default 0.2).
        clip_to_y_range:   Stop drawing the curve when it exits the y_range instead
                           of letting it overflow the axes (default False).
        filename:          Output PNG filename (default "function_graph.png").
    """

    def __init__(
        self,
        func,
        x_range: list[float],
        y_range: list[float],
        x_step: float = 1,
        y_step: float = 1,
        x_length: float = 5,
        y_length: float = 5,
        color=None,
        stroke_width: float = 8,
        axis_stroke_width: float = 4.0,
        include_numbers: bool = False,
        grid_lines: bool = False,
        grid_color=None,
        grid_stroke_width: float = 1.0,
        end_arrows: bool = False,
        arrow_tip_length: float = 0.2,
        clip_to_y_range: bool = False,
        filename: str = "function_graph.png",
    ):
        from manim import Scene, Axes, RED

        _func = func
        _x_range = x_range
        _y_range = y_range
        _color = color if color is not None else RED

        class _Scene(Scene):
            def construct(self):
                import numpy as np
                from manim import BLACK, Line

                axes = Axes(
                    x_range=[_x_range[0], _x_range[1], x_step],
                    y_range=[_y_range[0], _y_range[1], y_step],
                    x_length=x_length,
                    y_length=y_length,
                    axis_config={
                        "color": BLACK,
                        "stroke_width": axis_stroke_width,
                        "include_ticks": True,
                        "tick_size": 0.08,
                        "include_tip": True,
                        "tip_width": 0.15,
                        "tip_height": 0.15,
                        "include_numbers": include_numbers,
                    },
                )
                axes.get_x_axis().set_color(BLACK)
                axes.get_y_axis().set_color(BLACK)

                _gc = grid_color if grid_color is not None else BLACK
                grid_mobs = []
                if grid_lines:
                    x_ticks = np.arange(_x_range[0], _x_range[1] + x_step * 0.5, x_step)
                    y_ticks = np.arange(_y_range[0], _y_range[1] + y_step * 0.5, y_step)
                    for xi in x_ticks:
                        p1 = axes.coords_to_point(xi, _y_range[0])
                        p2 = axes.coords_to_point(xi, _y_range[1])
                        grid_mobs.append(Line(p1, p2, color=_gc, stroke_width=grid_stroke_width))
                    for yi in y_ticks:
                        p1 = axes.coords_to_point(_x_range[0], yi)
                        p2 = axes.coords_to_point(_x_range[1], yi)
                        grid_mobs.append(Line(p1, p2, color=_gc, stroke_width=grid_stroke_width))

                if clip_to_y_range:
                    xs = np.linspace(_x_range[0], _x_range[1], 2000)
                    ys = np.array([float(_func(xi)) for xi in xs])
                    valid = np.isfinite(ys) & (ys >= _y_range[0]) & (ys <= _y_range[1])
                    plot_x_range = [float(xs[valid][0]), float(xs[valid][-1])] if valid.any() else _x_range
                    graph = axes.plot(_func, x_range=plot_x_range, color=_color, stroke_width=stroke_width)
                else:
                    graph = axes.plot(_func, color=_color, stroke_width=stroke_width)
                tips = []
                if end_arrows:
                    # Single curve always spans the full x_range, so both ends get arrows.
                    for at_start in (True, False):
                        t = _arrow_tip(graph, at_start, arrow_tip_length, _color)
                        if t is not None:
                            tips.append(t)
                self.add(*grid_mobs, axes, graph, *tips)

        super().__init__(_Scene, filename)


class PiecewiseGraph(ManimFigure):
    """Multi-piece function graph with optional open/closed discontinuity dots.

    Args:
        pieces:            List of (func, [x_min, x_max]) pairs, one per piece.
        x_range:           [x_min, x_max] for the axes (can be wider than pieces).
        y_range:           [y_min, y_max] for the axes.
        open_dots:         List of (x, y) points to mark with an open circle.
        closed_dots:       List of (x, y) points to mark with a filled circle.
        x_step:            Axis tick interval along x (default 1).
        y_step:            Axis tick interval along y (default 1).
        x_length:          Axis length in Manim units (default 5).
        y_length:          Axis length in Manim units (default 5).
        color:             Manim color for all curves (default RED).
        stroke_width:      Stroke width of the curves (default 8).
        axis_stroke_width: Stroke width of the axes (default 4).
        dot_radius:        Radius of open/closed dot markers (default 0.12).
        include_numbers:   Show tick-mark numbers (default False).
        grid_lines:        Draw grid lines at each tick (default False).
        grid_color:        Color for grid lines (default BLACK).
        grid_stroke_width: Stroke width of grid lines (default 1.0).
        end_arrows:        Add arrowheads at piece ends that reach the axis
                           boundary, indicating the function continues (default False).
        arrow_tip_length:  Size of the end arrowheads in Manim units (default 0.2).
        filename:          Output PNG filename (default "piecewise_graph.png").

    Example::

        PiecewiseGraph(
            pieces=[
                (lambda x: x + 1,  [-2, 1]),
                (lambda x: -x + 4, [1, 3]),
            ],
            x_range=[-2, 3],
            y_range=[-1, 6],
            open_dots=[(1, 2)],
            closed_dots=[(1, 3)],
        ).render_to(Path("graph.png"))
    """

    def __init__(
        self,
        pieces: list[tuple],
        x_range: list[float],
        y_range: list[float],
        open_dots: list[tuple] | None = None,
        closed_dots: list[tuple] | None = None,
        x_step: float = 1,
        y_step: float = 1,
        x_length: float = 5,
        y_length: float = 5,
        color=None,
        stroke_width: float = 8,
        axis_stroke_width: float = 4.0,
        dot_radius: float = 0.12,
        include_numbers: bool = False,
        grid_lines: bool = False,
        grid_color=None,
        grid_stroke_width: float = 1.0,
        end_arrows: bool = False,
        arrow_tip_length: float = 0.2,
        filename: str = "piecewise_graph.png",
    ):
        from manim import Scene, Axes, RED

        _pieces = pieces
        _open_dots = open_dots or []
        _closed_dots = closed_dots or []
        _color = color if color is not None else RED

        class _Scene(Scene):
            def construct(self):
                import numpy as np
                from manim import BLACK, WHITE, Circle, Dot, Line

                axes = Axes(
                    x_range=[x_range[0], x_range[1], x_step],
                    y_range=[y_range[0], y_range[1], y_step],
                    x_length=x_length,
                    y_length=y_length,
                    axis_config={
                        "color": BLACK,
                        "stroke_width": axis_stroke_width,
                        "include_ticks": True,
                        "tick_size": 0.08,
                        "include_tip": True,
                        "tip_width": 0.15,
                        "tip_height": 0.15,
                        "include_numbers": include_numbers,
                    },
                )
                axes.get_x_axis().set_color(BLACK)
                axes.get_y_axis().set_color(BLACK)

                _gc = grid_color if grid_color is not None else BLACK
                grid_mobs = []
                if grid_lines:
                    x_ticks = np.arange(x_range[0], x_range[1] + x_step * 0.5, x_step)
                    y_ticks = np.arange(y_range[0], y_range[1] + y_step * 0.5, y_step)
                    for xi in x_ticks:
                        p1 = axes.coords_to_point(xi, y_range[0])
                        p2 = axes.coords_to_point(xi, y_range[1])
                        grid_mobs.append(Line(p1, p2, color=_gc, stroke_width=grid_stroke_width))
                    for yi in y_ticks:
                        p1 = axes.coords_to_point(x_range[0], yi)
                        p2 = axes.coords_to_point(x_range[1], yi)
                        grid_mobs.append(Line(p1, p2, color=_gc, stroke_width=grid_stroke_width))

                mobjects = [axes]
                eps = 1e-9
                for func, piece_x_range in _pieces:
                    graph = axes.plot(
                        func,
                        x_range=piece_x_range,
                        color=_color,
                        stroke_width=stroke_width,
                    )
                    mobjects.append(graph)
                    if end_arrows:
                        if abs(piece_x_range[0] - x_range[0]) < eps:
                            t = _arrow_tip(graph, at_start=True, tip_length=arrow_tip_length, color=_color)
                            if t is not None:
                                mobjects.append(t)
                        if abs(piece_x_range[1] - x_range[1]) < eps:
                            t = _arrow_tip(graph, at_start=False, tip_length=arrow_tip_length, color=_color)
                            if t is not None:
                                mobjects.append(t)

                for (x, y) in _open_dots:
                    pt = axes.coords_to_point(x, y)
                    dot = Circle(radius=dot_radius, color=_color, stroke_width=3)
                    dot.set_fill(WHITE, opacity=1)
                    dot.move_to(pt)
                    mobjects.append(dot)

                for (x, y) in _closed_dots:
                    pt = axes.coords_to_point(x, y)
                    dot = Dot(point=pt, radius=dot_radius, color=_color)
                    mobjects.append(dot)

                self.add(*grid_mobs, *mobjects)

        super().__init__(_Scene, filename)
