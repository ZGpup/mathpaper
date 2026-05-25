// Triangle related-rates problem.
//
// Run triangle_rate_001.py once to render triangle_diagram.png next to this file.

#import "../mathpaper.typ": *

#problem(points: 10)[
  The area of a triangle with sides $a$ and $b$ and included angle $theta$
  is $A = 1/2 a b sin(theta)$.

  #side-figure(image("triangle_diagram.png", width: 100%), position: right, width: 35%)[
    + If $a = 2$, $b = 3$, and $theta$ is increasing at
      $(d theta) / (d t) = 0.2$ rad\/s, find a formula for
      $(d A) / (d t)$ in terms of $theta$.

      #answer-space(1.6in)

    + Find the rate at which the area is changing when $theta = pi\/3$.

      #answer-space(1.6in)
  ]
]
