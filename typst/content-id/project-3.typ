// Halaman 4: Studi Kasus 03 — W.A.S.T.E.
#import "../template.typ": *

#project-header(
  num: "03",
  kicker: "STUDI KASUS",
  title: "W.A.S.T.E. — IoT Dual-Transport & Aplikasi Flutter",
  tagline: "Firmware tempat sampah pintar ESP32-S3 dual-core dengan telemetri MQTT/BLE self-healing, buffer offline Octal PSRAM, dan aplikasi pendamping Flutter lintas platform.",
  role: "Sole Firmware & Mobile Engineer",
  timeline: "2026",
  links: (
    (label: "GitHub", url: "https://github.com/ASCENDINGHeat/waste-trash-bin"),
    (label: "Rilis v1.1.0", url: "https://github.com/ASCENDINGHeat/waste-trash-bin/releases/tag/v1.1.0"),
  ),
  stack: ("Flutter 3", "Dart", "MQTT (Flespi)", "BLE GATT (NimBLE)", "C / ESP-IDF v6.1", "Octal PSRAM", "GitHub Actions"),
)

#v(5pt)

// --- Masalah & Tujuan Sistem ---
#text(font: font-mono, size: 7.8pt, weight: "bold", fill: c-accent)[MASALAH & TUJUAN SISTEM]
#v(-2pt)
Tempat sampah pintar umumnya gagal akibat putusnya Wi-Fi yang menghilangkan data telemetri, pantulan ultrasonik yang mengacaukan pembacaan kapasitas, serta arus stall servo idle yang menguras daya. *W.A.S.T.E.* memadukan firmware ESP32-S3 dual-core tahan gangguan dengan aplikasi pendamping *Flutter 3* yang otomatis berpindah antara *MQTT* cloud dan *BLE GATT* lokal.

#v(5pt)

// --- Diagram Arsitektur Sistem (Fletcher) ---
#text(font: font-mono, size: 7.8pt, weight: "bold", fill: c-accent)[ARSITEKTUR SISTEM]
#v(-1pt)
#arch-frame(caption: "Gambar 3.1 — FSM sensor dual-core, ring buffer offline PSRAM 256-slot, dan sinkronisasi Flutter dual-transport MQTT/BLE.")[
  #diagram(
    spacing: (14mm, 9mm),
    d-node((0, 0), "Sensor & Servo", sub: "PIR, HC-SR04, SG90", kind: "client"),
    d-node((1, 0), "Core 0 FSM", sub: "Filter Median 5-Ping", kind: "service"),
    d-node((2, 0), "Net Manager", sub: "MQTT + NimBLE", kind: "queue"),
    d-node((3, 0), "Aplikasi Flutter", sub: "Dashboard & Kontrol", kind: "client"),
    d-node((1, 1), "Core 1 OLED", sub: "I2C 400kHz, 85-Frame", kind: "service"),
    d-node((2, 1), "8MB PSRAM", sub: "Ring Buffer 256-Slot", kind: "data"),

    d-edge((0, 0), (1, 0), label: "ISR / PWM"),
    d-edge((1, 0), (2, 0), label: "Event JSON"),
    d-edge((2, 0), (3, 0), label: "MQTT / BLE", marks: "<->"),
    d-edge((2, 0), (2, 1), label: "Antrean Offline", marks: "<->"),
    d-edge((1, 0), (1, 1), label: "State HUD", dashed: true),
  )
]

#v(5pt)

// --- Metrik & Pencapaian ---
#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  column-gutter: 6pt,
  metric-tile("256-Slot", "Buffer PSRAM", sub: "0 event hilang saat offline"),
  metric-tile("150 ms", "Pemicu Gerak", sub: "Tutup halus 500 ms"),
  metric-tile("5-Ping", "Filter Median", sub: "Menolak spike pantulan"),
  metric-tile("0 mA", "Arus Servo Idle", sub: "PWM auto-detach @ 400ms"),
)

#v(6pt)

// --- Catatan Desain Telemetri & Firmware ---
#grid(
  columns: (1fr, 1fr),
  column-gutter: 10pt,
  [
    #section-title("Telemetri & Pendamping Flutter")
    #tight-list(
      [*Failover Dual-Transport:* Dashboard Flutter (`waste_connection_service.dart`) mengalirkan telemetri JSON lewat *MQTT* (Flespi/EMQX/Mosquitto + status LWT) dan otomatis beralih ke *BLE GATT* (`0xFF00–0xFF06`) saat offline.],
      [*Provisioning Tanpa Flash Ulang:* Lembar provisioning BLE mengonfigurasi kredensial Wi-Fi dan broker MQTT langsung dari ponsel tanpa flash ulang firmware.],
      [*Kontrol Jarak Jauh & Analitik:* Mendukung perintah `open_lid`, pembacaan instan `measure_now`, kalibrasi kedalaman runtime (`10–30 cm`), serta grafik tren kapasitas historis lokal.],
    )
  ],
  [
    #section-title("Keandalan Firmware & Penyimpanan")
    #tight-list(
      [*Ketahanan Offline:* Menampung hingga 256 event telemetri di Octal PSRAM 8 MB saat Wi-Fi terputus dan menyimpan total `open_cycles` di Flash NVS, lalu mengirim ulang berurutan saat terhubung kembali.],
      [*Kinematika & Efisiensi Daya:* Filter median 5-ping menolak pantulan plastik; blanking PIR `1,5 dtk` dan PWM auto-detach `400 ms` mencegah pemicu palsu dan arus stall.],
      [*OLED Core 1 Terpisah:* Task khusus Core 1 memutar animasi 85-frame Atkinson-dithered dari PSRAM pada 15–25 FPS tanpa jitter jaringan.],
    )
  ],
)

#v(5pt)

// --- Tantangan Teknis & Trade-off ---
#info-panel("Tantangan Teknis Utama & Trade-off Engineering")[
  *Mencegah Hilangnya Telemetri & Loop Pemicu Palsu Servo:* Lonjakan arus servo pada jalur 5V awalnya memicu ulang sensor PIR secara keliru, sementara putusnya Wi-Fi membuang data kapasitas. Saya menerapkan jendela blanking PIR `1,5 dtk` + LEDC PWM auto-detach `400 ms` bersama ring buffer PSRAM 256-slot yang dikirim ulang berurutan saat MQTT pulih. *Trade-off:* Menyimpan telemetri offline sementara di Octal PSRAM (hanya menyimpan penghitung kumulatif di Flash NVS) guna menghilangkan keausan siklus tulis flash sambil tetap bertahan melewati gangguan Wi-Fi berjam-jam.
]
