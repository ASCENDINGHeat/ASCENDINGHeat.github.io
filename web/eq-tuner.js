// Live 10-Band Parametric EQ Mini-Tuner for Case Study 02 (Project ASCENDANCE)
// Real RBJ peaking biquad frequency response math (48 kHz) + optional Web Audio preview.

(function () {
  const FS = 48000;
  const MIN_FREQ = 20;
  const MAX_FREQ = 20000;
  const MIN_DB = -12;
  const MAX_DB = 12;

  const BAND_FREQS = [31, 62, 125, 250, 500, 1000, 2000, 4000, 8000, 16000];
  const BAND_Q = 1.4;

  const PRESETS = {
    flat: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    harman: [4.2, 3.8, 1.5, -0.8, -0.5, 0.2, 1.8, 2.6, 1.8, 0.4],
    vshape: [5.5, 4.0, 1.5, -1.5, -2.8, -2.0, 0.5, 3.2, 4.5, 3.0],
    subbass: [7.5, 5.2, 2.0, 0, 0, 0, 0, 0.5, 0.5, 0],
  };

  const LABELS = {
    en: {
      title: "LIVE DSP MINI-TUNER · 10-BAND PARAMETRIC EQ",
      audioOff: "Audio Preview: Off",
      audioOn: "Audio Preview: On",
      audioErr: "Audio unavailable",
      reset: "Reset",
      hint: "Drag any band handle or use Up/Down arrows when focused",
      specs: "24-bit / 48 kHz · float64 sub-bass (<120 Hz) · esp-dsp SIMD · True-Peak -0.5 dBFS",
    },
    id: {
      title: "MINI-TUNER DSP LIVE · EQ PARAMETRIK 10-BAND",
      audioOff: "Pratinjau Audio: Mati",
      audioOn: "Pratinjau Audio: Aktif",
      audioErr: "Audio tidak tersedia",
      reset: "Reset",
      hint: "Geser titik band atau gunakan panah Atas/Bawah saat fokus",
      specs: "24-bit / 48 kHz · sub-bass float64 (<120 Hz) · esp-dsp SIMD · True-Peak -0.5 dBFS",
    },
  };

  // RBJ Peaking EQ biquad magnitude response in dB at frequency f
  function biquadMagDb(f, fc, gainDb, Q) {
    if (Math.abs(gainDb) < 0.01) return 0;
    const A = Math.pow(10, gainDb / 40);
    const w0 = (2 * Math.PI * fc) / FS;
    const cosw0 = Math.cos(w0);
    const alpha = Math.sin(w0) / (2 * Q);

    const b0 = 1 + alpha * A;
    const b1 = -2 * cosw0;
    const b2 = 1 - alpha * A;
    const a0 = 1 + alpha / A;
    const a1 = -2 * cosw0;
    const a2 = 1 - alpha / A;

    const w = (2 * Math.PI * f) / FS;
    const cw = Math.cos(w);
    const c2w = Math.cos(2 * w);
    const sw = Math.sin(w);
    const s2w = Math.sin(2 * w);

    const numRe = b0 + b1 * cw + b2 * c2w;
    const numIm = -(b1 * sw + b2 * s2w);
    const denRe = a0 + a1 * cw + a2 * c2w;
    const denIm = -(a1 * sw + a2 * s2w);

    const magSq = (numRe * numRe + numIm * numIm) / (denRe * denRe + denIm * denIm);
    return 10 * Math.log10(Math.max(magSq, 1e-12));
  }

  function formatFreq(f) {
    return f >= 1000 ? `${f / 1000} kHz` : `${f} Hz`;
  }

  function initEqTuner() {
    const root = document.getElementById("ascendance-eq");
    if (!root) return;

    const canvas = root.querySelector(".eq-canvas");
    const ctx = canvas ? canvas.getContext("2d") : null;
    if (!canvas || !ctx) return;

    const titleEl = root.querySelector(".eq-title");
    const readoutEl = root.querySelector(".eq-readout");
    const hintEl = root.querySelector(".eq-hint");
    const specsEl = root.querySelector(".eq-specs");
    const presetBtns = Array.from(root.querySelectorAll(".eq-preset-btn"));
    const audioBtn = root.querySelector(".eq-audio-btn");
    const resetBtn = root.querySelector(".eq-reset-btn");

    let currentLang = document.documentElement.lang === "id" ? "id" : "en";
    let gains = [...PRESETS.harman];
    let selectedBand = 1; // 62 Hz
    let draggingBand = -1;

    // Optional Web Audio pink-noise preview through 10 real BiquadFilterNodes
    let audioCtx = null;
    let audioGain = null;
    let filterNodes = [];
    let audioOn = false;

    function syncAudioFilters() {
      if (!audioCtx || filterNodes.length !== BAND_FREQS.length) return;
      const now = audioCtx.currentTime;
      filterNodes.forEach((node, i) => {
        node.gain.setTargetAtTime(gains[i], now, 0.015); // 15 ms crossfade-like smoothing
      });
    }

    function stopAudio() {
      audioOn = false;
      if (audioGain && audioCtx) {
        audioGain.gain.setTargetAtTime(0, audioCtx.currentTime, 0.02);
      }
      if (audioCtx && audioCtx.state === "running") {
        audioCtx.suspend().catch(() => {});
      }
      updateAudioBtnLabel();
    }

    function toggleAudio() {
      const L = LABELS[currentLang] || LABELS.en;
      if (audioOn) {
        stopAudio();
        return;
      }

      const AudioCtx = window.AudioContext || window.webkitAudioContext;
      if (!AudioCtx) {
        if (audioBtn) {
          const span = audioBtn.querySelector("span");
          if (span) span.textContent = L.audioErr;
          audioBtn.disabled = true;
        }
        return;
      }

      try {
        if (!audioCtx) {
          audioCtx = new AudioCtx();
          // 2-second looping Paul Kellet pink noise buffer
          const len = audioCtx.sampleRate * 2;
          const buffer = audioCtx.createBuffer(1, len, audioCtx.sampleRate);
          const out = buffer.getChannelData(0);
          let b0 = 0, b1 = 0, b2 = 0, b3 = 0, b4 = 0, b5 = 0, b6 = 0;
          for (let i = 0; i < len; i++) {
            const white = Math.random() * 2 - 1;
            b0 = 0.99886 * b0 + white * 0.0555179;
            b1 = 0.99332 * b1 + white * 0.0750759;
            b2 = 0.96900 * b2 + white * 0.1538520;
            b3 = 0.86650 * b3 + white * 0.3104856;
            b4 = 0.55000 * b4 + white * 0.5329522;
            b5 = -0.7616 * b5 - white * 0.0168980;
            out[i] = (b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362) * 0.04;
            b6 = white * 0.115926;
          }

          const src = audioCtx.createBufferSource();
          src.buffer = buffer;
          src.loop = true;

          filterNodes = BAND_FREQS.map((freq, i) => {
            const f = audioCtx.createBiquadFilter();
            f.type = "peaking";
            f.frequency.value = freq;
            f.Q.value = BAND_Q;
            f.gain.value = gains[i];
            return f;
          });

          audioGain = audioCtx.createGain();
          audioGain.gain.value = 0;

          let chain = src;
          filterNodes.forEach((f) => {
            chain.connect(f);
            chain = f;
          });
          chain.connect(audioGain);
          audioGain.connect(audioCtx.destination);
          src.start();
        }

        audioCtx.resume().then(() => {
          audioOn = true;
          syncAudioFilters();
          audioGain.gain.setTargetAtTime(0.35, audioCtx.currentTime, 0.03);
          updateAudioBtnLabel();
        });
      } catch {
        stopAudio();
      }
    }

    function updateAudioBtnLabel() {
      if (!audioBtn) return;
      const L = LABELS[currentLang] || LABELS.en;
      const span = audioBtn.querySelector("span");
      if (span) span.textContent = audioOn ? L.audioOn : L.audioOff;
      audioBtn.classList.toggle("active", audioOn);
      audioBtn.setAttribute("aria-pressed", String(audioOn));
    }

    function updateReadout() {
      if (!readoutEl) return;
      const f = formatFreq(BAND_FREQS[selectedBand]);
      const g = gains[selectedBand];
      const sign = g >= 0 ? "+" : "";
      readoutEl.textContent = `BAND ${selectedBand + 1} · ${f} · ${sign}${g.toFixed(1)} dB · Q ${BAND_Q}`;
    }

    function getPlotGeometry(w, h) {
      const pad = { left: 38, right: 16, top: 16, bottom: 26 };
      return {
        pad,
        pw: w - pad.left - pad.right,
        ph: h - pad.top - pad.bottom,
      };
    }

    function freqToX(f, geom) {
      const ratio = (Math.log10(f) - Math.log10(MIN_FREQ)) / (Math.log10(MAX_FREQ) - Math.log10(MIN_FREQ));
      return geom.pad.left + ratio * geom.pw;
    }

    function dbToY(db, geom) {
      const ratio = (MAX_DB - db) / (MAX_DB - MIN_DB);
      return geom.pad.top + ratio * geom.ph;
    }

    function yToDb(y, geom) {
      const ratio = (y - geom.pad.top) / geom.ph;
      const db = MAX_DB - ratio * (MAX_DB - MIN_DB);
      return Math.max(MIN_DB, Math.min(MAX_DB, Math.round(db * 2) / 2));
    }

    function draw() {
      const dpr = window.devicePixelRatio || 1;
      const rect = canvas.getBoundingClientRect();
      const w = Math.max(280, Math.round(rect.width));
      const h = Math.round(rect.height) || 190;
      if (canvas.width !== w * dpr || canvas.height !== h * dpr) {
        canvas.width = w * dpr;
        canvas.height = h * dpr;
      }
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

      const cs = getComputedStyle(document.documentElement);
      const isDark = document.documentElement.dataset.theme === "dark";
      const accent = cs.getPropertyValue("--accent").trim() || (isDark ? "#38bdf8" : "#1d4ed8");
      const gridColor = isDark ? "rgba(148, 163, 184, 0.14)" : "rgba(15, 23, 42, 0.08)";
      const zeroColor = isDark ? "rgba(148, 163, 184, 0.32)" : "rgba(15, 23, 42, 0.2)";
      const textColor = cs.getPropertyValue("--subtle").trim() || "#64748b";
      const handleBg = isDark ? "#0b1120" : "#ffffff";

      ctx.clearRect(0, 0, w, h);
      const geom = getPlotGeometry(w, h);

      // Horizontal dB grid lines
      ctx.font = '10px "JetBrains Mono", "DejaVu Sans Mono", monospace';
      ctx.textAlign = "right";
      ctx.textBaseline = "middle";
      [-12, -6, 0, 6, 12].forEach((db) => {
        const y = dbToY(db, geom);
        ctx.beginPath();
        ctx.moveTo(geom.pad.left, y);
        ctx.lineTo(w - geom.pad.right, y);
        ctx.strokeStyle = db === 0 ? zeroColor : gridColor;
        ctx.lineWidth = db === 0 ? 1.2 : 1;
        ctx.stroke();

        ctx.fillStyle = textColor;
        ctx.fillText(db > 0 ? `+${db}` : `${db}`, geom.pad.left - 6, y);
      });

      // Vertical frequency grid lines
      const ticks = [31, 62, 125, 250, 500, 1000, 2000, 4000, 8000, 16000];
      ctx.textAlign = "center";
      ctx.textBaseline = "top";
      ticks.forEach((f, idx) => {
        const x = freqToX(f, geom);
        ctx.beginPath();
        ctx.moveTo(x, geom.pad.top);
        ctx.lineTo(x, h - geom.pad.bottom);
        ctx.strokeStyle = gridColor;
        ctx.lineWidth = 1;
        ctx.stroke();

        // On narrow mobile screens, skip every other label to prevent overlap
        if (w < 460 && idx % 2 === 1) return;
        ctx.fillStyle = textColor;
        ctx.fillText(f >= 1000 ? `${f / 1000}k` : `${f}`, x, h - geom.pad.bottom + 7);
      });

      // Composite frequency response curve
      const samples = 140;
      const pts = [];
      for (let i = 0; i <= samples; i++) {
        const t = i / samples;
        const f = MIN_FREQ * Math.pow(MAX_FREQ / MIN_FREQ, t);
        let totalDb = 0;
        for (let b = 0; b < BAND_FREQS.length; b++) {
          totalDb += biquadMagDb(f, BAND_FREQS[b], gains[b], BAND_Q);
        }
        const clamped = Math.max(MIN_DB, Math.min(MAX_DB, totalDb));
        pts.push({ x: freqToX(f, geom), y: dbToY(clamped, geom) });
      }

      // Soft area fill under curve relative to 0 dB
      const zeroY = dbToY(0, geom);
      ctx.beginPath();
      ctx.moveTo(pts[0].x, zeroY);
      pts.forEach((p) => ctx.lineTo(p.x, p.y));
      ctx.lineTo(pts[pts.length - 1].x, zeroY);
      ctx.closePath();
      ctx.fillStyle = isDark ? "rgba(56, 189, 248, 0.12)" : "rgba(29, 78, 216, 0.08)";
      ctx.fill();

      // Main EQ response line
      ctx.beginPath();
      pts.forEach((p, i) => (i === 0 ? ctx.moveTo(p.x, p.y) : ctx.lineTo(p.x, p.y)));
      ctx.strokeStyle = accent;
      ctx.lineWidth = 2.2;
      ctx.lineJoin = "round";
      ctx.stroke();

      // Interactive band handles
      BAND_FREQS.forEach((f, i) => {
        const x = freqToX(f, geom);
        const y = dbToY(gains[i], geom);
        const isSel = i === selectedBand;

        ctx.beginPath();
        ctx.arc(x, y, isSel ? 6.5 : 4.5, 0, Math.PI * 2);
        ctx.fillStyle = isSel ? accent : handleBg;
        ctx.fill();
        ctx.lineWidth = 2;
        ctx.strokeStyle = accent;
        ctx.stroke();
      });
    }

    function findNearestBand(clientX, clientY) {
      const rect = canvas.getBoundingClientRect();
      const x = clientX - rect.left;
      const y = clientY - rect.top;
      const geom = getPlotGeometry(rect.width, rect.height);
      let best = -1;
      let bestDist = 36;
      BAND_FREQS.forEach((f, i) => {
        const bx = freqToX(f, geom);
        const by = dbToY(gains[i], geom);
        const d = Math.hypot(x - bx, y - by);
        if (d < bestDist) {
          bestDist = d;
          best = i;
        }
      });
      return best;
    }

    function updateBandFromPointer(clientY) {
      if (draggingBand < 0) return;
      const rect = canvas.getBoundingClientRect();
      const geom = getPlotGeometry(rect.width, rect.height);
      gains[draggingBand] = yToDb(clientY - rect.top, geom);
      presetBtns.forEach((b) => {
        b.classList.remove("active");
        b.setAttribute("aria-pressed", "false");
      });
      updateReadout();
      syncAudioFilters();
      draw();
    }

    canvas.addEventListener("pointerdown", (e) => {
      const band = findNearestBand(e.clientX, e.clientY);
      if (band >= 0) {
        selectedBand = band;
        draggingBand = band;
        canvas.setPointerCapture(e.pointerId);
        updateBandFromPointer(e.clientY);
      }
    });

    canvas.addEventListener("pointermove", (e) => {
      if (draggingBand >= 0) {
        updateBandFromPointer(e.clientY);
      }
    });

    const endDrag = () => {
      draggingBand = -1;
    };
    canvas.addEventListener("pointerup", endDrag);
    canvas.addEventListener("pointercancel", endDrag);

    // Keyboard control on focused canvas: Left/Right selects band, Up/Down adjusts dB
    canvas.addEventListener("keydown", (e) => {
      if (e.key === "ArrowLeft") {
        e.preventDefault();
        selectedBand = (selectedBand + BAND_FREQS.length - 1) % BAND_FREQS.length;
      } else if (e.key === "ArrowRight") {
        e.preventDefault();
        selectedBand = (selectedBand + 1) % BAND_FREQS.length;
      } else if (e.key === "ArrowUp") {
        e.preventDefault();
        gains[selectedBand] = Math.min(MAX_DB, gains[selectedBand] + 0.5);
      } else if (e.key === "ArrowDown") {
        e.preventDefault();
        gains[selectedBand] = Math.max(MIN_DB, gains[selectedBand] - 0.5);
      } else {
        return;
      }
      updateReadout();
      syncAudioFilters();
      draw();
    });

    function applyPreset(name) {
      if (!PRESETS[name]) return;
      gains = [...PRESETS[name]];
      presetBtns.forEach((b) => {
        const active = b.dataset.preset === name;
        b.classList.toggle("active", active);
        b.setAttribute("aria-pressed", String(active));
      });
      updateReadout();
      syncAudioFilters();
      draw();
    }

    presetBtns.forEach((btn) => {
      btn.addEventListener("click", () => applyPreset(btn.dataset.preset));
    });
    if (resetBtn) {
      resetBtn.addEventListener("click", () => applyPreset("flat"));
    }
    if (audioBtn) {
      audioBtn.addEventListener("click", toggleAudio);
    }

    document.addEventListener("visibilitychange", () => {
      if (document.hidden && audioOn) stopAudio();
    });

    function updateLang(lang) {
      currentLang = lang === "id" ? "id" : "en";
      const L = LABELS[currentLang] || LABELS.en;
      if (titleEl) titleEl.textContent = L.title;
      if (hintEl) hintEl.textContent = L.hint;
      if (specsEl) specsEl.textContent = L.specs;
      if (resetBtn) resetBtn.textContent = L.reset;
      updateAudioBtnLabel();
    }

    if ("ResizeObserver" in window) {
      new ResizeObserver(() => draw()).observe(canvas);
    } else {
      window.addEventListener("resize", draw);
    }

    updateLang(currentLang);
    updateReadout();
    draw();

    window.EQ_TUNER = {
      redraw: draw,
      setLang: updateLang,
    };
  }

  document.addEventListener("DOMContentLoaded", initEqTuner);
})();
