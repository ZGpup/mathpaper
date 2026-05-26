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
    """Cartesian graph of one or more functions on clean axes.

    Args:
        func:              Callable f(x) -> y, or a list of callables to plot.
        x_range:           [x_min, x_max] for the axes and plot domain.
        y_range:           [y_min, y_max] for the axes.
        x_step:            Axis tick interval along x (default 1).
        y_step:            Axis tick interval along y (default 1).
        x_length:          Axis length in Manim units (default 5).
        y_length:          Axis length in Manim units (default 5).
        color:             Manim color (or list of colors, one per function).
                           Defaults to RED for any entry that is None.
        stroke_width:      Stroke width (or list, one per function; default 8).
        axis_stroke_width: Stroke width of the axes (default 4).
        include_numbers:   Show tick-mark numbers (default False).
        grid_lines:        Draw grid lines at each tick (default False).
        grid_color:        Color for grid lines (default BLACK).
        grid_stroke_width: Stroke width of grid lines (default 1.0).
        end_arrows:        Add arrowheads at curve ends that reach the axis
                           boundary, indicating the function continues (default False).
        arrow_tip_length:  Size of the end arrowheads in Manim units (default 0.2).
        clip_to_y_range:   Stop drawing curves when they exit y_range instead
                           of letting them overflow the axes (default False).
        labeled_points:    List of (x, y) tuples to mark with a filled dot and
                           coordinate label (default None).
        dot_radius:        Radius of labeled-point dots in Manim units (default 0.08).
        extra_mobs_fn:     Optional callable(axes) -> list[Mobject] for injecting
                           custom Manim objects (arcs, labels, etc.) into the scene.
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
        stroke_width=8,
        axis_stroke_width: float = 4.0,
        include_numbers: bool = False,
        grid_lines: bool = False,
        grid_color=None,
        grid_stroke_width: float = 1.0,
        end_arrows: bool = False,
        arrow_tip_length: float = 0.2,
        clip_to_y_range: bool = False,
        labeled_points: list[tuple] | None = None,
        dot_radius: float = 0.08,
        extra_mobs_fn=None,
        filename: str = "function_graph.png",
    ):
        from manim import Scene, Axes, RED

        # Normalize func and color/stroke_width to parallel lists.
        _funcs = func if isinstance(func, list) else [func]
        _n = len(_funcs)

        if isinstance(color, list):
            _colors = [(c if c is not None else RED) for c in color]
            while len(_colors) < _n:
                _colors.append(RED)
        else:
            _colors = [(color if color is not None else RED)] * _n

        if isinstance(stroke_width, list):
            _stroke_widths = list(stroke_width)
            while len(_stroke_widths) < _n:
                _stroke_widths.append(8)
        else:
            _stroke_widths = [stroke_width] * _n

        _x_range = x_range
        _y_range = y_range
        _labeled_points = labeled_points or []
        _dot_radius = dot_radius
        _extra_mobs_fn = extra_mobs_fn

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

                graphs = []
                for fn, col, sw in zip(_funcs, _colors, _stroke_widths):
                    if clip_to_y_range:
                        xs = np.linspace(_x_range[0], _x_range[1], 2000)
                        ys = np.array([float(fn(xi)) for xi in xs])
                        valid = np.isfinite(ys) & (ys >= _y_range[0]) & (ys <= _y_range[1])
                        plot_x_range = [float(xs[valid][0]), float(xs[valid][-1])] if valid.any() else _x_range
                        g = axes.plot(fn, x_range=plot_x_range, color=col, stroke_width=sw)
                    else:
                        g = axes.plot(fn, color=col, stroke_width=sw)
                    graphs.append(g)

                tips = []
                if end_arrows:
                    for g, col in zip(graphs, _colors):
                        for at_start in (True, False):
                            t = _arrow_tip(g, at_start, arrow_tip_length, col)
                            if t is not None:
                                tips.append(t)

                extra_mobs = list(_extra_mobs_fn(axes)) if _extra_mobs_fn is not None else []

                point_mobs = []
                for (px, py) in _labeled_points:
                    from manim import Dot, MathTex, RIGHT, UP
                    pt = axes.coords_to_point(px, py)
                    dot = Dot(point=pt, radius=_dot_radius, color=BLACK)

                    def _fmt(v):
                        return str(int(v)) if v == int(v) else f"{v:g}"

                    label = MathTex(
                        rf"({_fmt(px)},\, {_fmt(py)})",
                        color=BLACK,
                        font_size=24,
                    )
                    label.next_to(dot, UP * 0.6 + RIGHT * 0.6, buff=0.1)
                    point_mobs.extend([dot, label])

                self.add(*grid_mobs, axes, *graphs, *tips, *extra_mobs, *point_mobs)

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
