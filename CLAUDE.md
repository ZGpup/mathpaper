# CLAUDE.md

## Project overview

This project is a math problem library and figure-rendering tool. Problems are
hand-authored Typst documents (`.typ` files) that can be `#include`d into any
test or worksheet. Python is used only for rendering Manim figures to PNG files
that live next to the `.typ` file.

The core idea:

```text
Hand-authored .typ file      (problem layout, math, spacing)
       +
Optional .py render script   (runs Manim, saves PNG next to .typ)
       +
Committed .png assets        (permanent, no re-render needed)
       ↓
#include in any test .typ → typst compile → PDF
```

## Authoring a problem

Every problem is a `.typ` file (with an optional `.py` for figures):

```text
problems/
  mathpaper.typ           # symlink to lib.typ — shared helpers
  algebra/
    alg_linear_solve_001.typ
    alg_cubic_analysis_001.typ
  calculus/
    triangle_rate_001.typ
    triangle_rate_001.py  # run once to render triangle_diagram.png
    triangle_diagram.png  # committed to git
```

### The .typ file

```typst
#import "../mathpaper.typ": *
#show: mathpaper-page

#problem(points: 10)[
  The area of a triangle with sides $a$ and $b$ and included angle $theta$
  is $A = 1/2 a b sin(theta)$.

  #side-figure(image("triangle_diagram.png", width: 100%), position: right, width: 35%)[
    + If $a = 2$ and $theta$ increases at $0.2$ rad/s, find $(d A)/(d t)$.
      #answer-space(1.6in)
    + Find the rate when $theta = pi\/3$.
      #answer-space(1.6in)
  ]
]
```

### Building a test

Create a `.typ` file anywhere, `#include` the problems you want, and compile:

```typst
// my_test.typ
#set page(paper: "us-letter", margin: 1in)
#set text(font: "New Computer Modern", size: 11pt)

= Calculus Quiz

#include "../mathpaper/problems/calculus/triangle_rate_001.typ"
#include "../mathpaper/problems/calculus/calc_deriv_poly_001.typ"
```

```bash
typst compile my_test.typ
# or with --root if you want cleaner import paths:
typst compile my_test.typ --root ~/Projects/Personal/mathpaper
```

Typst resolves image paths relative to each included file's location, so
PNGs always find their siblings regardless of where the test lives.

### Rendering a Manim figure

```bash
conda activate mathpaper-dev
python problems/calculus/triangle_rate_001.py
# → saves triangle_diagram.png next to the .typ
```

Then commit the PNG. Re-run only when the diagram parameters change.

## lib.typ helpers

Located at `src/mathpaper/templates/typst/lib.typ`, symlinked from `problems/mathpaper.typ`.

- `#problem(points: N)[...]` — numbered problem block (auto-counter)
- `#answer-space(height)` — vertical space for student work
- `#parts-grid(columns: 2, (...))` — labeled multi-column parts
- `#side-figure(image(...), position: right, width: 35%)[...]` — figure beside content
- `#math-from-str(s)` — evaluate a Typst math string (for dynamic content)

## ManimFigure API

```python
from mathpaper.figures.geometry import TriangleDiagram, LadderDiagram
from mathpaper.figures.manim import ManimFigure

# Built-in figure classes:
TriangleDiagram(a=4, b=5, a_label=r"a = 4", b_label=r"b = 5").render_to("triangle.png")
LadderDiagram(x=6, ladder_len=10).render_to("ladder.png")

# Custom figure:
class MyFigure(ManimFigure):
    def __init__(self, param):
        class _Scene(Scene):
            def construct(self):
                ...  # param accessible via closure
        super().__init__(_Scene, "my_figure.png")

MyFigure(param=42).render_to(Path(__file__).parent / "my_figure.png")
```

## Package structure

```text
src/
  mathpaper/
    __init__.py
    figures/
      __init__.py
      manim.py        # ManimFigure base class
      geometry.py     # TriangleDiagram, LadderDiagram
    templates/
      typst/
        lib.typ       # Typst helpers (symlinked as problems/mathpaper.typ)

problems/
  mathpaper.typ       # symlink → src/mathpaper/templates/typst/lib.typ
  algebra/            # .typ problem files
  calculus/           # .typ problem files + .py render scripts + .png assets
```

## Development environment

All Python work must be done inside the `mathpaper-dev` conda environment:

```bash
conda activate mathpaper-dev
python problems/calculus/triangle_rate_001.py
```

The package is installed in editable mode (`pip install -e .`).

## Dependencies

- `numpy` — figure geometry calculations
- `manim` + `pillow` — figure rendering (optional, install with `pip install -e ".[manim]"`)
- `typst` — must be installed separately and available on `PATH`
