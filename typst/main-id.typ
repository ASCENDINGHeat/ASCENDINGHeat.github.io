// Entry Point Bahasa Indonesia — Portofolio Magang Full-Stack SWE (5 Halaman)
#import "template.typ": portfolio-doc

#show: portfolio-doc.with(
  author: "Alfino Jauhar",
  role: "Magang Full-Stack Software Engineering",
  lang: "id",
  doc-label: "PORTOFOLIO ENGINEERING",
  page-label: "Halaman",
  footer-note: "Dibangun dengan Typst · Clean Technical Editorial",
)

// Halaman 1: Profil, Pendidikan, Stack Teknis & Indeks
#include "content-id/profile.typ"
#pagebreak()

// Halaman 2: Studi Kasus 01 — Ascending PC
#include "content-id/project-1.typ"
#pagebreak()

// Halaman 3: Studi Kasus 02 — Project ASCENDANCE
#include "content-id/project-2.typ"
#pagebreak()

// Halaman 4: Studi Kasus 03 — W.A.S.T.E.
#include "content-id/project-3.typ"
#pagebreak()

// Halaman 5: Proyek Lainnya, Pengalaman & Kontak
#include "content-id/extras.typ"
