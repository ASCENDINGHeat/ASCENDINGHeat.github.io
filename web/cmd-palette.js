// Lightweight Cmd+K / Ctrl+K Command Palette (zero dependencies, real actions only)

(function () {
  const TEXT = {
    en: {
      placeholder: "Jump to section, filter projects, toggle theme...",
      empty: 'No matching commands. Try "theme", "waste", "eq", or "pdf".',
      close: "ESC",
      navGroup: "Navigate",
      simGroup: "Interactive Demos",
      actionGroup: "Actions",
    },
    id: {
      placeholder: "Lompat ke bagian, filter proyek, ubah tema...",
      empty: 'Perintah tidak ditemukan. Coba "tema", "waste", "eq", atau "pdf".',
      close: "ESC",
      navGroup: "Navigasi",
      simGroup: "Demo Interaktif",
      actionGroup: "Aksi",
    },
  };

  function initPalette() {
    const backdrop = document.getElementById("cmdk-backdrop");
    const input = document.getElementById("cmdk-input");
    const list = document.getElementById("cmdk-list");
    const triggerBtns = Array.from(document.querySelectorAll("[data-cmdk-open]"));
    const closeBtn = document.getElementById("cmdk-close");

    if (!backdrop || !input || !list) return;

    let currentLang = document.documentElement.lang === "id" ? "id" : "en";
    let activeIdx = 0;
    let filtered = [];
    let lastFocused = null;

    function getCommands() {
      const isId = currentLang === "id";
      const isDark = document.documentElement.dataset.theme === "dark";
      const t = TEXT[currentLang] || TEXT.en;

      return [
        {
          id: "jump-cases",
          group: t.navGroup,
          label: isId ? "Studi Kasus Engineering" : "Engineering Case Studies",
          keywords: "case studies projects work studi kasus",
          hint: "#case-studies",
          run: () => jumpTo("#case-studies"),
        },
        {
          id: "jump-cs1",
          group: t.navGroup,
          label: "01 · Ascending PC (SvelteKit + Laravel)",
          keywords: "ascending pc marketplace midtrans laravel sveltekit",
          hint: "#cs-ascending-pc",
          run: () => focusCaseStudy("ascending-pc", "#cs-ascending-pc"),
        },
        {
          id: "jump-cs2",
          group: t.navGroup,
          label: "02 · Project ASCENDANCE (WebHID + ESP32 DSP)",
          keywords: "ascendance dac dsp eq webhid kotlin esp32 audio",
          hint: "#cs-ascendance",
          run: () => focusCaseStudy("ascendance", "#cs-ascendance"),
        },
        {
          id: "jump-cs3",
          group: t.navGroup,
          label: "03 · W.A.S.T.E. (ESP32 IoT + Flutter)",
          keywords: "waste iot mqtt ble psram flutter esp32",
          hint: "#cs-waste",
          run: () => focusCaseStudy("waste", "#cs-waste"),
        },
        {
          id: "jump-stack",
          group: t.navGroup,
          label: isId ? "Stack Teknis" : "Technical Stack",
          keywords: "stack skills languages frameworks",
          hint: "#stack",
          run: () => jumpTo("#stack"),
        },
        {
          id: "jump-contact",
          group: t.navGroup,
          label: isId ? "Kontak & Ketersediaan Magang" : "Internship Availability & Contact",
          keywords: "contact email github intern magang",
          hint: "#contact",
          run: () => jumpTo("#contact"),
        },
        {
          id: "sim-waste-failover",
          group: t.simGroup,
          label: isId ? "Simulasi: W.A.S.T.E. Wi-Fi Putus -> Failover" : "Simulate: W.A.S.T.E. Wi-Fi Drop -> Failover",
          keywords: "simulate failover mqtt ble psram waste demo",
          hint: "demo",
          run: () => {
            focusCaseStudy("waste", "#cs-waste");
            setTimeout(() => window.ARCH_SIM && window.ARCH_SIM.run("waste", "failover"), 250);
          },
        },
        {
          id: "sim-ascendance-eq",
          group: t.simGroup,
          label: isId ? "Buka Mini-Tuner EQ 10-Band (ASCENDANCE)" : "Open 10-Band Parametric EQ Tuner (ASCENDANCE)",
          keywords: "eq tuner dsp audio curve ascendance",
          hint: "demo",
          run: () => focusCaseStudy("ascendance", "#ascendance-eq"),
        },
        {
          id: "toggle-theme",
          group: t.actionGroup,
          label: isId
            ? isDark
              ? "Ubah ke Mode Terang (Editorial Light)"
              : "Ubah ke Mode Gelap (Slate Dark)"
            : isDark
              ? "Switch to Editorial Light Theme"
              : "Switch to Technical Slate Dark Theme",
          keywords: "theme dark light mode tema gelap terang",
          hint: isDark ? "light" : "dark",
          run: () => window.PORTFOLIO_UI && window.PORTFOLIO_UI.toggleTheme(),
        },
        {
          id: "toggle-lang",
          group: t.actionGroup,
          label: isId ? "Switch Language to English (EN)" : "Ganti Bahasa ke Indonesia (ID)",
          keywords: "language bahasa english indonesia en id i18n",
          hint: isId ? "EN" : "ID",
          run: () => window.PORTFOLIO_UI && window.PORTFOLIO_UI.setLang(isId ? "en" : "id"),
        },
        {
          id: "copy-email",
          group: t.actionGroup,
          label: isId ? "Salin Email (alfina.jauhar@gmail.com)" : "Copy Email (alfina.jauhar@gmail.com)",
          keywords: "copy email mailto contact salin",
          hint: "copy",
          run: () => {
            const btn = document.getElementById("copy-email-btn");
            if (btn) btn.click();
          },
        },
        {
          id: "download-pdf",
          group: t.actionGroup,
          label: isId ? "Unduh Portofolio PDF (ID)" : "Download Portfolio PDF (EN)",
          keywords: "download pdf resume cv unduh",
          hint: "PDF",
          run: () => {
            const link = document.querySelector("[data-pdf-link]");
            if (link) link.click();
          },
        },
      ];
    }

    function jumpTo(selector) {
      const target = document.querySelector(selector);
      if (target) target.scrollIntoView({ behavior: "smooth", block: "start" });
    }

    function focusCaseStudy(project, selector) {
      const allBtn = document.querySelector('.filter-btn[data-filter="all"]');
      const targetBtn = document.querySelector(`.filter-btn[data-filter="${project}"]`);
      if (targetBtn && !targetBtn.classList.contains("active") && allBtn && !allBtn.classList.contains("active")) {
        allBtn.click();
      }
      jumpTo(selector);
    }

    function render() {
      const q = input.value.trim().toLowerCase();
      const cmds = getCommands();
      filtered = q
        ? cmds.filter((c) => `${c.label} ${c.keywords} ${c.group}`.toLowerCase().includes(q))
        : cmds;

      if (activeIdx >= filtered.length) activeIdx = 0;

      list.innerHTML = "";
      if (filtered.length === 0) {
        const empty = document.createElement("div");
        empty.className = "cmdk-empty";
        empty.textContent = (TEXT[currentLang] || TEXT.en).empty;
        list.appendChild(empty);
        return;
      }

      let lastGroup = "";
      filtered.forEach((cmd, idx) => {
        if (cmd.group !== lastGroup) {
          lastGroup = cmd.group;
          const heading = document.createElement("div");
          heading.className = "cmdk-group";
          heading.textContent = cmd.group;
          list.appendChild(heading);
        }

        const btn = document.createElement("button");
        btn.type = "button";
        btn.className = "cmdk-item" + (idx === activeIdx ? " is-selected" : "");
        btn.setAttribute("role", "option");
        btn.setAttribute("aria-selected", String(idx === activeIdx));

        const lbl = document.createElement("span");
        lbl.className = "cmdk-item-label";
        lbl.textContent = cmd.label;

        const hint = document.createElement("span");
        hint.className = "cmdk-item-hint";
        hint.textContent = cmd.hint;

        btn.appendChild(lbl);
        btn.appendChild(hint);

        btn.addEventListener("mouseenter", () => {
          activeIdx = idx;
          updateSelection();
        });
        btn.addEventListener("click", () => execute(idx));

        list.appendChild(btn);
      });
    }

    function updateSelection() {
      const items = list.querySelectorAll(".cmdk-item");
      items.forEach((el, idx) => {
        const sel = idx === activeIdx;
        el.classList.toggle("is-selected", sel);
        el.setAttribute("aria-selected", String(sel));
        if (sel) el.scrollIntoView({ block: "nearest" });
      });
    }

    function execute(idx) {
      const cmd = filtered[idx];
      if (!cmd) return;
      close();
      cmd.run();
    }

    function open() {
      lastFocused = document.activeElement;
      const t = TEXT[currentLang] || TEXT.en;
      input.placeholder = t.placeholder;
      input.value = "";
      activeIdx = 0;
      backdrop.hidden = false;
      document.body.classList.add("cmdk-open");
      render();
      requestAnimationFrame(() => input.focus());
    }

    function close() {
      if (backdrop.hidden) return;
      backdrop.hidden = true;
      document.body.classList.remove("cmdk-open");
      if (lastFocused && typeof lastFocused.focus === "function") {
        lastFocused.focus();
      }
    }

    triggerBtns.forEach((btn) => btn.addEventListener("click", open));
    if (closeBtn) closeBtn.addEventListener("click", close);

    backdrop.addEventListener("click", (e) => {
      if (e.target === backdrop) close();
    });

    input.addEventListener("input", () => {
      activeIdx = 0;
      render();
    });

    input.addEventListener("keydown", (e) => {
      if (e.key === "ArrowDown") {
        e.preventDefault();
        if (filtered.length) {
          activeIdx = (activeIdx + 1) % filtered.length;
          updateSelection();
        }
      } else if (e.key === "ArrowUp") {
        e.preventDefault();
        if (filtered.length) {
          activeIdx = (activeIdx + filtered.length - 1) % filtered.length;
          updateSelection();
        }
      } else if (e.key === "Enter") {
        e.preventDefault();
        execute(activeIdx);
      } else if (e.key === "Escape") {
        e.preventDefault();
        close();
      }
    });

    document.addEventListener("keydown", (e) => {
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k") {
        e.preventDefault();
        if (backdrop.hidden) open();
        else close();
      } else if (e.key === "Escape" && !backdrop.hidden) {
        e.preventDefault();
        close();
      }
    });

    window.CMD_PALETTE = {
      open,
      close,
      setLang(lang) {
        currentLang = lang === "id" ? "id" : "en";
        if (!backdrop.hidden) render();
      },
    };
  }

  document.addEventListener("DOMContentLoaded", initPalette);
})();
