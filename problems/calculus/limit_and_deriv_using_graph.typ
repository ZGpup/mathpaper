#import "../mathpaper.typ": *

#problem(points: 12)[
  The graph of $f$ is shown at right.

  #side-figure(
    image("limit_and_deriv_using_graph/piecewise_graph.png", width: 100%),
    position: right,
    width: 40%,
  )[
    #parts-grid(
      columns: 1,
      answer-space: false,
      numbering: "a.",
      (
        [Evaluate $display(lim_(h -> 0) (f(2+h) - f(2)) / h)$. #v(1.3in)],
        [Find $display(lim_(x -> 1^-) x^2 / (f(x) - 3))$. #v(1.3in)],
        [Find the equation of the tangent line to $h(x) = (f(x))^3$ at $x = 1$. #v(1.4in)],
        [Find all values of $x$ with $0 < x < 7$ at which $y = f(f(x))$ is not differentiable. Briefly justify. #v(1.5in)],
      )
    )
  ]
]
