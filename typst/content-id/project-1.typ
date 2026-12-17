// Halaman 2: Studi Kasus 01 — Ascending PC
#import "../template.typ": *

#project-header(
  num: "01",
  kicker: "STUDI KASUS",
  title: "Ascending PC — Marketplace PC Multi-Vendor",
  tagline: "Marketplace hardware PC multi-vendor full-stack, konfigurator rakit PC 9-slot dengan cek kompatibilitas (Simulasi PC), dan pembayaran Midtrans Snap.",
  role: "Full-Stack Engineer",
  timeline: "2026",
  links: (
    (label: "GitHub", url: "https://github.com/ASCENDINGHeat/ascending-pc"),
    (label: "Dok. Arsitektur", url: "https://github.com/ASCENDINGHeat/ascending-pc/blob/main/docs/ARCHITECTURE.md"),
  ),
  stack: ("SvelteKit 2", "Svelte 5", "Laravel 12", "Tailwind CSS v4", "PostgreSQL", "Sanctum", "Midtrans Snap", "Docker"),
)

#v(5pt)

// --- Masalah & Tujuan Sistem ---
#text(font: font-mono, size: 7.8pt, weight: "bold", fill: c-accent)[MASALAH & TUJUAN SISTEM]
#v(-2pt)
Merakit PC kustom dari berbagai penjual terpisah membutuhkan verifikasi kompatibilitas komponen (soket CPU dan generasi RAM) sekaligus pemecahan satu pembayaran pembeli ke beberapa pengiriman vendor. *Ascending PC* menyatukan konfigurator PC interaktif 9-slot (*Simulasi PC*), portal vendor mandiri, dan pemecahan pesanan multi-vendor otomatis berbasis Midtrans Snap.

#v(5pt)

// --- Diagram Arsitektur Sistem (Fletcher) ---
#text(font: font-mono, size: 7.8pt, weight: "bold", fill: c-accent)[ARSITEKTUR SISTEM]
#v(-1pt)
#arch-frame(caption: "Gambar 1.1 — Storefront SvelteKit, API Laravel Sanctum, pemecahan pesanan relasional, dan alur webhook Midtrans Snap.")[
  #diagram(
    spacing: (14mm, 11mm),
    d-node((0, 0), "SvelteKit 2 UI", sub: "Svelte 5 + Stores", kind: "client"),
    d-node((1, 0), "Laravel 12 API", sub: "Sanctum + REST", kind: "service"),
    d-node((2, 0), "PostgreSQL", sub: "12 Migrasi / ORM", kind: "data"),
    d-node((3, 0), "Midtrans Snap", sub: "Payment Gateway", kind: "client"),
    d-node((1, 1), "Public Storage", sub: "Gambar Produk", kind: "data"),
    d-node((2, 1), "Webhook Route", sub: "Verifikasi SHA-512", kind: "service"),

    d-edge((0, 0), (1, 0), label: "REST"),
    d-edge((0, 0), (1, 1), label: "Multipart", dashed: true),
    d-edge((1, 0), (2, 0), label: "Eloquent"),
    d-edge((1, 0), (3, 0), label: "Snap Token", bend: 26deg),
    d-edge((3, 0), (2, 1), label: "POST"),
    d-edge((2, 1), (2, 0), label: "Sync"),
  )
]

#v(5pt)

// --- Metrik & Pencapaian ---
#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  column-gutter: 6pt,
  metric-tile("9-Slot", "Konfigurator PC", sub: "AM4/AM5/LGA1700 + DDR4/5"),
  metric-tile("12", "Migrasi DB", sub: "8 domain + Sanctum/core"),
  metric-tile("SHA-512", "Auth Webhook", sub: "Verifikasi callback Midtrans"),
  metric-tile("4-Svc", "Stack Docker", sub: "DB, API, Web, Gateway + CI"),
)

#v(6pt)

// --- Catatan Desain API & Basis Data ---
#grid(
  columns: (1fr, 1fr),
  column-gutter: 10pt,
  [
    #section-title("API & Checkout Multi-Vendor")
    #tight-list(
      [*Bearer Auth & RBAC:* Laravel Sanctum mengamankan endpoint `/api/*` dengan registrasi vendor mandiri (`/api/vendor/register`) dan CRUD produk khusus per vendor.],
      [*Pemecahan Pesanan:* Satu checkout pembeli membentuk satu `ParentOrder` yang otomatis dipisah per penjual menjadi `VendorOrder` (`pending → processing → shipped → delivered`) beserta pelacakan komisi.],
      [*Webhook Pembayaran:* Menghasilkan token Midtrans Snap di server dan memproses notifikasi asinkron melalui `POST /api/midtrans-callback` dengan verifikasi tanda tangan SHA-512.],
    )
  ],
  [
    #section-title("Basis Data & Desain Frontend")
    #tight-list(
      [*Skema Relasional + JSON:* Memodelkan `users`, `vendors`, `products`, `cart`, `wishlists`, `parent_orders`, `vendor_orders`, `order_items`, dan `payouts`, dengan spesifikasi hardware pada kolom JSON `details`.],
      [*Svelte 5 State Stores:* Store reaktif (`auth`, `user`, `cart`, `wishlist`) menangani checkout selektif di `CartDrawer`, validasi stok, dan tambah keranjang massal dari *Simulasi PC*.],
      [*CI/CD Terkontainerisasi:* Docker Compose multi-layanan (`db`, `backend`, `frontend`, `gateway`) dengan GitHub Actions yang membangun dan mempublikasikan image ke GHCR.],
    )
  ],
)

#v(5pt)

// --- Tantangan Teknis & Trade-off ---
#info-panel("Tantangan Teknis Utama & Trade-off Engineering")[
  *Memisahkan Penyelesaian Pembayaran dari Pengiriman Multi-Penjual:* Satu checkout dapat berisi komponen dari beberapa vendor dengan jadwal kirim berbeda. Memisahkan `ParentOrder` (siklus pembayaran) dari `VendorOrder` + `OrderItem` (pemenuhan & pencairan per penjual) menjaga pembaruan webhook Midtrans tetap atomik sambil memberi kendali penuh pada tiap penjual. *Trade-off:* Menyimpan atribut soket CPU dan generasi RAM di kolom JSON `details` terstruktur alih-alih 10 tabel EAV per kategori — menyederhanakan migrasi dan CRUD sekaligus tetap mendukung filter kompatibilitas *Simulasi PC*.
]
