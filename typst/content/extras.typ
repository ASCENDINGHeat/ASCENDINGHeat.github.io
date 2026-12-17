// Page 5: Additional Projects, Experience & Contact
#import "../template.typ": *

#section-title("Additional Engineering Projects", index: "04")

#let mini-project(title, stack, url-label, url, desc) = {
  block(
    width: 100%,
    fill: c-surface,
    stroke: 0.6pt + c-border-lt,
    radius: 3pt,
    inset: (x: 9pt, y: 7pt),
    breakable: false,
  )[
    #grid(
      columns: (1fr, auto),
      align: (left, right),
      [*#title* #h(5pt) #text(font: font-mono, size: 7.3pt, fill: c-accent)[#stack]],
      [#text(font: font-mono, size: 7.5pt)[#link(url)[#url-label ↗]]],
    )
    #v(2pt)
    #text(size: 8.6pt, fill: c-muted)[#desc]
  ]
}

#mini-project(
  "PC-NI-BOS — Full-Stack Multi-Vendor E-Commerce",
  "Laravel 12/13 · React 19 · Tailwind v4 · PHPUnit 12",
  "GitHub",
  "https://github.com/ASCENDINGHeat/pc-ni-bos",
  "Multi-vendor e-commerce platform featuring Laravel Sanctum token auth, atomic cart checkout with pessimistic inventory locks, zero-config SQLite + cloud PostgreSQL discovery, multi-stage Docker + Render Blueprint, and 80 passing PHPUnit tests (424 assertions).",
)
#v(4pt)
#mini-project(
  "IMDb Content-Based Movie Recommendation Pipeline",
  "Python · DuckDB · Hadoop HDFS · Spark MLlib",
  "GitHub",
  "https://github.com/ASCENDINGHeat/big-data-uas-recom-system",
  "End-to-end Big Data recommendation pipeline pairing memory-bounded out-of-core DuckDB ETL with Apache Hadoop HDFS storage and Spark MLlib BucketedRandomProjectionLSH over weighted, L2-normalized multi-modal feature vectors.",
)
#v(4pt)
#mini-project(
  "Structural Health & Crack Diagnostics Hub",
  "Python · Django · OpenCV · YOLOv8 Nano",
  "GitHub",
  "https://github.com/ASCENDINGHeat/UAS-PCD",
  "Real-time concrete crack inspection SPA utilizing a 30 FPS multi-threaded video grabber, 5 FPS CPU-regulated YOLOv8 inference, CLAHE luminance enhancement in YCrCb space, and an interactive still-image analysis studio.",
)

#v(8pt)

#section-title("Experience & Background", index: "05")

#let exp-item(role, org, period, bullets) = {
  block(width: 100%, breakable: false)[
    #grid(
      columns: (1fr, auto),
      align: (left, right),
      [*#role* #text(fill: c-muted)[— #org]],
      [#text(font: font-mono, size: 7.8pt, fill: c-subtle)[#period]],
    )
    #v(2pt)
    #tight-list(..bullets)
  ]
}

#exp-item(
  "Graphic Designer & Visual Editor (Graphic-Only)",
  "Freelance / Independent",
  "Experience",
  (
    [Designed digital graphic assets, editorial layouts, and image edits with strong attention to typography, visual hierarchy, color contrast, and grid composition.],
    [Translated visual design discipline directly into frontend engineering — building clean, structured, and responsive web and mobile interfaces in SvelteKit, React, Tailwind CSS, and Jetpack Compose.],
  ),
)

#v(6pt)

#exp-item(
  "Informatics Engineering Undergraduate (S1 Teknik Informatika)",
  "Universitas Negeri Surabaya (UNESA)",
  "Present",
  (
    [Engineered end-to-end software across full-stack web marketplaces, big data pipelines, computer vision diagnostics, and dual-core embedded IoT ecosystems.],
    [Maintained production-oriented engineering practices including automated GitHub Actions CI/CD, multi-stage Docker builds, PHPUnit test suites, and structured architectural documentation.],
  ),
)

#v(10pt)

#section-title("Internship Availability & Contact", index: "06")

#block(
  width: 100%,
  fill: c-accent-bg,
  stroke: 0.8pt + c-accent-bd,
  radius: 4pt,
  inset: (x: 12pt, y: 10pt),
  breakable: false,
)[
  #grid(
    columns: (1.2fr, 1fr),
    column-gutter: 12pt,
    [
      #text(size: 11pt, weight: "bold", fill: c-ink)[Let's Build Together]
      #v(2pt)
      #text(size: 8.8pt, fill: c-body)[
        Available for *Full-Stack / Backend / Frontend Software Engineering Internships* from *December 2026 to July 2027*. Based in *Surabaya & Nganjuk Regency, East Java* — open to on-site, hybrid, or remote roles.
      ]
    ],
    [
      #set text(font: font-mono, size: 8pt, fill: c-ink)
      *Email:* #link("mailto:alfina.jauhar@gmail.com")[alfina.jauhar\@gmail.com] \
      *GitHub:* #link("https://github.com/ASCENDINGHeat")[github.com/ASCENDINGHeat] \
      *Location:* Surabaya & Nganjuk Regency, ID \
      *Window:* Dec 2026 – Jul 2027
    ],
  )
]
