// Polynomial analysis problem — deep recursive parts.

#import "../mathpaper.typ": *

#problem(points: 12)[
  Let $f(x) = (x+3)(x-1)(x-4)$.

  #set enum(numbering: "a.")
  + Find all real zeros of $f$.
    #answer-space(0.8in)

  + Determine the following key features:
    #parts-grid(numbering: "i.", columns: 2, (
      [
        The $y$-intercept.
        #answer-space(0.6in)
      ],
      [
        Where $f(x) > 0$.
        #answer-space(0.6in)
      ],
    ))

  + Describe the end behavior of $f$:
    #set enum(numbering: "i.")
    + As $x -> -infinity$:
      #answer-space(0.5in)
    + As $x -> +infinity$:
      #answer-space(0.5in)
]
