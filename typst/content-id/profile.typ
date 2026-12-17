// Halaman 1: Profil, Ringkasan, Pendidikan, Stack Teknis & Indeks Portofolio
#import "../template.typ": *

// --- Header Editorial Teks ---
#block(width: 100%)[
  #text(font: font-mono, size: 8pt, weight: "bold", fill: c-accent)[PORTOFOLIO MAGANG SOFTWARE ENGINEERING · 2026–2027]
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
        Surabaya & Kab. Nganjuk, Jawa Timur \
        #link("mailto:alfina.jauhar@gmail.com")[alfina.jauhar\@gmail.com] \
        #link("https://github.com/ASCENDINGHeat")[github.com/ASCENDINGHeat] \
        Tersedia: Des 2026 – Jul 2027
      ]
    ],
  )
  #v(6pt)
  #line(length: 100%, stroke: 1.2pt + c-ink)
]

#v(4pt)

// --- Ringkasan Engineering ---
#info-panel("Profil Engineering")[
  Mahasiswa S1 Teknik Informatika di *Universitas Negeri Surabaya (UNESA)* yang berfokus pada pengembangan aplikasi web full-stack yang andal, REST API terstruktur, serta antarmuka pendamping berbasis perangkat keras. Berpengalaman menggunakan *Laravel*, *SvelteKit*, *React*, *PostgreSQL/SQLite*, *Docker*, dan protokol perangkat real-time (*WebHID*, *MQTT*, *BLE GATT*), dilengkapi latar belakang desain grafis dan editing visual. Mencari kesempatan *Magang Full-Stack Software Engineering* (Des 2026 – Jul 2027) untuk berkontribusi membangun fitur produksi bersama tim engineering.
]

#v(6pt)

// --- Pendidikan & Mata Kuliah Relevan ---
#section-title("Pendidikan", index: "01")

#grid(
  columns: (1fr, auto),
  align: (left, right),
  [
    *Universitas Negeri Surabaya (UNESA)* — S1 Teknik Informatika \
    #text(fill: c-muted)[Surabaya, Jawa Timur · Fokus: Full-Stack Web Engineering, Basis Data & Embedded Systems]
  ],
  [
    #text(font: font-mono, size: 8pt, fill: c-subtle)[Mahasiswa Aktif]
  ],
)
#v(2pt)
#text(size: 8.5pt, fill: c-muted)[
  *Mata Kuliah Relevan:* Pemrograman Berbasis Platform (PBP), Sistem Basis Data, Pemrograman Berorientasi Objek, Big Data & Analitik, Pengolahan Citra Digital, Rekayasa Perangkat Lunak.
]

#v(6pt)

// --- Matriks Stack Teknis ---
#section-title("Stack Teknis", index: "02")

#grid(
  columns: (105pt, 1fr),
  row-gutter: 6.5pt,
  column-gutter: 8pt,
  align: (left + horizon, left + horizon),
  [#text(font: font-mono, size: 8pt, weight: "bold", fill: c-ink)[Bahasa]],
  [#tech-list(("JavaScript / TypeScript", "PHP 8.4+", "C / C++", "Python", "SQL", "Kotlin / Dart"), accent-first: 2)],

  [#text(font: font-mono, size: 8pt, weight: "bold", fill: c-ink)[Frontend & UI]],
  [#tech-list(("SvelteKit 2 / Svelte 5", "React 19", "Tailwind CSS v4", "Vite", "WebHID API", "Compose / Flutter"))],

  [#text(font: font-mono, size: 8pt, weight: "bold", fill: c-ink)[Backend & API]],
  [#tech-list(("Laravel 12 / 13", "Sanctum Auth", "REST & JSON APIs", "Midtrans Snap", "Django", "MQTT / BLE GATT"))],

  [#text(font: font-mono, size: 8pt, weight: "bold", fill: c-ink)[Data & Storage]],
  [#tech-list(("PostgreSQL", "SQLite", "Eloquent ORM", "DuckDB", "Spark / HDFS", "PSRAM / NVS"))],

  [#text(font: font-mono, size: 8pt, weight: "bold", fill: c-ink)[Infra & Desain]],
  [#tech-list(("Docker & Compose", "GitHub Actions CI/CD", "GHCR", "PHPUnit 12", "ESP-IDF v6.1", "Editing Grafis"))],
)

#v(8pt)

// --- Indeks Studi Kasus Unggulan ---
#section-title("Studi Kasus Unggulan (Halaman 2–4)", index: "03")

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
        #text(font: font-mono, size: 7.2pt, fill: c-subtle)[Hal. #page-num →]
      ],
    )
  ]
}

#index-card(
  "01", "2",
  "Ascending PC — Marketplace PC Multi-Vendor & Simulasi PC",
  "Konfigurator rakit PC 9-slot dengan cek kompatibilitas, pemecahan pesanan multi-vendor, dan webhook Midtrans Snap.",
  "SvelteKit 2 · Laravel 12 · PostgreSQL",
  "9-slot builder · SHA-512",
)
#v(4pt)
#index-card(
  "02", "3",
  "Project ASCENDANCE — Tuner WebHID, Aplikasi Android & USB DAC",
  "USB Audio 24-bit/48kHz tanpa driver & DSP dual-mono 10-band yang diatur langsung via React WebHID dan Kotlin Compose.",
  "React WebHID · Kotlin · ESP-IDF C",
  "24-bit/48kHz · 15ms xfade",
)
#v(4pt)
#index-card(
  "03", "4",
  "W.A.S.T.E. — Telemetri IoT Dual-Transport & Aplikasi Flutter",
  "Tempat sampah pintar ESP32-S3 dengan failover MQTT + BLE GATT, buffer offline PSRAM 256-slot, dan dashboard Flutter.",
  "Flutter 3 · MQTT/BLE · ESP-IDF C",
  "Antrean 256-slot · 0 data hilang",
)
