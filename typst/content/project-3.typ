// Page 4: Case Study 03 — W.A.S.T.E.
#import "../template.typ": *

#project-header(
  num: "03",
  title: "W.A.S.T.E. — Dual-Transport IoT & Flutter App",
  tagline: "Dual-core ESP32-S3 smart receptacle firmware with self-healing MQTT/BLE telemetry, Octal PSRAM offline buffering, and a cross-platform Flutter companion app.",
  role: "Sole Firmware & Mobile Engineer",
  timeline: "2026",
  links: (
    (label: "GitHub", url: "https://github.com/ASCENDINGHeat/waste-trash-bin"),
    (label: "Release v1.1.0", url: "https://github.com/ASCENDINGHeat/waste-trash-bin/releases/tag/v1.1.0"),
  ),
  stack: ("Flutter 3", "Dart", "MQTT (Flespi)", "BLE GATT (NimBLE)", "C / ESP-IDF v6.1", "Octal PSRAM", "GitHub Actions"),
)

#v(5pt)

// --- Problem & Context ---
#text(font: font-mono, size: 7.8pt, weight: "bold", fill: c-accent)[PROBLEM & SYSTEM GOAL]
#v(-2pt)
Consumer smart bins commonly fail due to Wi-Fi dropouts losing telemetry, ultrasonic echo spikes misreporting fill depth, and idle servo stall current draining power. *W.A.S.T.E.* pairs fault-tolerant dual-core ESP32-S3 firmware with a *Flutter 3* companion app that automatically fails over between cloud *MQTT* and local *BLE GATT*.

#v(5pt)

// --- System Architecture Diagram (Fletcher) ---
#text(font: font-mono, size: 7.8pt, weight: "bold", fill: c-accent)[SYSTEM ARCHITECTURE]
#v(-1pt)
#arch-frame(caption: "Figure 3.1 — Dual-core sensor FSM, 256-slot PSRAM offline ring buffer, and dual-transport MQTT/BLE Flutter sync.")[
  #diagram(
    spacing: (14mm, 9mm),
    d-node((0, 0), "Sensors & Servo", sub: "PIR, HC-SR04, SG90", kind: "client"),
    d-node((1, 0), "Core 0 FSM", sub: "5-Ping Median Filter", kind: "service"),
    d-node((2, 0), "Net Manager", sub: "MQTT + NimBLE", kind: "queue"),
    d-node((3, 0), "Flutter App", sub: "Dashboard & Control", kind: "client"),
    d-node((1, 1), "Core 1 OLED", sub: "400kHz I2C, 85-Frame", kind: "service"),
    d-node((2, 1), "8MB PSRAM", sub: "256-Slot Ring Buffer", kind: "data"),

    d-edge((0, 0), (1, 0), label: "ISR / PWM"),
    d-edge((1, 0), (2, 0), label: "JSON Event"),
    d-edge((2, 0), (3, 0), label: "MQTT / BLE", marks: "<->"),
    d-edge((2, 0), (2, 1), label: "Offline Queue", marks: "<->"),
    d-edge((1, 0), (1, 1), label: "HUD State", dashed: true),
  )
]

#v(5pt)

// --- Benchmarks & Metrics ---
#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  column-gutter: 6pt,
  metric-tile("256-Slot", "PSRAM Buffer", sub: "0 lost events offline"),
  metric-tile("150 ms", "Motion Trigger", sub: "500 ms soft-close ramp"),
  metric-tile("5-Ping", "Median Filter", sub: "Rejects echo spikes"),
  metric-tile("0 mA", "Idle Servo Draw", sub: "PWM auto-detach @ 400ms"),
)

#v(6pt)

// --- API & Database Design Notes ---
#grid(
  columns: (1fr, 1fr),
  column-gutter: 10pt,
  [
    #section-title("Telemetry & Flutter Companion")
    #tight-list(
      [*Dual-Transport Failover:* Flutter dashboard (`waste_connection_service.dart`) streams JSON telemetry over *MQTT* (Flespi/EMQX/Mosquitto + LWT status) and auto-switches to *BLE GATT* (`0xFF00–0xFF06`) when offline.],
      [*Zero-Touch Provisioning:* BLE provisioning sheet configures Wi-Fi and MQTT broker credentials directly from mobile without reflashing firmware.],
      [*Remote Control & Analytics:* Supports remote `open_lid`, instant `measure_now`, runtime depth calibration (`10–30 cm`), and local historical fill-level trend charts.],
    )
  ],
  [
    #section-title("Firmware Reliability & Storage")
    #tight-list(
      [*Offline Durability:* Buffers up to 256 telemetry events in 8 MB Octal PSRAM during Wi-Fi outages and persists lifetime `open_cycles` in Flash NVS, flushing chronologically on reconnect.],
      [*Kinematics & Power Hygiene:* 5-ping median filtering rejects liner echoes; `1.5 s` PIR blanking and `400 ms` PWM auto-detach stop ghost triggers and stall current.],
      [*Decoupled Core 1 OLED:* Dedicated Core 1 task streams an 85-frame Atkinson-dithered animation from PSRAM at 15–25 FPS with zero network jitter.],
    )
  ],
)

#v(5pt)

// --- Technical Challenge & Trade-off ---
#info-panel("Key Technical Challenge & Engineering Trade-off")[
  *Preventing Telemetry Loss & Servo-Induced Ghost Loops:* Servo transients on the 5V rail initially caused false PIR re-triggers, while Wi-Fi dropouts discarded fill telemetry. I implemented a `1.5 s` PIR blanking window + `400 ms` LEDC PWM auto-detach alongside a 256-slot PSRAM ring buffer that flushes chronologically once MQTT reconnects. *Trade-off:* Stored transient offline telemetry in Octal PSRAM (persisting only cumulative counters in Flash NVS) to eliminate flash write-cycle wear while surviving multi-hour Wi-Fi outages.
]
