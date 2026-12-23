// Interactive Architecture Diagrams + Live Packet Simulation (zero dependencies)
// Drives all 3 case study SVGs with 2 scenarios each, clickable/keyboard nodes,
// semantic states, docked telemetry inspector, and EN/ID live localization.

(function () {
  const prefersReducedMotion = () =>
    window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  const UI_STRINGS = {
    en: {
      simLabel: "FLOW SIMULATOR",
      replay: "Replay",
      idleHint: "Click any node to inspect or run a scenario",
      inspectBadge: "NODE INSPECT",
      runningBadge: "RUNNING",
      doneBadge: "COMPLETE",
      failoverBadge: "FAILOVER",
      hopOf: (i, n) => `HOP ${i}/${n}`,
    },
    id: {
      simLabel: "SIMULATOR ALUR",
      replay: "Ulangi",
      idleHint: "Klik node mana saja untuk inspeksi atau jalankan skenario",
      inspectBadge: "INSPEKSI NODE",
      runningBadge: "BERJALAN",
      doneBadge: "SELESAI",
      failoverBadge: "FAILOVER",
      hopOf: (i, n) => `TAHAP ${i}/${n}`,
    },
  };

  const DIAGRAMS = {
    "ascending-pc": {
      defaultScenario: "checkout",
      nodes: {
        ui: {
          title: "SvelteKit 2 UI",
          spec: "Svelte 5 · Reactive Stores",
          en: "Runs the 9-slot Simulasi PC configurator, CartDrawer, and selective multi-vendor checkout.",
          id: "Menjalankan konfigurator Simulasi PC 9-slot, CartDrawer, dan checkout multi-vendor selektif.",
        },
        api: {
          title: "Laravel 12 API",
          spec: "Sanctum Bearer · REST",
          en: "Validates stock & component compatibility, enforces vendor RBAC, and partitions buyer carts.",
          id: "Memvalidasi stok & kompatibilitas komponen, menegakkan RBAC vendor, dan memecah keranjang pembeli.",
        },
        db: {
          title: "PostgreSQL",
          spec: "12 Migrations · JSON specs",
          en: "Stores ParentOrder, per-seller VendorOrder records, payouts, and JSON hardware specs.",
          id: "Menyimpan ParentOrder, catatan VendorOrder per penjual, payout, dan spesifikasi hardware JSON.",
        },
        midtrans: {
          title: "Midtrans Snap",
          spec: "Payment Gateway",
          en: "Issues Snap payment tokens server-side and dispatches async settlement webhooks.",
          id: "Menerbitkan token pembayaran Snap di sisi server dan mengirim webhook settlement asinkron.",
        },
        storage: {
          title: "Public Storage",
          spec: "Multipart Product Assets",
          en: "Serves uploaded vendor product imagery directly to the SvelteKit storefront.",
          id: "Menyajikan gambar produk unggahan vendor langsung ke storefront SvelteKit.",
        },
        webhook: {
          title: "Webhook Route",
          spec: "POST /api/midtrans-callback",
          en: "Verifies SHA-512 Midtrans signatures before reconciling ParentOrder payment status.",
          id: "Memverifikasi tanda tangan SHA-512 Midtrans sebelum menyinkronkan status ParentOrder.",
        },
      },
      scenarios: {
        checkout: {
          label: { en: "Checkout & Split", id: "Checkout & Split" },
          tone: "normal",
          steps: [
            {
              edge: "e-ui-api",
              from: "ui",
              to: "api",
              tone: "normal",
              payload: "POST /api/checkout · Sanctum Bearer",
              en: "Buyer submits selected CartDrawer items from Simulasi PC to Laravel API.",
              id: "Pembeli mengirim item CartDrawer terpilih dari Simulasi PC ke Laravel API.",
            },
            {
              edge: "e-api-db",
              from: "api",
              to: "db",
              tone: "normal",
              payload: "TX: 1 ParentOrder -> N VendorOrder[]",
              en: "Atomically splits a single buyer checkout into independent per-seller VendorOrder rows.",
              id: "Memecah satu checkout pembeli secara atomik menjadi baris VendorOrder terpisah per penjual.",
            },
            {
              edge: "e-api-midtrans",
              from: "api",
              to: "midtrans",
              tone: "verified",
              payload: "Snap Token · gross_amount synced",
              en: "Requests a Midtrans Snap token for the unified ParentOrder total and returns it to UI.",
              id: "Meminta token Midtrans Snap untuk total ParentOrder terpadu dan mengembalikannya ke UI.",
            },
          ],
        },
        webhook: {
          label: { en: "Webhook Verify", id: "Verifikasi Webhook" },
          tone: "verified",
          steps: [
            {
              edge: "e-midtrans-webhook",
              from: "midtrans",
              to: "webhook",
              tone: "normal",
              payload: "POST /api/midtrans-callback",
              en: "Midtrans pushes async settlement notification once buyer completes payment.",
              id: "Midtrans mengirim notifikasi settlement asinkron setelah pembeli menyelesaikan pembayaran.",
            },
            {
              edge: "e-webhook-db",
              from: "webhook",
              to: "db",
              tone: "verified",
              payload: "SHA-512 Verified · status: paid",
              en: "Validates SHA-512 signature and atomically unlocks seller VendorOrders for processing.",
              id: "Memvalidasi tanda tangan SHA-512 dan membuka VendorOrder penjual untuk diproses secara atomik.",
            },
          ],
        },
      },
    },

    ascendance: {
      defaultScenario: "live-eq",
      nodes: {
        webhid: {
          title: "WebHID Tuner",
          spec: "React + Vite · Single-File",
          en: "Zero-install browser tuner streaming live parametric EQ updates and AutoEQ/FIR imports.",
          id: "Tuner browser tanpa instalasi yang mengalirkan pembaruan EQ parametrik langsung dan impor AutoEQ/FIR.",
        },
        android: {
          title: "Android App",
          spec: "Kotlin + Jetpack Compose",
          en: "Native USB-OTG companion with touch/pinch EQ graphing and A/B bypass without interrupting audio.",
          id: "Pendamping USB-OTG native dengan grafik EQ sentuh/pinch dan bypass A/B tanpa memutus audio.",
        },
        usbc: {
          title: "USB-C Stack",
          spec: "UAC1 24-bit/48 kHz + HID",
          en: "Driverless asynchronous USB Audio Class 1.0 (294-byte isochronous packets) plus HID control plane.",
          id: "USB Audio Class 1.0 asinkron tanpa driver (paket isokron 294-byte) ditambah jalur kontrol HID.",
        },
        core0: {
          title: "ESP32 Core 0",
          spec: "HID, 1024-pt FFT, OLED",
          en: "Handles USB HID parsing, 10 FPS OLED spectrum UI, and Flash NVS preset persistence.",
          id: "Menangani parsing USB HID, UI spektrum OLED 10 FPS, dan penyimpanan preset Flash NVS.",
        },
        core1: {
          title: "ESP32 Core 1",
          spec: "10-Band DSP · float64 + SIMD",
          en: "Dedicated real-time audio core running float64 sub-bass biquads, esp-dsp SIMD, and 256-tap FIR.",
          id: "Core audio real-time khusus yang menjalankan biquad sub-bass float64, esp-dsp SIMD, dan FIR 256-tap.",
        },
        nvs: {
          title: "Flash NVS",
          spec: "8 User Preset Slots",
          en: "Commits presets only on explicit Save to DAC commands, avoiding flash write-cycle wear.",
          id: "Menyimpan preset hanya saat perintah Save to DAC eksplisit, mencegah keausan siklus tulis flash.",
        },
        dac: {
          title: "PCM5102A DAC",
          spec: "I2S DMA · TDA1308 Amp",
          en: "Converts 24-bit TPDF-dithered I2S audio to analog output protected by a -0.5 dBFS limiter.",
          id: "Mengonversi audio I2S 24-bit TPDF-dithered ke output analog dengan limiter true-peak -0.5 dBFS.",
        },
      },
      scenarios: {
        "live-eq": {
          label: { en: "Live EQ Preview", id: "Pratinjau EQ Live" },
          tone: "normal",
          steps: [
            {
              edge: "e-webhid-usb",
              from: "webhid",
              to: "usbc",
              tone: "normal",
              payload: "HID Report 0x04 · RAM Preview",
              en: "Dragging an EQ slider streams a binary HID packet over USB-C without touching flash.",
              id: "Menggeser slider EQ mengirim paket biner HID lewat USB-C tanpa menulis ke flash.",
            },
            {
              edge: "e-usb-core0",
              from: "usbc",
              to: "core0",
              tone: "normal",
              payload: "HID Parser -> Biquad Coeffs",
              en: "Core 0 validates the binary vector and stages new biquad coefficients in volatile RAM.",
              id: "Core 0 memvalidasi vektor biner dan menyiapkan koefisien biquad baru di RAM volatil.",
            },
            {
              edge: "e-core0-core1",
              from: "core0",
              to: "core1",
              tone: "normal",
              payload: "15 ms Coefficient Crossfade",
              en: "Core 1 crossfades active DSP filters over 15 ms for click-free live slider preview.",
              id: "Core 1 melakukan crossfade filter DSP selama 15 ms untuk pratinjau slider bebas klik.",
            },
            {
              edge: "e-core1-dac",
              from: "core1",
              to: "dac",
              tone: "verified",
              payload: "I2S DMA · 24-bit / 48 kHz",
              en: "Streams dithered PCM over I2S DMA to PCM5102A DAC with zero dropouts.",
              id: "Mengalirkan PCM ter-dither lewat DMA I2S ke DAC PCM5102A tanpa dropout.",
            },
          ],
        },
        "save-preset": {
          label: { en: "Save Preset (Android)", id: "Simpan Preset (Android)" },
          tone: "verified",
          steps: [
            {
              edge: "e-android-usb",
              from: "android",
              to: "usbc",
              tone: "normal",
              payload: "USB-OTG HID · COMMIT_SLOT(2)",
              en: "Android Compose app sends an explicit Save to DAC command over USB-C.",
              id: "Aplikasi Android Compose mengirim perintah Save to DAC eksplisit lewat USB-C.",
            },
            {
              edge: "e-usb-core0",
              from: "usbc",
              to: "core0",
              tone: "normal",
              payload: "Core 0 NVS Commit Handler",
              en: "Core 0 serializes the active 10-band state outside the Core 1 audio interrupt path.",
              id: "Core 0 menserialisasi state 10-band aktif di luar jalur interupsi audio Core 1.",
            },
            {
              edge: "e-core0-nvs",
              from: "core0",
              to: "nvs",
              tone: "verified",
              payload: "Flash NVS · Slot 2 Persisted",
              en: "Writes preset atomically to Flash NVS so tuning survives power cycles.",
              id: "Menulis preset secara atomik ke Flash NVS agar konfigurasi tetap tersimpan saat daya mati.",
            },
          ],
        },
      },
    },

    waste: {
      defaultScenario: "mqtt-online",
      nodes: {
        sensors: {
          title: "Sensors & Servo",
          spec: "PIR, HC-SR04, SG90 PWM",
          en: "150 ms PIR motion trigger, ultrasonic fill depth, 500 ms soft-close, and 400 ms PWM auto-detach.",
          id: "Pemicu gerak PIR 150 ms, kedalaman ultrasonik, tutup halus 500 ms, dan PWM auto-detach 400 ms.",
        },
        core0: {
          title: "Core 0 FSM",
          spec: "5-Ping Median · 1.5 s Blanking",
          en: "Rejects liner echo spikes with a 5-ping median filter and blocks servo-rail PIR ghost loops.",
          id: "Menolak spike pantulan dengan filter median 5-ping dan mencegah pemicu palsu PIR dari servo.",
        },
        net: {
          title: "Net Manager",
          spec: "MQTT (Flespi) + NimBLE GATT",
          en: "Streams JSON telemetry over MQTT and fails over to local BLE GATT (0xFF00-0xFF06) when offline.",
          id: "Mengalirkan telemetri JSON lewat MQTT dan otomatis berpindah ke BLE GATT (0xFF00-0xFF06) saat offline.",
        },
        flutter: {
          title: "Flutter App",
          spec: "Dual-Transport Dashboard",
          en: "Displays live fill analytics, remote open_lid / measure_now controls, and BLE provisioning.",
          id: "Menampilkan analitik kapasitas langsung, kontrol open_lid / measure_now, dan provisioning BLE.",
        },
        oled: {
          title: "Core 1 OLED",
          spec: "400 kHz I2C · 85-Frame HUD",
          en: "Streams an Atkinson-dithered animation from PSRAM at 15-25 FPS decoupled from network stalls.",
          id: "Memutar animasi Atkinson-dithered 85-frame dari PSRAM pada 15-25 FPS terpisah dari jitter jaringan.",
        },
        psram: {
          title: "8MB PSRAM",
          spec: "256-Slot Offline Ring Buffer",
          en: "Buffers up to 256 telemetry events during Wi-Fi outages and flushes chronologically on reconnect.",
          id: "Menampung hingga 256 event telemetri saat Wi-Fi putus dan mengirim ulang berurutan saat pulih.",
        },
      },
      scenarios: {
        "mqtt-online": {
          label: { en: "MQTT Online", id: "MQTT Online" },
          tone: "normal",
          steps: [
            {
              edge: "e-sens-core0",
              from: "sensors",
              to: "core0",
              tone: "normal",
              payload: "ISR/PWM · 5-Ping Median",
              en: "PIR triggers lid cycle; HC-SR04 captures 5-ping median fill depth before PWM detaches.",
              id: "PIR memicu buka tutup; HC-SR04 mengambil kedalaman median 5-ping sebelum PWM dilepas.",
            },
            {
              edge: "e-core0-oled",
              from: "core0",
              to: "oled",
              tone: "normal",
              payload: "HUD State -> Core 1 I2C",
              en: "Updates Core 1 OLED status frame independently without blocking sensor timing.",
              id: "Memperbarui frame status OLED Core 1 secara independen tanpa menghambat timing sensor.",
            },
            {
              edge: "e-core0-net",
              from: "core0",
              to: "net",
              tone: "normal",
              payload: "JSON Telemetry · fill_pct",
              en: "Publishes structured fill-level and cycle-count payload to Net Manager.",
              id: "Mengirim payload kapasitas dan jumlah siklus terstruktur ke Net Manager.",
            },
            {
              edge: "e-net-flutter",
              from: "net",
              to: "flutter",
              tone: "verified",
              payload: "MQTT Broker · QoS 1 Synced",
              en: "Flutter dashboard receives real-time cloud telemetry over MQTT.",
              id: "Dashboard Flutter menerima telemetri cloud real-time melalui MQTT.",
            },
          ],
        },
        failover: {
          label: { en: "Wi-Fi Drop -> Failover", id: "Wi-Fi Putus -> Failover" },
          tone: "failover",
          steps: [
            {
              edge: "e-core0-net",
              from: "core0",
              to: "net",
              tone: "failover",
              droppedEdge: "e-net-flutter",
              payload: "MQTT LOST · LWT Triggered",
              en: "Wi-Fi drops during telemetry push; Net Manager detects lost MQTT broker link.",
              id: "Wi-Fi terputus saat kirim telemetri; Net Manager mendeteksi koneksi broker MQTT hilang.",
            },
            {
              edge: "e-net-psram",
              from: "net",
              to: "psram",
              tone: "failover",
              droppedEdge: "e-net-flutter",
              payload: "PSRAM Ring[0..255] · Queued",
              en: "Spills event into 8 MB Octal PSRAM ring buffer (zero flash wear, 0 lost events).",
              id: "Menyimpan event ke ring buffer Octal PSRAM 8 MB (tanpa aus flash, 0 event hilang).",
            },
            {
              edge: "e-net-flutter",
              from: "net",
              to: "flutter",
              tone: "verified",
              payload: "BLE GATT 0xFF01 · Failover Active",
              en: "Flutter auto-switches to local NimBLE GATT so live control and telemetry continue offline.",
              id: "Flutter otomatis beralih ke NimBLE GATT lokal agar kontrol dan telemetri tetap jalan offline.",
            },
          ],
        },
      },
    },
  };

  let currentLang = document.documentElement.lang === "id" ? "id" : "en";
  const instances = new Map();

  function getStrings() {
    return UI_STRINGS[currentLang] || UI_STRINGS.en;
  }

  function initDiagram(box) {
    const id = box.dataset.archSim;
    const config = DIAGRAMS[id];
    const svg = box.querySelector("svg");
    if (!config || !svg) return;

    // Create SVG packet layer once
    const svgNS = "http://www.w3.org/2000/svg";
    let packetLayer = svg.querySelector(".arch-packet-layer");
    if (!packetLayer) {
      packetLayer = document.createElementNS(svgNS, "g");
      packetLayer.setAttribute("class", "arch-packet-layer");
      svg.appendChild(packetLayer);
    }

    const packetDot = document.createElementNS(svgNS, "circle");
    packetDot.setAttribute("r", "5");
    packetDot.setAttribute("class", "arch-packet");
    packetDot.setAttribute("opacity", "0");
    packetLayer.appendChild(packetDot);

    const statusDot = box.querySelector(".arch-status-dot");
    const simLabelEl = box.querySelector(".arch-sim-label");
    const replayBtn = box.querySelector(".arch-replay-btn");
    const scenarioBtns = Array.from(box.querySelectorAll(".arch-scenario-btn"));
    const telemetryBar = box.querySelector(".arch-telemetry");
    const telBadge = box.querySelector(".arch-tel-badge");
    const telPayload = box.querySelector(".arch-tel-payload");
    const telText = box.querySelector(".arch-tel-text");
    const telHint = box.querySelector(".arch-tel-hint");
    const nodeEls = Array.from(svg.querySelectorAll("[data-node]"));
    const edgeEls = Array.from(svg.querySelectorAll("[data-edge]"));

    let activeScenarioKey = config.defaultScenario;
    let rafId = null;
    let timerId = null;
    let runToken = 0;
    let lastState = { mode: "idle" };

    function clearVisuals() {
      if (rafId) cancelAnimationFrame(rafId);
      if (timerId) clearTimeout(timerId);
      rafId = null;
      timerId = null;
      packetDot.setAttribute("opacity", "0");
      packetDot.classList.remove("tone-normal", "tone-verified", "tone-failover");
      nodeEls.forEach((n) => n.classList.remove("is-active", "is-source", "is-verified", "is-failover"));
      edgeEls.forEach((e) => e.classList.remove("is-active", "is-verified", "is-failover", "is-dropped"));
      if (statusDot) {
        statusDot.classList.remove("is-running", "is-failover");
      }
    }

    function setTelemetry(tone, badge, payload, text) {
      if (!telemetryBar) return;
      telemetryBar.dataset.tone = tone || "idle";
      if (telBadge) telBadge.textContent = badge || "";
      if (telPayload) {
        telPayload.textContent = payload || "";
        telPayload.hidden = !payload;
      }
      if (telText) telText.textContent = text || "";
    }

    function updateLocalizedLabels() {
      const s = getStrings();
      if (simLabelEl) simLabelEl.textContent = s.simLabel;
      if (replayBtn) {
        const labelSpan = replayBtn.querySelector("span");
        if (labelSpan) labelSpan.textContent = s.replay;
        replayBtn.setAttribute("aria-label", `${s.replay}: ${config.scenarios[activeScenarioKey].label[currentLang]}`);
      }
      if (telHint) telHint.textContent = s.idleHint;
      scenarioBtns.forEach((btn) => {
        const sc = config.scenarios[btn.dataset.scenario];
        if (sc) btn.textContent = sc.label[currentLang];
      });

      if (lastState.mode === "idle") {
        setTelemetry("idle", s.simLabel, "", s.idleHint);
      } else if (lastState.mode === "inspect") {
        const nodeInfo = config.nodes[lastState.nodeKey];
        if (nodeInfo) {
          setTelemetry("normal", s.inspectBadge, `${nodeInfo.title} · ${nodeInfo.spec}`, nodeInfo[currentLang]);
        }
      } else if (lastState.mode === "step") {
        const sc = config.scenarios[lastState.scenarioKey];
        const step = sc && sc.steps[lastState.stepIndex];
        if (step) {
          const prefix = sc.tone === "failover" ? `${s.failoverBadge} · ` : "";
          setTelemetry(
            step.tone,
            `${prefix}${s.hopOf(lastState.stepIndex + 1, sc.steps.length)}`,
            step.payload,
            step[currentLang]
          );
        }
      }
    }

    function highlightNode(nodeKey) {
      runToken++;
      clearVisuals();
      const nodeEl = svg.querySelector(`[data-node="${nodeKey}"]`);
      const nodeInfo = config.nodes[nodeKey];
      if (!nodeEl || !nodeInfo) return;
      nodeEl.classList.add("is-active");
      lastState = { mode: "inspect", nodeKey };
      const s = getStrings();
      setTelemetry("normal", s.inspectBadge, `${nodeInfo.title} · ${nodeInfo.spec}`, nodeInfo[currentLang]);
    }

    function animatePacketAlong(edgeEl, durationMs, tone, token, onDone) {
      if (!edgeEl || typeof edgeEl.getTotalLength !== "function" || prefersReducedMotion()) {
        timerId = setTimeout(() => {
          if (token === runToken) onDone();
        }, prefersReducedMotion() ? 650 : durationMs);
        return;
      }

      const len = edgeEl.getTotalLength();
      const start = performance.now();
      packetDot.classList.remove("tone-normal", "tone-verified", "tone-failover");
      packetDot.classList.add(`tone-${tone || "normal"}`);
      packetDot.setAttribute("opacity", "1");

      function frame(now) {
        if (token !== runToken) return;
        const progress = Math.min(1, (now - start) / durationMs);
        const eased = progress < 0.5 ? 2 * progress * progress : 1 - Math.pow(-2 * progress + 2, 2) / 2;
        const pt = edgeEl.getPointAtLength(len * eased);
        packetDot.setAttribute("cx", pt.x.toFixed(1));
        packetDot.setAttribute("cy", pt.y.toFixed(1));
        if (progress < 1) {
          rafId = requestAnimationFrame(frame);
        } else {
          packetDot.setAttribute("opacity", "0");
          onDone();
        }
      }
      rafId = requestAnimationFrame(frame);
    }

    function runScenario(scenarioKey) {
      const sc = config.scenarios[scenarioKey];
      if (!sc) return;
      activeScenarioKey = scenarioKey;
      runToken++;
      const token = runToken;
      clearVisuals();

      scenarioBtns.forEach((btn) => {
        const isCurrent = btn.dataset.scenario === scenarioKey;
        btn.classList.toggle("active", isCurrent);
        btn.classList.toggle("tone-failover", isCurrent && sc.tone === "failover");
        btn.setAttribute("aria-pressed", String(isCurrent));
      });

      if (statusDot) {
        statusDot.classList.add("is-running");
        if (sc.tone === "failover") statusDot.classList.add("is-failover");
      }

      let idx = 0;

      function nextStep() {
        if (token !== runToken) return;
        if (idx >= sc.steps.length) {
          if (statusDot) statusDot.classList.remove("is-running");
          return;
        }

        const step = sc.steps[idx];
        nodeEls.forEach((n) => n.classList.remove("is-active", "is-source", "is-verified", "is-failover"));
        edgeEls.forEach((e) => e.classList.remove("is-active", "is-verified", "is-failover", "is-dropped"));

        if (step.droppedEdge) {
          const dropEl = svg.querySelector(`[data-edge="${step.droppedEdge}"]`);
          if (dropEl) dropEl.classList.add("is-dropped");
        }

        const fromEl = svg.querySelector(`[data-node="${step.from}"]`);
        const toEl = svg.querySelector(`[data-node="${step.to}"]`);
        const edgeEl = svg.querySelector(`[data-edge="${step.edge}"]`);

        if (fromEl) fromEl.classList.add("is-source");
        if (edgeEl) edgeEl.classList.add("is-active", `is-${step.tone}`);

        lastState = { mode: "step", scenarioKey, stepIndex: idx };
        const s = getStrings();
        const prefix = sc.tone === "failover" ? `${s.failoverBadge} · ` : "";
        setTelemetry(
          step.tone,
          `${prefix}${s.hopOf(idx + 1, sc.steps.length)}`,
          step.payload,
          step[currentLang]
        );

        animatePacketAlong(edgeEl, 780, step.tone, token, () => {
          if (token !== runToken) return;
          if (toEl) toEl.classList.add("is-active", `is-${step.tone}`);
          idx++;
          timerId = setTimeout(nextStep, 680);
        });
      }

      nextStep();
    }

    // Bind scenario buttons & replay
    scenarioBtns.forEach((btn) => {
      btn.addEventListener("click", () => runScenario(btn.dataset.scenario));
    });
    if (replayBtn) {
      replayBtn.addEventListener("click", () => runScenario(activeScenarioKey));
    }

    // Bind clickable + keyboard-accessible SVG nodes
    nodeEls.forEach((nodeEl) => {
      const key = nodeEl.dataset.node;
      const info = config.nodes[key];
      nodeEl.setAttribute("tabindex", "0");
      nodeEl.setAttribute("role", "button");
      if (info) {
        nodeEl.setAttribute("aria-label", `${info.title}: ${info.spec}`);
      }
      nodeEl.addEventListener("click", () => highlightNode(key));
      nodeEl.addEventListener("keydown", (e) => {
        if (e.key === "Enter" || e.key === " ") {
          e.preventDefault();
          highlightNode(key);
        }
      });
    });

    updateLocalizedLabels();

    // Auto-play once on first scroll into view (skipped if prefers-reduced-motion)
    let autoPlayed = false;
    if ("IntersectionObserver" in window && !prefersReducedMotion()) {
      const io = new IntersectionObserver(
        (entries) => {
          entries.forEach((entry) => {
            if (entry.isIntersecting && !autoPlayed) {
              autoPlayed = true;
              io.disconnect();
              runScenario(config.defaultScenario);
            }
          });
        },
        { threshold: 0.45 }
      );
      io.observe(box);
    }

    instances.set(id, {
      runScenario,
      updateLocalizedLabels,
    });
  }

  document.addEventListener("DOMContentLoaded", () => {
    document.querySelectorAll("[data-arch-sim]").forEach(initDiagram);
  });

  window.ARCH_SIM = {
    setLang(lang) {
      currentLang = lang === "id" ? "id" : "en";
      instances.forEach((inst) => inst.updateLocalizedLabels());
    },
    run(diagramId, scenarioKey) {
      const inst = instances.get(diagramId);
      if (inst) inst.runScenario(scenarioKey);
    },
  };
})();
