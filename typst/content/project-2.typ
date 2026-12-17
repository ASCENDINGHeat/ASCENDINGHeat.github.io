// Page 3: Case Study 02 — Project ASCENDANCE
#import "../template.typ": *

#project-header(
  num: "02",
  title: "Project ASCENDANCE — WebHID Tuner & USB DAC",
  tagline: "Cross-platform audio ecosystem pairing a React WebHID live tuner and Kotlin Jetpack Compose Android app with dual-core ESP32-S3 USB DAC/DSP firmware.",
  role: "Sole Systems & Full-Stack Engineer",
  timeline: "2026",
  links: (
    (label: "GitHub", url: "https://github.com/ASCENDINGHeat/ascendance-esp32-dac"),
    (label: "Architecture", url: "https://github.com/ASCENDINGHeat/ascendance-esp32-dac/blob/main/docs/reference/architecture.md"),
  ),
  stack: ("React", "Vite", "WebHID API", "Kotlin", "Jetpack Compose", "C / ESP-IDF v6.1", "esp-dsp SIMD", "GitHub Actions"),
)

#v(5pt)

// --- Problem & Context ---
#text(font: font-mono, size: 7.8pt, weight: "bold", fill: c-accent)[PROBLEM & SYSTEM GOAL]
#v(-2pt)
Hardware audio DSPs often lock EQ tuning behind OS-specific desktop drivers or tedious rotary menus. *ASCENDANCE* turns an ESP32-S3 and TI PCM5102A DAC into a driverless 24-bit/48 kHz USB DAC with live, click-free parametric DSP tuning over a single USB-C cable from both a zero-install *React WebHID* browser app and a native *Kotlin Compose* Android companion.

#v(5pt)

// --- System Architecture Diagram (Fletcher) ---
#text(font: font-mono, size: 7.8pt, weight: "bold", fill: c-accent)[SYSTEM ARCHITECTURE]
#v(-1pt)
#arch-frame(caption: "Figure 2.1 — Cross-platform WebHID & Android USB-C control planes coupled to dual-core ESP32-S3 DSP firmware.")[
  #diagram(
    spacing: (14mm, 10mm),
    d-node((0, 0), "WebHID Tuner", sub: "React + Vite App", kind: "client"),
    d-node((0, 1), "Android App", sub: "Kotlin + Compose", kind: "client"),
    d-node((1, 0.5), "USB-C Stack", sub: "UAC1 + HID Ctrl", kind: "queue"),
    d-node((2, 0), "ESP32 Core 0", sub: "OLED, FFT, HID", kind: "service"),
    d-node((2, 1), "ESP32 Core 1", sub: "10-Band DSP + I2S", kind: "service"),
    d-node((3, 0), "Flash NVS", sub: "8 User Presets", kind: "data"),
    d-node((3, 1), "PCM5102A DAC", sub: "TDA1308 Amp", kind: "data"),

    d-edge((0, 0), (1, 0.5), label: "WebHID", marks: "<->"),
    d-edge((0, 1), (1, 0.5), label: "USB-C", marks: "<->"),
    d-edge((1, 0.5), (2, 0), label: "HID"),
    d-edge((1, 0.5), (2, 1), label: "PCM"),
    d-edge((2, 0), (3, 0), label: "Save"),
    d-edge((2, 0), (2, 1), label: "Xfade"),
    d-edge((2, 1), (3, 1), label: "I2S"),
  )
]

#v(5pt)

// --- Benchmarks & Metrics ---
#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  column-gutter: 6pt,
  metric-tile("24-bit", "USB Audio UAC1", sub: "44.1 & 48.0 kHz stereo"),
  metric-tile("10-Band", "Dual-Mono EQ", sub: "float64 sub-bass + SIMD"),
  metric-tile("15 ms", "Click-Free Xfade", sub: "Live slider preview"),
  metric-tile("8 Slots", "Hardware Presets", sub: "Zero flash wear tuning"),
)

#v(6pt)

// --- API & Database Design Notes ---
#grid(
  columns: (1fr, 1fr),
  column-gutter: 10pt,
  [
    #section-title("WebHID & Android Clients")
    #tight-list(
      [*Single-File WebHID Tuner:* Modular React + Vite app bundles into one offline-ready HTML file with live EQ curves, AutoEQ/APO `.txt`/`.json` import, and FIR `.wav` impulse upload.],
      [*Android USB Companion:* Native Kotlin + Jetpack Compose app (`com.ascendance.dac`) provides touch/pinch EQ graphing and A/B bypass without interrupting system audio.],
      [*Binary Protocol Parity:* Shared HID test vectors (`docs/protocol/hid_vectors.json`) enforce byte-exact compatibility across firmware, WebHID, and Android.],
    )
  ],
  [
    #section-title("Dual-Core Firmware & DSP")
    #tight-list(
      [*Core Isolation:* Pinned USB HID, 1024-pt FFT spectrum (10 FPS), SSD1306 OLED UI, and NVS persistence to Core 0; dedicated Core 1 to real-time audio DSP and I2S DMA.],
      [*Precision DSP Chain:* Combines `float64` sub-bass biquads (\<120 Hz), `esp-dsp` PIE SIMD filters, 256-tap FIR, BS2B crossfeed, true-peak limiter (`-0.5 dBFS`), and 24-bit TPDF dither.],
      [*Automated Releases:* GitHub Actions builds ESP-IDF firmware, single-file WebHID bundle, and Android APK on every release.],
    )
  ],
)

#v(5pt)

// --- Technical Challenge & Trade-off ---
#info-panel("Key Technical Challenge & Engineering Trade-off")[
  *Zero-Glitch Live Tuning Without Flash Wear:* Dragging EQ sliders in WebHID or Android streams rapid parameter updates while audio is playing. I decoupled volatile RAM *Preview Live* state (using 15 ms coefficient crossfading to eliminate clicks) from explicit *Save to DAC* NVS commits. *Trade-off:* Targeted Asynchronous USB Audio Class 1.0 (24-bit/48 kHz, 294-byte isochronous packets + 10.14 PI+EMA feedback) to fit ESP32-S3's 1,024-byte DWC2 FIFO and guarantee driverless plug-and-play across OSes rather than UAC2's higher sample rates.
]
