// Clean Technical Editorial Portfolio Template
// Target: Full-Stack Software Engineering Internship (A4 Portrait, 5 Pages)

#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge

// --- Color Palette (Clean Technical Editorial) ---
#let c-ink = rgb("#0F172A")        // Primary charcoal
#let c-body = rgb("#1E293B")       // Body text
#let c-muted = rgb("#475569")      // Secondary text
#let c-subtle = rgb("#64748B")     // Captions & metadata
#let c-border = rgb("#CBD5E1")     // Structural hairlines
#let c-border-lt = rgb("#E2E8F0")  // Subtle card borders
#let c-surface = rgb("#F8FAFC")    // Subtle panel background
#let c-accent = rgb("#1D4ED8")     // Technical blue accent
#let c-accent-bg = rgb("#EFF6FF")  // Light blue tint
#let c-accent-bd = rgb("#BFDBFE")  // Light blue border
#let c-green = rgb("#047857")      // Metric highlight
#let c-green-bg = rgb("#ECFDF5")   // Metric tint

// --- Typography ---
#let font-sans = ("Roboto", "MiSans")
#let font-mono = ("DejaVu Sans Mono", "Droid Sans Mono")

// --- Document Setup ---
#let portfolio-doc(
  author: "Your Name",
  role: "Full-Stack Software Engineering Intern",
  lang: "en",
  doc-label: "ENGINEERING PORTFOLIO",
  page-label: "Page",
  footer-note: "Built with Typst · Clean Technical Editorial",
  body,
) = {
  set document(
    title: author + " — " + if lang == "id" { "Portofolio Software Engineering" } else { "Software Engineering Portfolio" },
    author: author,
  )

  set page(
    paper: "a4",
    margin: (top: 16mm, bottom: 15mm, left: 16mm, right: 16mm),
    header: context {
      if counter(page).get().first() > 1 {
        set text(font: font-mono, size: 7.5pt, fill: c-subtle)
        grid(
          columns: (1fr, auto),
          align: (left, right),
          [#upper(author) #text(fill: c-border)[|] #role],
          [#doc-label],
        )
        v(-3pt)
        line(length: 100%, stroke: 0.5pt + c-border-lt)
      }
    },
    footer: context {
      let current = counter(page).get().first()
      let total = counter(page).final().first()
      set text(font: font-mono, size: 7.5pt, fill: c-subtle)
      line(length: 100%, stroke: 0.5pt + c-border-lt)
      v(-3pt)
      grid(
        columns: (1fr, auto),
        align: (left, right),
        [#footer-note],
        [#page-label #current / #total],
      )
    },
  )

  set text(
    font: font-sans,
    size: 9.2pt,
    fill: c-body,
    lang: lang,
  )

  set par(
    leading: 0.62em,
    spacing: 0.8em,
    justify: false,
  )

  show link: it => text(fill: c-accent, it)

  body
}

// --- Section Headings ---
#let section-title(title, index: none) = {
  v(4pt)
  block(breakable: false, width: 100%)[
    #grid(
      columns: (auto, 1fr),
      gutter: 6pt,
      align: horizon,
      [
        #if index != none {
          text(font: font-mono, size: 8pt, weight: "bold", fill: c-accent)[#index]
          h(4pt)
        }
        #text(size: 10pt, weight: "bold", fill: c-ink, tracking: 0.4pt)[#upper(title)]
      ],
      line(length: 100%, stroke: 0.6pt + c-border-lt),
    )
  ]
  v(3pt)
}

// --- Tech Stack Pill ---
#let tech-pill(label, accent: false) = {
  box(
    fill: if accent { c-accent-bg } else { c-surface },
    stroke: 0.5pt + if accent { c-accent-bd } else { c-border-lt },
    radius: 2.5pt,
    inset: (x: 5pt, y: 2.5pt),
  )[
    #text(
      font: font-mono,
      size: 7.5pt,
      weight: if accent { "bold" } else { "regular" },
      fill: if accent { c-accent } else { c-ink },
    )[#label]
  ]
}

#let tech-list(items, accent-first: 0) = {
  for (i, item) in items.enumerate() {
    tech-pill(item, accent: i < accent-first)
    h(3.5pt)
  }
}

