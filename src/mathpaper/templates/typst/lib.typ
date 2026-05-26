// mathpaper Typst helper library — v2
//
// Three-level hierarchy:  #problem > #parts (a, b, c…) > #subparts (i, ii, iii…)
//
// Workspace / fill:
//   #ws()   equivalent to \vfill (one equal share of remaining space)
//   #ws(2)  equivalent to \vfill\vfill (double share)
//
// Multi-column parts (replaces \ditem / \titem / \qitem / \pitem):
//   #parts(columns: 2)[$f(x)$][$g(x)$][$h(x)$][$k(x)$]
//   — labels a) b) c) d) automatically; same counter as adjacent #parts calls
//
// Side figure (replaces \drapebox pattern):
//   #side-figure(image("fig.png"), width: 35%)[#parts[a][b][c]]


// ── Counters ──────────────────────────────────────────────────────────────────

#let _prob    = counter("mp-prob")
#let _part    = counter("mp-part")
#let _subpart = counter("mp-subpart")


// ── Page setup ────────────────────────────────────────────────────────────────

#let mathpaper-page(body) = {
  set page(paper: "us-letter", margin: 0.5in)
  set text(font: "New Computer Modern", size: 12pt)
  body
}


// ── Banner header ─────────────────────────────────────────────────────────────
//
// Double-rule header with six fields — matches LaTeX \bigbanner.
// Top row:    left-top, bold-center-top, right-top
// Bottom row: left-bottom (optional), center-bottom (optional), right-bottom (optional)
//
// #banner(
//   "Math 580 Gilmore", "Test 3", "March 2026",
//   bl: "", bc: "Phillips Academy", br: "Name: " + line(length: 4cm),
// )

