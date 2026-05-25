
#import "../../problems/mathpaper.typ": *

#problem(points: 5)[
  Let $f$ be a function which is continuous on the closed interval $[2,4]$ with $f(2) = 10$ and $f(4) = 20$. Which of the following is guaranteed to be true by the Intermediate Value Theorem? 

  #parts-grid(numbering: "A.", columns: 1, answer-space: false, indent: 2em, fixed-answer-space: 0em, (
    [$f(x) = 13$ has at least one solution for some $x$ in the interval $(2,4)$.],
    [$f(3) = 15$.],
    [$f$ has a local maximum at some point in the interval $(2,4)$.],
    [$f'(x) = 5$ has at least one solution for some $x$ in the interval $(2,4)$.],
    [$f'(x) > 0$ for all $x$ in the interval $(2,4)$.],
  )
  )  
]

