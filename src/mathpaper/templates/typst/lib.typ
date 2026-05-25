// mathpaper Typst helper library
//
// Usage in a problem .typ file (from a subject subdirectory):
//   #import "../mathpaper.typ": *

#let _problem-counter = counter("mp-problem")

#let problem(points: none, keep-together: false, body) = {
  _problem-counter.step()
  let num = context _problem-counter.display()
  let header = if points != none {
    [*#num. (#points pts)* ]
  } else {
    [*#num.* ]
  }
  let content = [#header #body]
  if keep-together {
    block(breakable: false, content)
  } else {
    content
  }
}

#let answer-space(weight: 1) = v(weight * 1fr)

#let parts-grid(
  numbering: "a.",
  columns: 2,
  column-gutter: 1em,
  row-gutter: 0.8em,
  indent: 0pt,
  parts,
) = {
  let make-cell(i, body) = {
    let label = std.numbering(numbering, i + 1)
    [*#label* #body]
  }
  let labeled = parts.enumerate().map(((i, body)) => make-cell(i, body))
  pad(left: indent, grid(
    columns: (1fr,) * columns,
    column-gutter: column-gutter,
    row-gutter: row-gutter,
    ..labeled,
  ))
}

#let side-figure(
  figure,
  position: right,
  width: 42%,
  gutter: 1em,
  body,
) = {
  let main-width = 100% - width - gutter
  if position == right {
    grid(
      columns: (main-width, width),
      column-gutter: gutter,
      body,
      figure,
    )
  } else {
    grid(
      columns: (width, main-width),
      column-gutter: gutter,
      figure,
      body,
    )
  }
}


#let math-from-str(s) = eval(s, mode: "math")

#let exam-header(
  left-text: "",
  title: "",
  school: "",
  instructions: none,
) = {
  block(
    inset: (x: 0.6em, y: 0.5em),
    {
      grid(
        columns: (1fr, auto, 1fr),
        align(left + horizon)[#left-text],
        align(center + horizon)[*#text(size: 13pt)[#title]*],
        align(right + horizon)[#school],
      )
      v(0.4em)
      align(right)[Name: #box(stroke: (bottom: 0.5pt), width: 5cm, height: 1.2em)[]]
    }
  )
  if instructions != none {
    v(0.8em)
    [*Instructions*]
    v(0.3em)
    instructions
    v(0.5em)
  }
}


#let mathpaper-page(body) = {
  set page(paper: "us-letter", margin: 0.5in)
  set text(font: "New Computer Modern", size: 12pt)
  body
}