#let banner(tl, tc, tr, bl: "", bc: "", br: "") = {
  set text(size: 11pt)
  block(width: 100%, {
    line(length: 100%, stroke: 2pt)
    v(4pt)
    grid(
      columns: (1fr, auto, 1fr),
      align(left + horizon)[#tl],
      align(center + horizon)[*#tc*],
      align(right + horizon)[#tr],
    )
    v(4pt)
    grid(
      columns: (1fr, auto, 1fr),
      align(left + horizon)[#bl],
      align(center + horizon)[#bc],
      align(right + horizon)[#br],
    )
    v(4pt)
    line(length: 100%, stroke: 2pt)
  })
}


// ── Workspace ─────────────────────────────────────────────────────────────────
//
// Distributes the remaining vertical space on the page equally among all #ws()
// calls — exactly like LaTeX \vfill. Stack for proportional allocation:
//
//   #ws()   → one equal share
//   #ws(2)  → two shares (double workspace vs. #ws())
//   #ws(3)  → three shares
//
// Typical single-column pattern:
//   #parts[Part a. #ws()][Part b. #ws()][Part c. #ws()]
//
// Multi-column pattern (workspace after the whole row):
//   #parts(columns: 2)[$f(x)$][$g(x)$]
//   #ws()
//   #parts(columns: 2)[$h(x)$][$k(x)$]
//   #ws()

#let ws(..args) = {
  let weight = if args.pos().len() > 0 { args.pos().at(0) } else {
    args.named().at("weight", default: 1)
  }
  v(weight * 1fr)
}


// ── Problem ───────────────────────────────────────────────────────────────────
//
// Auto-numbered, bold sans-serif label. Point value shown in [brackets].
// Resets both the part and subpart counters automatically.
//
//   #problem(points: 10)[Problem text goes here. #parts[a][b]]
//   #problem[No point value.]
//
// Each #problem call increments the global problem counter.
// Part labels always restart at a) inside a new problem.

#let problem(points: none, body) = {
  _prob.step()
  _part.update(0)
  _subpart.update(0)
  block(above: 1.5em, below: 0.2em, {
    context {
      let n = _prob.display()
      if points != none {
        [*#n. [#points]*#h(0.5em)]
      } else {
        [*#n.*#h(0.5em)]
      }
    }
    body
  })
}


// ── Parts ─────────────────────────────────────────────────────────────────────
// Equivalent to the Latex \begin{parts} environment, but also covers all column usage patterns (\ditem \titem etc and also multiple choice).
// Variadic labeled sub-items. The part counter continues across adjacent
// #parts calls within the same problem so long as the style is the same, changed style resets counter (counter resets in #problem).
//
// columns:   items per row — 1 (default, single column), 2, 3, 4 …
// style:     "fr" → a) b) c) …    "mc" → (A) (B) (C) …
//            "I"  → *I.* *II.* *III.* …  (bold Roman, for statement lists)
//            "i"  → i. ii. iii. …        (normal Roman)
// no-indent: suppress the left padding. Defaults to false for "fr"/"I"/"i"
//            (indent), true for "mc" (no indent). Override as needed.
// reset:     restart the part counter at 1 before this call. Useful when
//            switching styles within one problem (e.g. "I" list then "mc").
//
// Single-column with per-part workspace — #ws() distributes page space naturally:
//   #parts[First part. #ws()][Second part. #ws()][Third part. #ws()]
//   #parts[First part. #ws()][Second part. #ws(2)][Third part. #ws()]  ← b) gets double space
//
// Two-column computation block (workspace after the grid):
//   #parts(columns: 2)[$integral_0^1 x^2 dif x$][$der(sin x, x)$]
//   #ws()
//
// Multiple rows of two-column (counter continues — c) d) after a) b)):
//   #parts(columns: 2)[$f_1$][$f_2$]    ← labels a) b)
//   #ws()
//   #parts(columns: 2)[$f_3$][$f_4$]    ← labels c) d)
//   #ws()
//
// Multiple choice:
//   #parts(style: "mc")[True][False][Cannot be determined]
//
// Roman-numeral statement list followed by mc choices:
//   #parts(style: "I")[Statement one][Statement two][Statement three]
//   #parts(style: "mc", columns: 5, reset: true)[*I.* only][*II.* only]…

#let parts(columns: 1, style: "fr", no-indent: auto, reset: false, ..args) = {
  if reset { _part.update(0) }
  let indent = if no-indent == auto {
    if style == "mc" { 0pt } else { 1.5em }
  } else if no-indent {
    0pt
  } else {
    1.5em
  }
  let lbl-w = if style == "mc" or style == "I" or style == "i" { 2.2em } else { 1.8em }
  let items = args.pos()

  if columns == 1 {
    // Flat output — no wrapping container. Labels are placed inline via h() so
    // v(1fr) from #ws() inside any item distributes at the caller's level
    // (typically the #problem block), making all workspaces share page space.
    // #ws(2) gives double share; weights work between items as expected.
    v(0.5em)
    for (i, body) in items.enumerate() {
      _part.step()
      _subpart.update(0)
      if i > 0 { v(0.8em) }
      context {
        let lbl = if style == "mc" {
          [*(#_part.display("A"))*]
        } else if style == "I" {
          strong([#_part.display("I").])
        } else if style == "i" {
          [#_part.display("i").]
        } else {
          [*#_part.display("a"))*]
        }
        [#h(indent)#box(width: lbl-w, align(right, lbl))#h(0.4em)#body]
      }
    }
  } else {
    let labeled = items.map(body => {
      _part.step()
      _subpart.update(0)
      context {
        let lbl = if style == "mc" {
          [*(#_part.display("A"))*]
        } else if style == "I" {
          strong([#_part.display("I").])
        } else if style == "i" {
          [#_part.display("i").]
        } else {
          [*#_part.display("a"))*]
        }
        grid(
          columns: (lbl-w, 1fr),
          column-gutter: 0.4em,
          align(right + top, lbl),
          body,
        )
      }
    })
    pad(left: indent, top: 0.5em,
      grid(
        columns: (1fr,) * columns,
        column-gutter: 1.5em,
        row-gutter: 1em,
        ..labeled,
      )
    )
  }
}


// ── Subparts ──────────────────────────────────────────────────────────────────
//
// Roman-numeral sub-items — third level of the hierarchy.
// Subpart counter resets automatically at the start of each new #parts item.
//
// columns:   items per row (same as #parts)
// no-indent: suppress the left padding. Defaults to true (no indent).
//
//   #parts[
//     Part a. Find each derivative.
//     #subparts[$sin x$ #ws()][$cos x$ #ws()][$tan x$ #ws()]
//   ][Part b. #ws()]

#let subparts(columns: 1, no-indent: false, ..args) = {
  let indent = if no-indent { 0pt } else { 1.3em }
  let lbl-w = 1.8em
  let items = args.pos()
  if columns == 1 {
    v(0.3em)
    for (i, body) in items.enumerate() {
      _subpart.step()
      if i > 0 { v(0.6em) }
      context {
        let lbl = [#emph(_subpart.display("i")).]
        [#h(indent)#box(width: lbl-w, align(right, lbl))#h(0.4em)#body]
      }
    }
  } else {
    let labeled = items.map(body => {
      _subpart.step()
      context {
        let lbl = [#emph(_subpart.display("i")).]
        grid(
          columns: (lbl-w, 1fr),
          column-gutter: 0.4em,
          align(right + top, lbl),
          body,
        )
      }
    })
    pad(left: indent, top: 0.3em,
      grid(
        columns: (1fr,) * columns,
        column-gutter: 1.3em,
        row-gutter: 0.8em,
        ..labeled,
      )
    )
  }
}


// ── Side figure ───────────────────────────────────────────────────────────────
//
// Figure placed beside content. Two modes:
//
// float: false (default) — grid layout. Body is confined to the narrower column;
//   use when the figure height matches the content and you want tight wrapping.
//
//   #side-figure(image("triangle.png", width: 100%), width: 35%)[
//     #parts[Part a. #ws()][Part b. #ws()][Part c. #ws()]
//   ]
//
// float: true — figure is place()d at the corner; body content stays at the
//   caller's level (no grid container). v(1fr) from #ws() distributes normally
//   across all parts in the enclosing #problem. Use when parts vary in length
//   and longer parts should extend past the figure to full page width.
//
//   #side-figure(image("graph.png", width: 100%), width: 40%, float: true)[
//     #parts[Part a. #ws()][Part b. #ws()][Part c — long. #ws()][Part d. #ws()]
//   ]
//   #side-figure(..., float: true, down: 1em)[...]      ← shift figure down 1em
//   #side-figure(..., float: true, down: -0.5em)[...]   ← shift up
//   #side-figure(..., float: true, right: 1em)[...]     ← shift figure right 1em
//   #side-figure(..., float: true, right: -1em)[...]    ← shift figure left 1em

// Alias needed because side-figure exposes a 'right' parameter that would
// otherwise shadow Typst's built-in right alignment value.
#let _sf-right = right

#let side-figure(fig, position: _sf-right, width: 42%, gutter: 1em, float: false, down: 0pt, right: 0pt, body) = {
  if float {
    // Figure placed absolutely; body at caller's level so #ws() distributes freely.
    if position == _sf-right {
      place(_sf-right + top, dy: down, dx: right, box(width: width, fig))
    } else {
      place(left + top, dy: down, dx: right, box(width: width, fig))
    }
    body
  } else {
    let main-w = 100% - width - gutter
    if position == _sf-right {
      grid(columns: (main-w, width), column-gutter: gutter, body, fig)
    } else {
      grid(columns: (width, main-w), column-gutter: gutter, fig, body)
    }
  }
}


// ── Fill-in box ───────────────────────────────────────────────────────────────
//
// Empty box the student writes inside — equivalent to
// LaTeX \framebox[1cm]{\rule{0pt}{0.3cm}}.
//
//   $f(x)$ #inbox() $g(x)$   (comparison blank)
//   $f(x) = $ #inbox(width: 3cm)

#let inbox(width: 1cm) = box(width: width, height: 1.2em, stroke: 0.5pt)


// ── Math helper ───────────────────────────────────────────────────────────────

#let math-from-str(s) = eval(s, mode: "math")
