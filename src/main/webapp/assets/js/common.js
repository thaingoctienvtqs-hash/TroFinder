(function () {
  "use strict";

  function initNavToggle() {
    var toggle = document.querySelector("[data-tf-nav-toggle]");
    var nav = document.getElementById("tf-primary-nav");
    if (!toggle || !nav) {
      return;
    }

    function setOpen(open) {
      nav.classList.toggle("is-open", open);
      toggle.setAttribute("aria-expanded", open ? "true" : "false");
    }

    toggle.addEventListener("click", function () {
      var expanded = toggle.getAttribute("aria-expanded") === "true";
      setOpen(!expanded);
    });

    document.addEventListener("keydown", function (event) {
      if (event.key === "Escape" && nav.classList.contains("is-open")) {
        setOpen(false);
        toggle.focus();
      }
    });

    document.addEventListener("click", function (event) {
      if (nav.classList.contains("is-open") && !nav.contains(event.target) && !toggle.contains(event.target)) {
        setOpen(false);
      }
    });
  }

  function getFocusable(container) {
    var selector = 'a[href], button:not([disabled]), input:not([disabled]):not([type="hidden"]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])';
    var nodes = container.querySelectorAll(selector);
    var visible = [];
    nodes.forEach(function (el) {
      var style = window.getComputedStyle(el);
      if (style.display !== "none" && style.visibility !== "hidden" && el.getClientRects().length > 0) {
        visible.push(el);
      }
    });
    return visible;
  }

  function initSidebarDrawer() {
    var openBtn = document.querySelector("[data-tf-sidebar-toggle]");
    var sidebar = document.getElementById("tf-workspace-sidebar");
    var backdrop = document.querySelector("[data-tf-sidebar-backdrop]");
    var closeBtn = document.querySelector("[data-tf-sidebar-close]");
    var workspaceMain = document.querySelector(".tf-workspace-main");
    var skipLink = document.querySelector(".tf-skip-link");
    if (!openBtn || !sidebar || !backdrop) {
      return;
    }

    var desktopQuery = window.matchMedia ? window.matchMedia("(min-width: 1024px)") : null;

    function isDesktop() {
      return desktopQuery ? desktopQuery.matches : window.innerWidth >= 1024;
    }

    function setBackgroundInert(inertState) {
      [workspaceMain, skipLink].forEach(function (el) {
        if (!el) {
          return;
        }
        if ("inert" in el) {
          el.inert = inertState;
        }
        if (inertState) {
          el.setAttribute("aria-hidden", "true");
        } else {
          el.removeAttribute("aria-hidden");
        }
      });
    }

    function syncAccessibility() {
      var desktop = isDesktop();
      var open = !desktop && sidebar.classList.contains("is-open");

      if (desktop) {
        var wasOpenOnMobile = sidebar.classList.contains("is-open");
        var focusOnCloseBtn = closeBtn && document.activeElement === closeBtn;
        sidebar.classList.remove("is-open");
        backdrop.classList.remove("is-open");
        sidebar.removeAttribute("aria-hidden");
        sidebar.removeAttribute("role");
        sidebar.removeAttribute("aria-modal");
        if ("inert" in sidebar) {
          sidebar.inert = false;
        }
        setBackgroundInert(false);
        openBtn.setAttribute("aria-expanded", "false");
        if (wasOpenOnMobile || focusOnCloseBtn) {
          var firstDesktopLink = getFocusable(sidebar)[0];
          if (firstDesktopLink) {
            firstDesktopLink.focus();
          }
        }
        return;
      }

      if (open) {
        sidebar.removeAttribute("aria-hidden");
        sidebar.setAttribute("role", "dialog");
        sidebar.setAttribute("aria-modal", "true");
        if ("inert" in sidebar) {
          sidebar.inert = false;
        }
        setBackgroundInert(true);
        openBtn.setAttribute("aria-expanded", "true");
      } else {
        var focusWasInSidebar = sidebar.contains(document.activeElement);
        sidebar.setAttribute("aria-hidden", "true");
        sidebar.removeAttribute("role");
        sidebar.removeAttribute("aria-modal");
        if ("inert" in sidebar) {
          sidebar.inert = true;
        }
        setBackgroundInert(false);
        openBtn.setAttribute("aria-expanded", "false");
        if (focusWasInSidebar) {
          openBtn.focus();
        }
      }
    }

    function setOpen(open) {
      if (isDesktop()) {
        syncAccessibility();
        return;
      }
      var wasOpen = sidebar.classList.contains("is-open");
      sidebar.classList.toggle("is-open", open);
      backdrop.classList.toggle("is-open", open);
      syncAccessibility();
      if (open) {
        var focusTarget = closeBtn || getFocusable(sidebar)[0];
        if (focusTarget) {
          focusTarget.focus();
        }
      } else if (wasOpen) {
        openBtn.focus();
      }
    }

    openBtn.addEventListener("click", function () {
      setOpen(true);
    });

    backdrop.addEventListener("click", function () {
      setOpen(false);
    });

    if (closeBtn) {
      closeBtn.addEventListener("click", function () {
        setOpen(false);
      });
    }

    document.addEventListener("keydown", function (event) {
      if (isDesktop() || !sidebar.classList.contains("is-open")) {
        return;
      }
      if (event.key === "Escape") {
        event.preventDefault();
        setOpen(false);
        return;
      }
      if (event.key === "Tab") {
        var focusables = getFocusable(sidebar);
        if (focusables.length === 0) {
          event.preventDefault();
          return;
        }
        var first = focusables[0];
        var last = focusables[focusables.length - 1];
        if (!sidebar.contains(document.activeElement)) {
          event.preventDefault();
          (event.shiftKey ? last : first).focus();
        } else if (event.shiftKey && document.activeElement === first) {
          event.preventDefault();
          last.focus();
        } else if (!event.shiftKey && document.activeElement === last) {
          event.preventDefault();
          first.focus();
        }
      }
    });

    document.addEventListener("focusin", function (event) {
      if (!isDesktop() && sidebar.classList.contains("is-open") && !sidebar.contains(event.target)) {
        var focusTarget = closeBtn || getFocusable(sidebar)[0];
        if (focusTarget) {
          focusTarget.focus();
        }
      }
    });

    if (desktopQuery && typeof desktopQuery.addEventListener === "function") {
      desktopQuery.addEventListener("change", syncAccessibility);
    } else {
      window.addEventListener("resize", syncAccessibility);
    }

    syncAccessibility();
  }

  function initPasswordToggles() {
    var buttons = document.querySelectorAll("[data-tf-password-toggle]");
    buttons.forEach(function (btn) {
      var targetId = btn.getAttribute("data-tf-password-toggle");
      var input = targetId ? document.getElementById(targetId) : null;
      if (!input) {
        return;
      }

      var showLabel = btn.getAttribute("data-label-show") || "Hi\u1EC7n m\u1EADt kh\u1EA9u";
      var hideLabel = btn.getAttribute("data-label-hide") || "\u1EA8n m\u1EADt kh\u1EA9u";

      btn.addEventListener("click", function () {
        var isHidden = input.getAttribute("type") === "password";
        input.setAttribute("type", isHidden ? "text" : "password");
        btn.classList.toggle("is-visible", isHidden);
        btn.setAttribute("aria-pressed", isHidden ? "true" : "false");
        btn.setAttribute("aria-label", isHidden ? hideLabel : showLabel);
      });
    });
  }

  function initRegisterGuidance() {
    var guides = document.querySelectorAll("[data-tf-pwd-guide]");
    var pairs = [];

    guides.forEach(function (guide) {
      var pwdId = guide.getAttribute("data-pwd-id");
      var confId = guide.getAttribute("data-conf-id");
      pairs.push({
        password: pwdId ? document.getElementById(pwdId) : null,
        confirmation: confId ? document.getElementById(confId) : null,
        ruleLength: guide.querySelector("[data-tf-rule='length']"),
        ruleNonBlank: guide.querySelector("[data-tf-rule='nonblank']"),
        ruleMatch: guide.querySelector("[data-tf-rule='match']"),
        idleWhenEmpty: guide.getAttribute("data-idle-empty") === "true"
      });
    });

    var regPassword = document.getElementById("reg-password");
    var regConfirmation = document.getElementById("reg-confirmation");
    if (regPassword && regConfirmation) {
      pairs.push({
        password: regPassword,
        confirmation: regConfirmation,
        ruleLength: document.getElementById("tf-rule-length"),
        ruleNonBlank: document.getElementById("tf-rule-nonblank"),
        ruleMatch: document.getElementById("tf-rule-match"),
        idleWhenEmpty: true
      });
    }

    function updateRule(el, state) {
      if (!el) {
        return;
      }
      el.classList.remove("is-met", "is-error");
      if (state === "met") {
        el.classList.add("is-met");
      } else if (state === "error") {
        el.classList.add("is-error");
      }
    }

    pairs.forEach(function (pair) {
      if (!pair.password || !pair.confirmation || !pair.ruleLength || !pair.ruleNonBlank || !pair.ruleMatch) {
        return;
      }

      function refresh() {
        var pwd = pair.password.value || "";
        var conf = pair.confirmation.value || "";

        if (pwd.length === 0) {
          updateRule(pair.ruleLength, "idle");
          updateRule(pair.ruleNonBlank, "idle");
        } else {
          var validLen = pwd.length >= 12 && pwd.length <= 128;
          var nonBlank = pwd.trim().length > 0;
          updateRule(pair.ruleLength, validLen ? "met" : "error");
          updateRule(pair.ruleNonBlank, nonBlank ? "met" : "error");
        }

        if (conf.length === 0) {
          updateRule(pair.ruleMatch, "idle");
        } else {
          updateRule(pair.ruleMatch, pwd === conf && pwd.length > 0 ? "met" : "error");
        }
      }

      pair.password.addEventListener("input", refresh);
      pair.confirmation.addEventListener("input", refresh);
      refresh();
    });
  }

  function initMediaFallbacks() {
    var images = document.querySelectorAll("img[data-tf-media-img]");
    images.forEach(function (img) {
      var frame = img.closest("[data-tf-media-frame]");
      if (!frame) {
        return;
      }

      function markBroken() {
        frame.classList.add("is-media-fallback");
        img.hidden = true;
        img.setAttribute("aria-hidden", "true");
      }

      function markLoaded() {
        if (img.naturalWidth > 0) {
          frame.classList.remove("is-media-fallback");
          img.hidden = false;
          img.removeAttribute("aria-hidden");
        } else {
          markBroken();
        }
      }

      if (img.complete) {
        if (img.naturalWidth === 0) {
          markBroken();
        } else {
          markLoaded();
        }
      }

      img.addEventListener("error", markBroken);
      img.addEventListener("load", markLoaded);
    });
  }

  document.addEventListener("DOMContentLoaded", function () {
    initNavToggle();
    initSidebarDrawer();
    initPasswordToggles();
    initRegisterGuidance();
    initMediaFallbacks();
  });
})();
