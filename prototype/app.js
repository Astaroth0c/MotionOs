(function () {
  "use strict";

  var APPS = [
    {
      id: "settings",
      name: "Configurações",
      opens: true,
      icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="3.2"></circle><path d="M19.4 15a1.7 1.7 0 0 0 .34 1.87l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.7 1.7 0 0 0-1.87-.34 1.7 1.7 0 0 0-1 1.55V21a2 2 0 1 1-4 0v-.09a1.7 1.7 0 0 0-1.1-1.55 1.7 1.7 0 0 0-1.87.34l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.7 1.7 0 0 0 .34-1.87 1.7 1.7 0 0 0-1.55-1H3a2 2 0 1 1 0-4h.09a1.7 1.7 0 0 0 1.55-1.1 1.7 1.7 0 0 0-.34-1.87l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.7 1.7 0 0 0 1.87.34h.09a1.7 1.7 0 0 0 1-1.55V3a2 2 0 1 1 4 0v.09a1.7 1.7 0 0 0 1 1.55 1.7 1.7 0 0 0 1.87-.34l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.7 1.7 0 0 0-.34 1.87v.09a1.7 1.7 0 0 0 1.55 1H21a2 2 0 1 1 0 4h-.09a1.7 1.7 0 0 0-1.51 1z"></path></svg>'
    },
    {
      id: "files",
      name: "Arquivos",
      opens: false,
      icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path></svg>'
    },
    {
      id: "terminal",
      name: "Terminal",
      opens: false,
      icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="16" rx="2"></rect><path d="M7 9l3 3-3 3M12 15h5"></path></svg>'
    },
    {
      id: "browser",
      name: "Navegador",
      opens: false,
      icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"></circle><path d="M3 12h18M12 3a14 14 0 0 1 0 18 14 14 0 0 1 0-18z"></path></svg>'
    },
    {
      id: "editor",
      name: "Editor de texto",
      opens: false,
      icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M17 3a2.8 2.8 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5z"></path></svg>'
    },
    {
      id: "media",
      name: "Multimídia",
      opens: false,
      icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"></circle><path d="M10 8.5l6 3.5-6 3.5z"></path></svg>'
    }
  ];

  var TOAST_DELAY = 3200;
  var THEME_KEY = "motionos-theme";

  var launcher = document.getElementById("launcher");
  var launcherToggle = document.getElementById("launcher-toggle");
  var launcherGrid = document.getElementById("launcher-grid");
  var settingsWindow = document.getElementById("settings-window");
  var settingsClose = document.getElementById("settings-close");
  var settingsIcon = document.getElementById("desktop-icon-settings");
  var themeToggle = document.getElementById("theme-toggle");
  var panelTheme = document.getElementById("panel-theme");
  var toast = document.getElementById("toast");
  var clock = document.getElementById("clock");

  var toastTimer = null;
  var lastFocused = null;

  function applyTheme(theme) {
    document.documentElement.setAttribute("data-theme", theme);
    var isLight = theme === "light";
    themeToggle.setAttribute("aria-pressed", isLight ? "true" : "false");
    try {
      localStorage.setItem(THEME_KEY, theme);
    } catch (err) {
      /* armazenamento indisponível: apenas não persiste */
    }
  }

  function initialTheme() {
    var saved = null;
    try {
      saved = localStorage.getItem(THEME_KEY);
    } catch (err) {
      saved = null;
    }
    if (saved === "light" || saved === "dark") {
      return saved;
    }
    if (window.matchMedia && window.matchMedia("(prefers-color-scheme: light)").matches) {
      return "light";
    }
    return "dark";
  }

  function showToast(message) {
    toast.textContent = message;
    toast.hidden = false;
    window.clearTimeout(toastTimer);
    toastTimer = window.setTimeout(function () {
      toast.hidden = true;
    }, TOAST_DELAY);
  }

  function openLauncher() {
    launcher.hidden = false;
    launcherToggle.setAttribute("aria-expanded", "true");
  }

  function closeLauncher() {
    launcher.hidden = true;
    launcherToggle.setAttribute("aria-expanded", "false");
  }

  function toggleLauncher() {
    if (launcher.hidden) {
      openLauncher();
    } else {
      closeLauncher();
    }
  }

  function openSettings() {
    lastFocused = document.activeElement;
    settingsWindow.hidden = false;
    closeLauncher();
    settingsClose.focus();
  }

  function closeSettings() {
    settingsWindow.hidden = true;
    if (lastFocused && typeof lastFocused.focus === "function") {
      lastFocused.focus();
    }
  }

  function toggleSettings() {
    if (settingsWindow.hidden) {
      openSettings();
    } else {
      closeSettings();
    }
  }

  function buildLauncher() {
    APPS.forEach(function (app) {
      var tile = document.createElement("button");
      tile.type = "button";
      tile.className = "launcher-tile";
      tile.setAttribute("data-app", app.id);
      if (!app.opens) {
        tile.setAttribute("title", "Demonstração — não implementado no protótipo");
      }
      tile.innerHTML =
        '<span class="launcher-tile-glyph" aria-hidden="true">' + app.icon + "</span>" +
        '<span class="launcher-tile-label">' + app.name + "</span>";
      tile.addEventListener("click", function () {
        if (app.id === "settings") {
          openSettings();
          return;
        }
        showToast(app.name + ": item de demonstração — não implementado neste protótipo.");
      });
      launcherGrid.appendChild(tile);
    });
  }

  function startClock() {
    function update() {
      var now = new Date();
      clock.textContent = now.toLocaleTimeString("pt-BR", {
        hour: "2-digit",
        minute: "2-digit"
      });
      clock.setAttribute("datetime", now.toISOString());
    }
    update();
    window.setInterval(update, 15000);
  }

  launcherToggle.addEventListener("click", toggleLauncher);
  settingsIcon.addEventListener("click", toggleSettings);
  settingsClose.addEventListener("click", closeSettings);
  panelTheme.addEventListener("click", function () {
    var current = document.documentElement.getAttribute("data-theme") === "light" ? "light" : "dark";
    applyTheme(current === "light" ? "dark" : "light");
  });
  themeToggle.addEventListener("click", function () {
    var current = document.documentElement.getAttribute("data-theme") === "light" ? "light" : "dark";
    applyTheme(current === "light" ? "dark" : "light");
  });

  document.addEventListener("keydown", function (event) {
    if (event.key === "Escape") {
      if (!launcher.hidden) {
        closeLauncher();
        launcherToggle.focus();
      } else if (!settingsWindow.hidden) {
        closeSettings();
      }
    }
  });

  document.addEventListener("click", function (event) {
    if (launcher.hidden) {
      return;
    }
    var target = event.target;
    if (launcher.contains(target) || launcherToggle.contains(target)) {
      return;
    }
    closeLauncher();
  });

  buildLauncher();
  applyTheme(initialTheme());
  startClock();
})();
