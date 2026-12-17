// Halaman 5: Proyek Lainnya, Pengalaman & Kontak
#import "../template.typ": *

#section-title("Proyek Engineering Lainnya", index: "04")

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
  "PC-NI-BOS — E-Commerce Multi-Vendor Full-Stack",
  "Laravel 12/13 · React 19 · Tailwind v4 · PHPUnit 12",
  "GitHub",
  "https://github.com/ASCENDINGHeat/pc-ni-bos",
  "Platform e-commerce multi-vendor dengan autentikasi token Laravel Sanctum, checkout keranjang atomik berbasis pessimistic inventory lock, deteksi otomatis SQLite + PostgreSQL cloud, Docker multi-stage + Render Blueprint, dan 80 tes PHPUnit lolos (424 asersi).",
)
#v(4pt)
#mini-project(
  "Pipeline Rekomendasi Film IMDb Berbasis Konten",
  "Python · DuckDB · Hadoop HDFS · Spark MLlib",
  "GitHub",
  "https://github.com/ASCENDINGHeat/big-data-uas-recom-system",
  "Pipeline rekomendasi Big Data end-to-end yang memadukan ETL out-of-core DuckDB hemat memori dengan penyimpanan Apache Hadoop HDFS dan Spark MLlib BucketedRandomProjectionLSH pada vektor fitur multi-modal terboboti dan ternormalisasi L2.",
)
#v(4pt)
#mini-project(
  "Hub Diagnostik Retakan & Kesehatan Struktur",
  "Python · Django · OpenCV · YOLOv8 Nano",
  "GitHub",
  "https://github.com/ASCENDINGHeat/UAS-PCD",
  "SPA inspeksi retakan beton real-time menggunakan video grabber multi-thread 30 FPS, inferensi YOLOv8 teratur CPU pada 5 FPS, peningkatan luminansi CLAHE pada ruang warna YCrCb, dan studio analisis gambar diam interaktif.",
)

#v(8pt)

#section-title("Pengalaman & Latar Belakang", index: "05")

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
  "Desainer Grafis & Editor Visual (Khusus Grafis)",
  "Freelance / Independen",
  "Pengalaman",
  (
    [Merancang aset grafis digital, tata letak editorial, dan penyuntingan gambar dengan perhatian tinggi pada tipografi, hierarki visual, kontras warna, dan komposisi grid.],
    [Menerapkan disiplin desain visual secara langsung ke frontend engineering — membangun antarmuka web dan mobile yang bersih, terstruktur, dan responsif dengan SvelteKit, React, Tailwind CSS, dan Jetpack Compose.],
  ),
)

#v(6pt)

#exp-item(
  "Mahasiswa S1 Teknik Informatika",
  "Universitas Negeri Surabaya (UNESA)",
  "Saat Ini",
  (
    [Membangun perangkat lunak end-to-end mencakup marketplace web full-stack, pipeline big data, diagnostik computer vision, dan ekosistem IoT embedded dual-core.],
    [Menerapkan praktik engineering berorientasi produksi termasuk CI/CD otomatis GitHub Actions, build Docker multi-stage, pengujian PHPUnit, dan dokumentasi arsitektur terstruktur.],
  ),
)

#v(10pt)

#section-title("Ketersediaan Magang & Kontak", index: "06")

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
      #text(size: 11pt, weight: "bold", fill: c-ink)[Mari Berkolaborasi]
      #v(2pt)
      #text(size: 8.8pt, fill: c-body)[
        Tersedia untuk *Magang Software Engineering (Full-Stack / Backend / Frontend)* mulai *Desember 2026 hingga Juli 2027*. Berdomisili di *Surabaya & Kab. Nganjuk, Jawa Timur* — terbuka untuk skema on-site, hybrid, maupun remote.
      ]
    ],
    [
      #set text(font: font-mono, size: 8pt, fill: c-ink)
      *Email:* #link("mailto:alfina.jauhar@gmail.com")[alfina.jauhar\@gmail.com] \
      *GitHub:* #link("https://github.com/ASCENDINGHeat")[github.com/ASCENDINGHeat] \
      *Lokasi:* Surabaya & Kab. Nganjuk, ID \
      *Periode:* Des 2026 – Jul 2027
    ],
  )
]