// --- Metric Tile ---
#let metric-tile(value, label, sub: none) = {
  box(
    width: 100%,
    fill: c-surface,
    stroke: 0.6pt + c-border-lt,
    radius: 3pt,
    inset: (x: 8pt, y: 6pt),
  )[
    #text(font: font-mono, size: 12pt, weight: "bold", fill: c-accent)[#value] \
    #v(-1pt)
    #text(size: 8pt, weight: "bold", fill: c-ink)[#label]
    #if sub != none {
      linebreak()
      text(size: 7.2pt, fill: c-subtle)[#sub]
    }
  ]
}

// --- Editorial Callout Panel ---
#let info-panel(title, body, accent-bar: true) = {
  block(
    width: 100%,
    fill: c-surface,
    stroke: (
      left: if accent-bar { 2pt + c-accent } else { 0.6pt + c-border-lt },
      top: 0.5pt + c-border-lt,
      right: 0.5pt + c-border-lt,
      bottom: 0.5pt + c-border-lt,
    ),
    radius: (right: 3pt),
    inset: (x: 9pt, y: 7pt),
    breakable: false,
  )[
    #text(font: font-mono, size: 7.8pt, weight: "bold", fill: c-accent)[#upper(title)]
    #v(2pt)
    #body
  ]
}

// --- Project Case Study Header ---
#let project-header(
  num: "01",
  kicker: "CASE STUDY",
  title: "",
  tagline: "",
  role: "",
  timeline: "",
  links: (),
  stack: (),
) = {
  block(width: 100%, breakable: false)[
    #grid(
      columns: (1fr, auto),
      align: (left + bottom, right + bottom),
      [
        #text(font: font-mono, size: 8pt, weight: "bold", fill: c-accent)[#kicker #num]
        #h(6pt)
        #text(font: font-mono, size: 7.8pt, fill: c-subtle)[#role · #timeline]
        #v(-2pt)
        #text(size: 16pt, weight: "bold", fill: c-ink)[#title]
      ],
      [
        #set text(font: font-mono, size: 7.8pt)
        #for (i, item) in links.enumerate() {
          if i > 0 { text(fill: c-border)[ · ] }
          link(item.url)[#item.label ↗]
        }
      ],
    )
    #v(2pt)
    #text(size: 9.2pt, fill: c-muted)[#tagline]
    #v(5pt)
    #tech-list(stack, accent-first: 2)
    #v(5pt)
    #line(length: 100%, stroke: 0.8pt + c-ink)
  ]
}

// --- Architecture Diagram Wrapper ---
#let arch-frame(caption: none, content) = {
  block(
    width: 100%,
    fill: white,
    stroke: 0.6pt + c-border,
    radius: 3pt,
    inset: (x: 8pt, y: 7pt),
    breakable: false,
  )[
    #align(center)[#content]
    #if caption != none {
      v(3pt)
      align(center)[
        #text(font: font-mono, size: 7.2pt, fill: c-subtle)[#caption]
      ]
    }
  ]
}

// --- Fletcher Diagram Node Helpers ---
#let d-node(pos, title, sub: none, kind: "service") = {
  let fill-c = if kind == "client" { c-accent-bg }
    else if kind == "data" { c-green-bg }
    else if kind == "queue" { rgb("#FEF3C7") }
    else { c-surface }
  let stroke-c = if kind == "client" { c-accent }
    else if kind == "data" { c-green }
    else if kind == "queue" { rgb("#D97706") }
    else { c-ink }

  node(
    pos,
    align(center)[
      #text(font: font-sans, size: 7.8pt, weight: "bold", fill: c-ink)[#title]
      #if sub != none {
        linebreak()
        text(font: font-mono, size: 6.5pt, fill: c-muted)[#sub]
      }
    ],
    fill: fill-c,
    stroke: 0.7pt + stroke-c,
    corner-radius: 3pt,
    inset: 5pt,
  )
}

#let d-edge(from, to, label: none, marks: "->", bend: 0deg, dashed: false) = {
  edge(
    from,
    to,
    marks,
    bend: bend,
    stroke: if dashed { (paint: c-muted, thickness: 0.7pt, dash: "dashed") } else { 0.75pt + c-muted },
    label: if label != none { text(font: font-mono, size: 6.4pt, fill: c-muted)[#label] } else { none },
    label-sep: 2pt,
  )
}

// --- Compact Bullet List ---
#let tight-list(..items) = {
  set list(indent: 4pt, body-indent: 5pt, spacing: 0.45em, marker: text(fill: c-accent, weight: "bold")[▪])
  for item in items.pos() {
    [- #item]
  }
}
