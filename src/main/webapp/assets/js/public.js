(function () {
  "use strict";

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

  function initPricePresets() {
    var buttons = document.querySelectorAll("[data-tf-price-preset]");
    if (!buttons.length) {
      return;
    }

    buttons.forEach(function (btn) {
      var formId = btn.getAttribute("data-form");
      var form = formId ? document.getElementById(formId) : btn.closest("form");
      if (!form) {
        return;
      }

      var minInput = form.querySelector('input[name="minPrice"]');
      var maxInput = form.querySelector('input[name="maxPrice"]');
      if (!minInput || !maxInput) {
        return;
      }

      function syncPressedState() {
        var curMin = (minInput.value || "").trim();
        var curMax = (maxInput.value || "").trim();
        var targetMin = (btn.getAttribute("data-min") || "").trim();
        var targetMax = (btn.getAttribute("data-max") || "").trim();
        var active = curMin === targetMin && curMax === targetMax;
        btn.classList.toggle("is-active", active);
        btn.setAttribute("aria-pressed", active ? "true" : "false");
      }

      btn.addEventListener("click", function () {
        minInput.value = btn.getAttribute("data-min") || "";
        maxInput.value = btn.getAttribute("data-max") || "";
        form.querySelectorAll("[data-tf-price-preset]").forEach(function (sibling) {
          var sMin = (sibling.getAttribute("data-min") || "").trim();
          var sMax = (sibling.getAttribute("data-max") || "").trim();
          var isMatch = sMin === minInput.value.trim() && sMax === maxInput.value.trim();
          sibling.classList.toggle("is-active", isMatch);
          sibling.setAttribute("aria-pressed", isMatch ? "true" : "false");
        });
      });

      minInput.addEventListener("input", syncPressedState);
      maxInput.addEventListener("input", syncPressedState);
      syncPressedState();
    });
  }

  function initAutoSubmitControls() {
    var controls = document.querySelectorAll("[data-tf-auto-submit]");
    controls.forEach(function (el) {
      el.addEventListener("change", function () {
        var formId = el.getAttribute("form");
        var form = formId ? document.getElementById(formId) : el.closest("form");
        if (!form) {
          return;
        }
        if (typeof form.requestSubmit === "function") {
          form.requestSubmit();
        } else {
          form.submit();
        }
      });
    });
  }

  function initFilterDrawer() {
    var openBtn = document.querySelector("[data-tf-filter-toggle]");
    var drawer = document.getElementById("tf-filter-drawer");
    var backdrop = document.querySelector("[data-tf-filter-backdrop]");
    var closeBtn = document.querySelector("[data-tf-filter-close]");
    if (!openBtn || !drawer || !backdrop) {
      return;
    }

    var desktopQuery = window.matchMedia ? window.matchMedia("(min-width: 1024px)") : null;
    var headerEl = document.querySelector(".tf-header");
    var footerEl = document.querySelector(".tf-footer");
    var resultsCol = document.querySelector(".tf-pub-results-col");
    var breadCrumbBar = document.querySelector(".tf-pub-search-hero");

    function isDesktop() {
      return desktopQuery ? desktopQuery.matches : window.innerWidth >= 1024;
    }

    function setBackgroundInert(inertState) {
      [headerEl, footerEl, resultsCol, breadCrumbBar].forEach(function (el) {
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
      var open = !desktop && drawer.classList.contains("is-open");

      if (desktop) {
        drawer.classList.remove("is-open");
        backdrop.classList.remove("is-open");
        drawer.removeAttribute("aria-hidden");
        drawer.removeAttribute("role");
        drawer.removeAttribute("aria-modal");
        if ("inert" in drawer) {
          drawer.inert = false;
        }
        setBackgroundInert(false);
        openBtn.setAttribute("aria-expanded", "false");
        document.body.classList.remove("tf-pub-drawer-locked");
        return;
      }

      if (open) {
        drawer.removeAttribute("aria-hidden");
        drawer.setAttribute("role", "dialog");
        drawer.setAttribute("aria-modal", "true");
        if ("inert" in drawer) {
          drawer.inert = false;
        }
        setBackgroundInert(true);
        openBtn.setAttribute("aria-expanded", "true");
        document.body.classList.add("tf-pub-drawer-locked");
      } else {
        var focusInDrawer = drawer.contains(document.activeElement);
        drawer.setAttribute("aria-hidden", "true");
        drawer.removeAttribute("role");
        drawer.removeAttribute("aria-modal");
        if ("inert" in drawer) {
          drawer.inert = true;
        }
        setBackgroundInert(false);
        openBtn.setAttribute("aria-expanded", "false");
        document.body.classList.remove("tf-pub-drawer-locked");
        if (focusInDrawer) {
          openBtn.focus();
        }
      }
    }

    function setOpen(open) {
      if (isDesktop()) {
        syncAccessibility();
        return;
      }
      var wasOpen = drawer.classList.contains("is-open");
      drawer.classList.toggle("is-open", open);
      backdrop.classList.toggle("is-open", open);
      syncAccessibility();
      if (open) {
        var target = closeBtn || getFocusable(drawer)[0];
        if (target) {
          target.focus();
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
      if (isDesktop() || !drawer.classList.contains("is-open")) {
        return;
      }
      if (event.key === "Escape") {
        event.preventDefault();
        setOpen(false);
        return;
      }
      if (event.key === "Tab") {
        var focusables = getFocusable(drawer);
        if (!focusables.length) {
          event.preventDefault();
          return;
        }
        var first = focusables[0];
        var last = focusables[focusables.length - 1];
        if (!drawer.contains(document.activeElement)) {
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
      if (!isDesktop() && drawer.classList.contains("is-open") && !drawer.contains(event.target)) {
        var target = closeBtn || getFocusable(drawer)[0];
        if (target) {
          target.focus();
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

  function initCopyPhone() {
    var buttons = document.querySelectorAll("[data-tf-copy-phone]");
    buttons.forEach(function (btn) {
      var defaultText = btn.textContent;
      var statusEl = document.getElementById("tf-copy-phone-status");

      function markCopied() {
        btn.textContent = "\u0110\u00E3 sao ch\u00E9p s\u1ED1";
        btn.classList.add("is-copied");
        if (statusEl) {
          statusEl.textContent = "\u0110\u00E3 sao ch\u00E9p s\u1ED1 li\u00EAn h\u1EC7.";
        }
        window.setTimeout(function () {
          btn.textContent = defaultText;
          btn.classList.remove("is-copied");
        }, 2000);
      }

      btn.addEventListener("click", function () {
        var phone = btn.getAttribute("data-tf-copy-phone");
        if (!phone) {
          return;
        }
        if (navigator.clipboard && typeof navigator.clipboard.writeText === "function") {
          navigator.clipboard.writeText(phone).then(markCopied).catch(function () {});
        } else {
          var temp = document.createElement("textarea");
          temp.value = phone;
          temp.setAttribute("readonly", "");
          temp.style.position = "absolute";
          temp.style.left = "-9999px";
          document.body.appendChild(temp);
          temp.select();
          try {
            if (document.execCommand("copy")) {
              markCopied();
            }
          } catch (e) {}
          document.body.removeChild(temp);
        }
      });
    });
  }

  document.addEventListener("DOMContentLoaded", function () {
    initPricePresets();
    initAutoSubmitControls();
    initFilterDrawer();
    initCopyPhone();
  });
})();
