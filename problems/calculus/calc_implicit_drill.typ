// Four-part implicit differentiation drill: polynomial, folium, log, trig.

#import "../mathpaper.typ": *

#problem(points: 12)[
  For each implicit curve below, find $(d y)/(d x)$.

  #parts-grid(numbering: "a.", columns: 2, (
    [$x^2 + x y + y^2 = 7$],
    [$x^3 + y^3 = 6 x y$],
    [$ln(x y) + x^2 y = 4$],
    [$y sin(x) + x cos(y) = 1$],
  ))
]
