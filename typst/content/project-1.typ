// Page 2: Case Study 01 — Ascending PC
#import "../template.typ": *

#project-header(
  num: "01",
  title: "Ascending PC — Multi-Vendor PC Marketplace",
  tagline: "Full-stack multi-vendor PC hardware marketplace, 9-slot compatibility-checked PC Builder (Simulasi PC), and Midtrans Snap payment platform.",
  role: "Full-Stack Engineer",
  timeline: "2026",
  links: (
    (label: "GitHub", url: "https://github.com/ASCENDINGHeat/ascending-pc"),
    (label: "Architecture Docs", url: "https://github.com/ASCENDINGHeat/ascending-pc/blob/main/docs/ARCHITECTURE.md"),
  ),
  stack: ("SvelteKit 2", "Svelte 5", "Laravel 12", "Tailwind CSS v4", "PostgreSQL", "Sanctum", "Midtrans Snap", "Docker"),
)

#v(5pt)

// --- Problem & Context ---
#text(font: font-mono, size: 7.8pt, weight: "bold", fill: c-accent)[PROBLEM & SYSTEM GOAL]
#v(-2pt)
Building a custom PC across independent sellers requires verifying component compatibility (CPU sockets and RAM generations) while cleanly splitting a single buyer payment across multiple vendor shipments. *Ascending PC* unifies a 9-slot interactive PC configurator (*Simulasi PC*), self-service vendor portals, and automated multi-vendor order splitting backed by Midtrans Snap.

#v(5pt)

// --- System Architecture Diagram (Fletcher) ---
#text(font: font-mono, size: 7.8pt, weight: "bold", fill: c-accent)[SYSTEM ARCHITECTURE]
#v(-1pt)
#arch-frame(caption: "Figure 1.1 — SvelteKit storefront, Laravel Sanctum API, relational order splitting, and Midtrans Snap webhook flow.")[
  #diagram(
    spacing: (14mm, 11mm),
    d-node((0, 0), "SvelteKit 2 UI", sub: "Svelte 5 + Stores", kind: "client"),
    d-node((1, 0), "Laravel 12 API", sub: "Sanctum + REST", kind: "service"),
    d-node((2, 0), "PostgreSQL", sub: "12 Migrations / ORM", kind: "data"),
    d-node((3, 0), "Midtrans Snap", sub: "Payment Gateway", kind: "client"),
    d-node((1, 1), "Public Storage", sub: "Product Images", kind: "data"),
    d-node((2, 1), "Webhook Route", sub: "SHA-512 Verify", kind: "service"),

    d-edge((0, 0), (1, 0), label: "REST"),
    d-edge((0, 0), (1, 1), label: "Multipart", dashed: true),
    d-edge((1, 0), (2, 0), label: "Eloquent"),
    d-edge((1, 0), (3, 0), label: "Snap Token", bend: 26deg),
    d-edge((3, 0), (2, 1), label: "POST"),
    d-edge((2, 1), (2, 0), label: "Sync"),
  )
]

#v(5pt)

// --- Benchmarks & Metrics ---
#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  column-gutter: 6pt,
  metric-tile("9-Slot", "PC Configurator", sub: "AM4/AM5/LGA1700 + DDR4/5"),
  metric-tile("12", "DB Migrations", sub: "8 domain + Sanctum/core"),
  metric-tile("SHA-512", "Webhook Auth", sub: "Midtrans callback verify"),
  metric-tile("4-Svc", "Docker Stack", sub: "DB, API, Web, Gateway + CI"),
)

#v(6pt)

// --- API & Database Design Notes ---
#grid(
  columns: (1fr, 1fr),
  column-gutter: 10pt,
  [
    #section-title("API & Multi-Vendor Checkout")
    #tight-list(
      [*Bearer Auth & RBAC:* Laravel Sanctum secures `/api/*` endpoints with self-service vendor onboarding (`/api/vendor/register`) and vendor-scoped product CRUD.],
      [*Order Splitting:* Single buyer checkout creates one `ParentOrder` automatically partitioned by seller into `VendorOrder` groups (`pending → processing → shipped → delivered`) with commission tracking.],
      [*Payment Webhooks:* Generates Midtrans Snap tokens server-side and processes asynchronous payment notifications via `POST /api/midtrans-callback` with SHA-512 signature checks.],
    )
  ],
  [
    #section-title("Database & Frontend Design")
    #tight-list(
      [*Relational + JSON Schema:* Modeled `users`, `vendors`, `products`, `cart`, `wishlists`, `parent_orders`, `vendor_orders`, `order_items`, and `payouts`, storing hardware specs in structured JSON `details`.],
      [*Svelte 5 State Stores:* Reactive client stores (`auth`, `user`, `cart`, `wishlist`) drive selective `CartDrawer` checkout, stock checks, and bulk add-to-cart from *Simulasi PC*.],
      [*Containerized CI/CD:* Multi-service Docker Compose (`db`, `backend`, `frontend`, `gateway`) with GitHub Actions building and publishing GHCR images.],
    )
  ],
)

#v(5pt)

// --- Technical Challenge & Trade-off ---
#info-panel("Key Technical Challenge & Engineering Trade-off")[
  *Decoupling Payment Settlement from Multi-Seller Fulfillment:* A single checkout can contain components from several vendors, each shipping on a different timeline. Separating `ParentOrder` (payment lifecycle) from `VendorOrder` + `OrderItem` (per-seller fulfillment & payouts) kept Midtrans webhook updates atomic while letting each seller manage their own queue. *Trade-off:* Stored CPU socket and RAM generation attributes in a structured JSON `details` column rather than 10 category-specific EAV tables — simplifying migrations and product CRUD while still powering strict PC Builder compatibility filters.
]
