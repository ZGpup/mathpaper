// mathpaper Typst helper library — v2
//
// Three-level hierarchy:  #problem > #parts (a, b, c…) > #subparts (i, ii, iii…)
//
// Parts are always laid out as a grid. One #parts call renders one row of
// `columns` items, labeled a) b) c) … automatically; the part counter
// continues across adjacent #parts calls. Single- and multi-column problems
// use the *same* pattern — one call per row, with #ws() between:
//
//   single column                  two columns
//   ─────────────                  ───────────
//   #p[First part.]                #parts(columns: 2)[$f(x)$][$g(x)$]
//   #ws()                          #ws()
//   #p[Second part.]               #parts(columns: 2)[$h(x)$][$k(x)$]
//   #ws()                          #ws()
//
// #p[…] is just shorthand for a single-column #parts[…] call.
//
// Workspace / fill (place between parts, at the problem level):
//   #ws()   equivalent to \vfill (one equal share of remaining space)
//   #ws(2)  equivalent to \vfill\vfill (double share)
//
// Side figure (replaces \drapebox pattern):
//   #side-figure(image("fig.png"), width: 35%)[#p[a] #ws() #p[b] #ws()]


// ── Counters ──────────────────────────────────────────────────────────────────

#let _prob    = counter("mp-prob")
#let _part    = counter("mp-part")
#let _subpart = counter("mp-subpart")

#let _total-points   = state("mp-total-points", 0)
#let _total-problems = state("mp-total-problems", 0)

// Set by a #problem whose body opens with #parts: holds (points: …) so that
// first parts row can draw the problem label at the start of its line. none
// otherwise.
#let _lead = state("mp-lead", none)

// Final tallies — usable inline as #total-points / #total-problems.
#let total-points   = context _total-points.final()
#let total-problems = context _total-problems.final()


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
// Single-column pattern (one #p per part, workspace between):
//   #p[Part a.]
//   #ws()
//   #p[Part b.]
//   #ws()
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
//
// A problem that opens directly with #p / #parts puts the first part on the
// same line as the number — *1. [5]* *a)* … — instead of a line of its own.

// The bold "1. [5]" label. Call inside context. The non-breaking space keeps
// it on one line even when placed in a column narrower than it is.
#let _prob-label(points) = {
  let n = _prob.display()
  if points != none { [*#n.~[#points]*] } else { [*#n.*] }
}

// First child of `body` that isn't whitespace, looking inside sequences.
#let _first-child(body) = {
  if body.func() != [].func() { return body }
  for c in body.children {
    if c.func() in (parbreak, [ ].func()) { continue }
    return _first-child(c)
  }
  none
}

#let problem(points: none, bonus: false, body) = {
  _prob.step()
  _part.update(0)
  _subpart.update(0)
  if not bonus {
    _total-problems.update(n => n + 1)
    if points != none {
      _total-points.update(n => n + points)
    }
  }
  let first = _first-child(body)
  let leads-with-parts = (
    first != none and first.func() == metadata and first.value == "mp-parts"
  )
  block(width: 100%, above: 1.5em, below: 0.2em, {
    if leads-with-parts {
      _lead.update((points: points))
    } else {
      context [#_prob-label(points)#h(0.5em)]
    }
    body
  })
}


// ── Parts ─────────────────────────────────────────────────────────────────────
// Equivalent to the LaTeX \begin{parts} environment, and also covers all column
// usage patterns (\ditem \titem etc. and multiple choice).
//
// Always laid out as a grid: one #parts call renders one row of `columns`
// labeled items. The part counter continues across adjacent #parts calls within
// the same problem (so long as the style is the same); it resets in #problem, or
// on demand via reset: true. Put #ws() *between* calls, at the problem level, to
// give workspace — never inside an item (a grid cell traps the fill).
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
// Single column — use #p[…], one call per part, with #ws() between:
//   #p[First part.]
//   #ws()
//   #p[Second part.]    ← labeled b); counter continues across calls
//   #ws(2)              ← b) gets double the workspace below it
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
  // Marker #problem looks for to tell that its body opens with parts.
  metadata("mp-parts")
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

  let labeled = items.enumerate().map(((i, body)) => {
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
      let lead = _lead.get()
      if i == 0 and lead != none {
        // Share the line with the problem label, which sits flush left as
        // usual. The part label keeps its normal spot unless the problem
        // label runs into it; then the label and the first line of the body
        // move right just enough, and later lines still align with b), c)….
        let head = _prob-label(lead.points)
        let lbl-x = (indent + lbl-w).to-absolute() - measure(lbl).width
        let shift = calc.max(0pt, measure(head).width + (0.5em).to-absolute() - lbl-x)
        let text = body
        if shift > 0pt and body.func() == [].func() and body.children.len() > 0 and body.children.first().func() == [ ].func() {
          text = body.children.slice(1).join()
        }
        grid(
          columns: (lbl-w, 1fr),
          column-gutter: 0.4em,
          {
            place(top + left, dx: -indent, head)
            place(top + right, dx: shift, lbl)
          },
          if shift > 0pt [#h(shift)#text] else { text },
        )
      } else {
        grid(
          columns: (lbl-w, 1fr),
          column-gutter: 0.4em,
          align(right + top, lbl),
          body,
        )
      }
    }
  })
  context pad(left: indent, top: if _lead.get() == none { 0.5em } else { 0pt },
    grid(
      columns: (1fr,) * columns,
      column-gutter: 1.5em,
      row-gutter: 1em,
      ..labeled,
    )
  )
  _lead.update(none)
}

// #p[…] — shorthand for a single-column #parts[…] call. One #p per part, with
// #ws() between, gives the same layout flow as the multi-column pattern. Takes
// all the same options as #parts (e.g. #p(style: "mc")[…], #p(reset: true)[…]).
#let p = parts


// ── Subparts ──────────────────────────────────────────────────────────────────
//
// Roman-numeral sub-items (i, ii, iii…) — third level of the hierarchy. Always
// laid out as a grid, exactly like #parts. The subpart counter continues across
// adjacent #subparts calls and resets at the start of each new part (#p / #parts
// item). As with #parts, put #ws() *between* calls at the problem level — never
// inside a sub-item (a grid cell collapses the fill to nothing).
//
// columns:   items per row (same as #parts)
// no-indent: suppress the left padding. Defaults to false (indented).
//
// Use #sp[…], one call per sub-item, with #ws() between (same pattern as #p):
//   #p[Part a. Find each derivative.]
//   #sp[$sin x$]
//   #ws()
//   #sp[$cos x$]
//   #ws()
//   #p[Part b.]
//   #ws()

#let subparts(columns: 1, no-indent: false, ..args) = {
  let indent = if no-indent { 0pt } else { 1.3em }
  let lbl-w = 1.8em
  let items = args.pos()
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

// #sp[…] — shorthand for a single-column #subparts[…] call. One #sp per
// sub-item, with #ws() between, at the problem level (same pattern as #p).
#let sp = subparts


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
