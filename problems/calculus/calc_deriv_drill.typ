// Five-part differentiation drill: log rules, log base-b, arcsin, chain rule, quotient with arccos.

#import "../mathpaper.typ": *

#problem(points: 20)[
  Differentiate each of the following. These derivative rules were derived
  using implicit differentiation. You do not need to simplify your answers.

  #parts-grid(numbering: "a.", columns: 2, (
    [$y = ln((x^2+1)/sqrt(3x-2))$. Find $y'$.],
    [$y = log_5(x^3 sin(x))$. Find $y'$.],
    [$y = e^(arcsin(x))$. Find $y'$.],
    [$y = (((x^2+1)^3 sqrt(x-4))/(2x-1)^5)^7$. Find $y'$.],
    [$y = x^3/(3 arccos(x))$. Find $y'$.], 
  ))
]
