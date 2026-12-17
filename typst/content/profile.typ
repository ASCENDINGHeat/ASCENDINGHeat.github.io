// Page 1: Profile, Summary, Education, Tech Stack & Portfolio Index
#import "../template.typ": *

// --- Text-Only Editorial Header ---
#block(width: 100%)[
  #text(font: font-mono, size: 8pt, weight: "bold", fill: c-accent)[SOFTWARE ENGINEERING INTERNSHIP PORTFOLIO · 2026–2027]
  #v(-2pt)
  #grid(
    columns: (1fr, auto),
    align: (left + bottom, right + bottom),
    [
      #text(size: 24pt, weight: "bold", fill: c-ink)[Alfino Jauhar]
      #v(-3pt)
      #text(size: 10.5pt, fill: c-muted)[Full-Stack Web & Systems Engineer · S1 Teknik Informatika (UNESA)]
    ],
    [
      #set text(font: font-mono, size: 8pt, fill: c-muted)
      #align(right)[
        Surabaya & Nganjuk Regency, East Java, ID \
        #link("mailto:alfina.jauhar@gmail.com")[alfina.jauhar\@gmail.com] \
        #link("https://github.com/ASCENDINGHeat")[github.com/ASCENDINGHeat] \
        Available: Dec 2026 – Jul 2027
      ]
    ],
  )
  #v(6pt)
  #line(length: 100%, stroke: 1.2pt + c-ink)
]

#v(4pt)

// --- Engineering Summary ---
#info-panel("Engineering Profile")[
  Informatics Engineering undergraduate at *Universitas Negeri Surabaya (UNESA)* focused on building reliable full-stack web applications, structured REST APIs, and hardware-connected companion interfaces. Experienced across *Laravel*, *SvelteKit*, *React*, *PostgreSQL/SQLite*, *Docker*, and real-time device protocols (*WebHID*, *MQTT*, *BLE GATT*), complemented by a background in graphic design and visual editing. Seeking a *Full-Stack Software Engineering Internship* (Dec 2026 – Jul 2027) to ship production features and grow with strong engineering teams.
]

#v(6pt)

// --- Education & Relevant Coursework ---
#section-title("Education", index: "01")

#grid(
  columns: (1fr, auto),
  align: (left, right),
  [
    *Universitas Negeri Surabaya (UNESA)* — S1 Teknik Informatika (B.Sc. in Informatics Engineering) \
    #text(fill: c-muted)[Surabaya, East Java · Focus: Full-Stack Web Engineering, Databases & Embedded Systems]
  ],
  [
    #text(font: font-mono, size: 8pt, fill: c-subtle)[Undergraduate]
  ],
)
#v(2pt)
#text(size: 8.5pt, fill: c-muted)[
  *Relevant Coursework:* Platform-Based Programming (PBP), Database Systems, Object-Oriented Programming, Big Data & Analytics, Digital Image Processing, Software Engineering.
]

#v(6pt)

// --- Technical Stack Matrix ---
#section-title("Technical Stack", index: "02")

#grid(
  columns: (105pt, 1fr),
  row-gutter: 6.5pt,
  column-gutter: 8pt,
  align: (left + horizon, left + horizon),
  [#text(font: font-mono, size: 8pt, weight: "bold", fill: c-ink)[Languages]],
  [#tech-list(("JavaScript / TypeScript", "PHP 8.4+", "C / C++", "Python", "SQL", "Kotlin / Dart"), accent-first: 2)],

  [#text(font: font-mono, size: 8pt, weight: "bold", fill: c-ink)[Frontend & UI]],
  [#tech-list(("SvelteKit 2 / Svelte 5", "React 19", "Tailwind CSS v4", "Vite", "WebHID API", "Compose / Flutter"))],

  [#text(font: font-mono, size: 8pt, weight: "bold", fill: c-ink)[Backend & APIs]],
  [#tech-list(("Laravel 12 / 13", "Sanctum Auth", "REST & JSON APIs", "Midtrans Snap", "Django", "MQTT / BLE GATT"))],

  [#text(font: font-mono, size: 8pt, weight: "bold", fill: c-ink)[Data & Storage]],
  [#tech-list(("PostgreSQL", "SQLite", "Eloquent ORM", "DuckDB", "Spark / HDFS", "PSRAM / NVS"))],

  [#text(font: font-mono, size: 8pt, weight: "bold", fill: c-ink)[Infra & Design]],
  [#tech-list(("Docker & Compose", "GitHub Actions CI/CD", "GHCR", "PHPUnit 12", "ESP-IDF v6.1", "Graphic Editing"))],
)

#v(8pt)

// --- Featured Engineering Case Studies Index ---
#section-title("Featured Case Studies (Pages 2–4)", index: "03")

#let index-card(num, page-num, title, focus, stack, metric) = {
  block(
    width: 100%,
    fill: c-surface,
    stroke: 0.6pt + c-border-lt,
    radius: 3pt,
    inset: (x: 10pt, y: 7pt),
    breakable: false,
  )[
    #grid(
      columns: (auto, 1fr, auto),
      column-gutter: 8pt,
      align: (left + top, left + top, right + top),
      [#text(font: font-mono, size: 9pt, weight: "bold", fill: c-accent)[#num]],
      [
        *#title* #h(5pt) #text(font: font-mono, size: 7.4pt, fill: c-subtle)[#stack] \
        #text(size: 8.4pt, fill: c-muted)[#focus]
      ],
      [
        #text(font: font-mono, size: 7.6pt, weight: "bold", fill: c-green)[#metric] \
        #text(font: font-mono, size: 7.2pt, fill: c-subtle)[Page #page-num →]
      ],
    )
  ]
}

#index-card(
  "01", "2",
  "Ascending PC — Multi-Vendor PC Marketplace & Builder",
  "9-slot compatibility-checked PC configurator, multi-vendor order splitting, and Midtrans Snap webhooks.",
  "SvelteKit 2 · Laravel 12 · PostgreSQL",
  "9-slot builder · SHA-512",
)
#v(4pt)
#index-card(
  "02", "3",
  "Project ASCENDANCE — WebHID Tuner, Android App & USB DAC",
  "Driverless 24-bit/48kHz USB Audio & 10-band dual-mono DSP tuned live via React WebHID and Kotlin Compose.",
  "React WebHID · Kotlin · ESP-IDF C",
  "24-bit/48kHz · 15ms xfade",
)
#v(4pt)
#index-card(
  "03", "4",
  "W.A.S.T.E. — Dual-Transport IoT Telemetry & Flutter App",
  "Self-healing MQTT + BLE GATT smart receptacle with 256-slot PSRAM offline buffer and Flutter dashboard.",
  "Flutter 3 · MQTT/BLE · ESP-IDF C",
  "256-slot queue · 0 data loss",
)
