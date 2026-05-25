
#import "../mathpaper.typ": *


#problem(points: 5)[
  A graph of the function $f$ is shown to the right. Which of the following is/are true?

  

  #side-figure(image("calc_graph_lim_deriv_mc/polynomial_graph.png", width: 100%), position: right, width: 40%)[
    #parts-grid(numbering: "I.", columns: 1, answer-space: false, indent: 3em, fixed-answer-space: 1.5em,
      (
      [$display( lim_(h -> 0) (f(2+h)-f(2))/h = f'(5))$],
      [$display((f(5)-f(2))/(5-2) = -2/3 )$],
      [$f''(2) < f''(5)$)]
      )
    )
  ]

  #parts-grid(numbering: "A)", answer-space: true, columns: 5, 
  (
    [*I.* and *II.* only],
    [*I.* and *III.* only],
    [*II.* and *III.* only],
    [*I.*, *II.*, and *III.*],
    [None]
  
  )
  )

  
]
