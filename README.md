# Alfino Jauhar — Software Engineering Internship Portfolio

Live portfolio: **[https://ascendingheat.github.io/](https://ascendingheat.github.io/)**

Bilingual (**English** + **Bahasa Indonesia**) Full-Stack Web & Systems Software Engineering portfolio, shipping:
- **Two synced 5-page A4 Typst PDFs** with native Fletcher architecture diagrams:
  - English: [`web/assets/portfolio.pdf`](web/assets/portfolio.pdf)
  - Bahasa Indonesia: [`web/assets/portfolio-id.pdf`](web/assets/portfolio-id.pdf)
- **Zero-build bilingual static web companion** (`web/`) deployed automatically to GitHub Pages via GitHub Actions.

## Structure

```text
.
├── .github/workflows/deploy-pages.yml  # Deploys web/ to GitHub Pages on push to main
├── typst/
│   ├── main.typ / main-id.typ          # English & Indonesian 5-page PDF entrypoints
│   ├── template.typ                    # Editorial theme, cards & Fletcher diagram helpers
│   ├── content/                        # English section sources
│   └── content-id/                     # Bahasa Indonesia section sources
├── web/
│   ├── index.html                      # Bilingual static portfolio page
│   ├── styles.css                      # Clean Technical Editorial stylesheet
│   ├── i18n.js                         # EN / ID translation packs
│   ├── script.js                       # Language toggle, case-study filter, scroll spy & copy email
│   └── assets/                         # Compiled EN & ID portfolio PDFs
└── build.sh                            # Rebuilds both PDFs and PNG previews
```

## Rebuild PDFs Locally

```bash
./build.sh
```
