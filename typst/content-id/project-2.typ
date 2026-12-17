// Halaman 3: Studi Kasus 02 — Project ASCENDANCE
#import "../template.typ": *

#project-header(
  num: "02",
  kicker: "STUDI KASUS",
  title: "Project ASCENDANCE — Tuner WebHID & USB DAC",
  tagline: "Ekosistem audio lintas platform yang memadukan tuner live React WebHID dan aplikasi Android Kotlin Jetpack Compose dengan firmware USB DAC/DSP dual-core ESP32-S3.",
  role: "Sole Systems & Full-Stack Engineer",
  timeline: "2026",
  links: (
    (label: "GitHub", url: "https://github.com/ASCENDINGHeat/ascendance-esp32-dac"),
    (label: "Arsitektur", url: "https://github.com/ASCENDINGHeat/ascendance-esp32-dac/blob/main/docs/reference/architecture.md"),
  ),
  stack: ("React", "Vite", "WebHID API", "Kotlin", "Jetpack Compose", "C / ESP-IDF v6.1", "esp-dsp SIMD", "GitHub Actions"),
)

#v(5pt)

// --- Masalah & Tujuan Sistem ---
#text(font: font-mono, size: 7.8pt, weight: "bold", fill: c-accent)[MASALAH & TUJUAN SISTEM]
#v(-2pt)
DSP audio perangkat keras sering mengunci pengaturan EQ pada driver desktop khusus OS atau menu tombol putar yang rumit. *ASCENDANCE* mengubah ESP32-S3 dan DAC TI PCM5102A menjadi USB DAC 24-bit/48 kHz tanpa driver dengan tuning DSP parametrik langsung bebas klik lewat satu kabel USB-C dari aplikasi browser *React WebHID* maupun pendamping Android *Kotlin Compose*.

#v(5pt)

// --- Diagram Arsitektur Sistem (Fletcher) ---
#text(font: font-mono, size: 7.8pt, weight: "bold", fill: c-accent)[ARSITEKTUR SISTEM]
#v(-1pt)
#arch-frame(caption: "Gambar 2.1 — Kontrol lintas platform WebHID & Android USB-C yang terhubung ke firmware DSP dual-core ESP32-S3.")[
  #diagram(
    spacing: (14mm, 10mm),
    d-node((0, 0), "WebHID Tuner", sub: "Aplikasi React + Vite", kind: "client"),
    d-node((0, 1), "Aplikasi Android", sub: "Kotlin + Compose", kind: "client"),
    d-node((1, 0.5), "USB-C Stack", sub: "UAC1 + HID Ctrl", kind: "queue"),
    d-node((2, 0), "ESP32 Core 0", sub: "OLED, FFT, HID", kind: "service"),
    d-node((2, 1), "ESP32 Core 1", sub: "DSP 10-Band + I2S", kind: "service"),
    d-node((3, 0), "Flash NVS", sub: "8 Preset Pengguna", kind: "data"),
    d-node((3, 1), "PCM5102A DAC", sub: "Amp TDA1308", kind: "data"),

    d-edge((0, 0), (1, 0.5), label: "WebHID", marks: "<->"),
    d-edge((0, 1), (1, 0.5), label: "USB-C", marks: "<->"),
    d-edge((1, 0.5), (2, 0), label: "HID"),
    d-edge((1, 0.5), (2, 1), label: "PCM"),
    d-edge((2, 0), (3, 0), label: "Simpan"),
    d-edge((2, 0), (2, 1), label: "Xfade"),
    d-edge((2, 1), (3, 1), label: "I2S"),
  )
]

#v(5pt)

// --- Metrik & Pencapaian ---
#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  column-gutter: 6pt,
  metric-tile("24-bit", "USB Audio UAC1", sub: "Stereo 44,1 & 48,0 kHz"),
  metric-tile("10-Band", "EQ Dual-Mono", sub: "Sub-bass float64 + SIMD"),
  metric-tile("15 ms", "Xfade Bebas Klik", sub: "Pratinjau slider langsung"),
  metric-tile("8 Slot", "Preset Hardware", sub: "Tuning tanpa aus flash"),
)

#v(6pt)

// --- Catatan Desain Klien & Firmware ---
#grid(
  columns: (1fr, 1fr),
  column-gutter: 10pt,
  [
    #section-title("Klien WebHID & Android")
    #tight-list(
      [*Tuner WebHID Satu File:* Aplikasi React + Vite modular dibundel menjadi satu file HTML siap offline dengan kurva EQ langsung, impor AutoEQ/APO `.txt`/`.json`, dan unggah impuls FIR `.wav`.],
      [*Pendamping USB Android:* Aplikasi native Kotlin + Jetpack Compose (`com.ascendance.dac`) menyediakan grafik EQ sentuh/pinch dan bypass A/B tanpa memutus audio sistem.],
      [*Paritas Protokol Biner:* Vektor uji HID bersama (`docs/protocol/hid_vectors.json`) memastikan kompatibilitas byte-exact antara firmware, WebHID, dan Android.],
    )
  ],
  [
    #section-title("Firmware Dual-Core & DSP")
    #tight-list(
      [*Isolasi Core:* Menempatkan USB HID, spektrum FFT 1024-pt (10 FPS), UI OLED SSD1306, dan NVS di Core 0; mendedikasikan Core 1 khusus untuk DSP audio real-time dan DMA I2S.],
      [*Rantai DSP Presisi:* Memadukan biquad sub-bass `float64` (\<120 Hz), filter PIE SIMD `esp-dsp`, FIR 256-tap, crossfeed BS2B, limiter true-peak (`-0.5 dBFS`), dan dither TPDF 24-bit.],
      [*Rilis Otomatis:* GitHub Actions mengompilasi firmware ESP-IDF, bundel WebHID satu file, dan APK Android pada setiap rilis.],
    )
  ],
)

#v(5pt)

// --- Tantangan Teknis & Trade-off ---
#info-panel("Tantangan Teknis Utama & Trade-off Engineering")[
  *Tuning Langsung Bebas Glitch Tanpa Keausan Flash:* Menggeser slider EQ di WebHID atau Android mengirim pembaruan parameter cepat saat audio sedang diputar. Saya memisahkan state RAM volatil *Preview Live* (menggunakan crossfading koefisien 15 ms untuk mencegah bunyi klik) dari penyimpanan eksplisit *Save to DAC* ke NVS. *Trade-off:* Memilih Asynchronous USB Audio Class 1.0 (24-bit/48 kHz, paket isokron 294-byte + feedback 10.14 PI+EMA) agar muat dalam FIFO DWC2 1.024-byte ESP32-S3 dan menjamin plug-and-play tanpa driver lintas OS dibanding UAC2.
]
