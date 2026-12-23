// Lightweight interactivity: Light/Dark theme toggle, EN/ID switcher, case-study filter, scroll spy & copy-email

document.addEventListener("DOMContentLoaded", () => {
  let currentLang = "en";
  const dict = window.PORTFOLIO_I18N || {};
  const copyBtn = document.getElementById("copy-email-btn");
  const langButtons = document.querySelectorAll(".lang-btn");
  const pdfLinks = document.querySelectorAll("[data-pdf-link]");
  const themeBtn = document.getElementById("theme-toggle-btn");

  // 0. Theme Toggle (Clean Editorial Light + Technical Slate Dark)
  function applyTheme(theme) {
    const resolved = theme === "dark" ? "dark" : "light";
    document.documentElement.dataset.theme = resolved;
    if (themeBtn) {
      themeBtn.setAttribute("aria-pressed", String(resolved === "dark"));
      themeBtn.setAttribute(
        "aria-label",
        resolved === "dark" ? "Switch to Light theme" : "Switch to Dark theme"
      );
    }
    try {
      localStorage.setItem("portfolio-theme", resolved);
    } catch {
      // Ignore storage restrictions in sandboxed webviews
    }
    if (window.EQ_TUNER && typeof window.EQ_TUNER.redraw === "function") {
      window.EQ_TUNER.redraw();
    }
  }

  try {
    const savedTheme = localStorage.getItem("portfolio-theme");
    if (savedTheme === "dark" || savedTheme === "light") {
      applyTheme(savedTheme);
    } else if (window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches) {
      applyTheme("dark");
    } else {
      applyTheme("light");
    }
  } catch {
    applyTheme("light");
  }

  if (themeBtn) {
    themeBtn.addEventListener("click", () => {
      const next = document.documentElement.dataset.theme === "dark" ? "light" : "dark";
      applyTheme(next);
    });
  }

  // 1. Bilingual Language Switcher
  function applyLanguage(lang) {
    if (!dict[lang]) return;
    currentLang = lang;
    const pack = dict[lang];

    document.documentElement.lang = lang;
    document.title = pack.pageTitle;

    document.querySelectorAll("[data-i18n]").forEach((el) => {
      const key = el.dataset.i18n;
      if (pack.text[key] !== undefined) {
        el.textContent = pack.text[key];
      }
    });

    document.querySelectorAll("[data-i18n-html]").forEach((el) => {
      const key = el.dataset.i18nHtml;
      if (pack.html[key] !== undefined) {
        el.innerHTML = pack.html[key];
      }
    });

    pdfLinks.forEach((link) => {
      link.setAttribute("href", pack.pdfHref);
      link.setAttribute("download", pack.pdfFilename);
    });

    if (copyBtn) {
      copyBtn.textContent = pack.copyEmail;
    }

    langButtons.forEach((btn) => {
      const active = btn.dataset.lang === lang;
      btn.classList.toggle("active", active);
      btn.setAttribute("aria-pressed", String(active));
    });

    if (window.ARCH_SIM && typeof window.ARCH_SIM.setLang === "function") {
      window.ARCH_SIM.setLang(lang);
    }
    if (window.EQ_TUNER && typeof window.EQ_TUNER.setLang === "function") {
      window.EQ_TUNER.setLang(lang);
    }
    if (window.CMD_PALETTE && typeof window.CMD_PALETTE.setLang === "function") {
      window.CMD_PALETTE.setLang(lang);
    }

    try {
      localStorage.setItem("portfolio-lang", lang);
    } catch {
      // Ignore storage restrictions in sandboxed webviews
    }
  }

  langButtons.forEach((btn) => {
    btn.addEventListener("click", () => applyLanguage(btn.dataset.lang));
  });

  // Restore saved preference (default: English)
  try {
    const saved = localStorage.getItem("portfolio-lang");
    if (saved === "id" || saved === "en") {
      applyLanguage(saved);
    }
  } catch {
    // Default EN already rendered in HTML
  }

  // 2. Case Study Filter Tabs
  const filterButtons = document.querySelectorAll(".filter-btn");
  const caseStudies = document.querySelectorAll(".case-study");

  filterButtons.forEach((btn) => {
    btn.addEventListener("click", () => {
      const target = btn.dataset.filter;
      filterButtons.forEach((b) => b.classList.remove("active"));
      btn.classList.add("active");

      caseStudies.forEach((card) => {
        if (target === "all" || card.dataset.project === target) {
          card.classList.remove("hidden");
        } else {
          card.classList.add("hidden");
        }
      });

      if (window.EQ_TUNER && typeof window.EQ_TUNER.redraw === "function") {
        requestAnimationFrame(() => window.EQ_TUNER.redraw());
      }
    });
  });

  // 3. Copy Email Button (in-page feedback, no alert())
  if (copyBtn) {
    copyBtn.addEventListener("click", async () => {
      const email = copyBtn.dataset.email;
      const pack = dict[currentLang] || { copyEmail: "Copy Email", copiedEmail: "Copied!" };
      try {
        await navigator.clipboard.writeText(email);
        copyBtn.textContent = pack.copiedEmail;
        setTimeout(() => {
          copyBtn.textContent = (dict[currentLang] || pack).copyEmail;
        }, 1800);
      } catch {
        copyBtn.textContent = email;
      }
    });
  }

  // 4. Active Topbar Link on Scroll
  const sections = document.querySelectorAll("section[id]");
  const navLinks = document.querySelectorAll(".nav-links a[href^='#']");

  const observer = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          const id = entry.target.getAttribute("id");
          navLinks.forEach((link) => {
            link.classList.toggle("active", link.getAttribute("href") === `#${id}`);
          });
        }
      });
    },
    { rootMargin: "-25% 0px -65% 0px" }
  );

  sections.forEach((sec) => observer.observe(sec));

  window.PORTFOLIO_UI = {
    toggleTheme() {
      const next = document.documentElement.dataset.theme === "dark" ? "light" : "dark";
      applyTheme(next);
    },
    setLang(lang) {
      applyLanguage(lang);
    },
  };
});
