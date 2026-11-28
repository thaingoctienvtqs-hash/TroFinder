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
        var isReset = targetMin === "" && targetMax === "";
        var active = !isReset && curMin === targetMin && curMax === targetMax;
        btn.classList.toggle("is-active", active);
        btn.setAttribute("aria-pressed", active ? "true" : "false");
      }

      btn.addEventListener("click", function () {
        minInput.value = btn.getAttribute("data-min") || "";
        maxInput.value = btn.getAttribute("data-max") || "";
        form.querySelectorAll("[data-tf-price-preset]").forEach(function (sibling) {
          var sMin = (sibling.getAttribute("data-min") || "").trim();
          var sMax = (sibling.getAttribute("data-max") || "").trim();
          var sReset = sMin === "" && sMax === "";
          var isMatch = !sReset && sMin === minInput.value.trim() && sMax === maxInput.value.trim();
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
    var layoutRoot = document.querySelector(".tf-pub-search-layout");
    var openBtn = document.querySelector("[data-tf-filter-toggle]");
    var drawer = document.getElementById("tf-filter-drawer");
    var backdrop = document.querySelector("[data-tf-filter-backdrop]");
    var closeBtn = document.querySelector("[data-tf-filter-close]");
    if (!layoutRoot || !openBtn || !drawer || !backdrop) {
      return;
    }

    layoutRoot.classList.add("tf-pub-filter-ready");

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
        var wasOpenOnMobile = drawer.classList.contains("is-open");
        var focusOnCloseBtn = closeBtn && document.activeElement === closeBtn;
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
        if (wasOpenOnMobile || focusOnCloseBtn) {
          var firstDesktopControl = getFocusable(drawer)[0];
          if (firstDesktopControl) {
            firstDesktopControl.focus();
          }
        }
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

  function fallbackCopyText(text) {
    var temp = document.createElement("textarea");
    temp.value = text;
    temp.setAttribute("readonly", "");
    temp.style.position = "absolute";
    temp.style.left = "-9999px";
    document.body.appendChild(temp);
    temp.select();
    var ok = false;
    try {
      ok = document.execCommand("copy");
    } catch (e) {
      ok = false;
    }
    document.body.removeChild(temp);
    return !!ok;
  }

  function initCopyPhone() {
    var buttons = document.querySelectorAll("[data-tf-copy-phone]");
    buttons.forEach(function (btn) {
      var defaultText = btn.textContent;
      var statusEl = document.getElementById("tf-copy-phone-status");
      var resetTimer = null;

      function clearResetTimer() {
        if (resetTimer) {
          window.clearTimeout(resetTimer);
          resetTimer = null;
        }
      }

      function markCopied() {
        clearResetTimer();
        btn.textContent = "\u0110\u00E3 sao ch\u00E9p s\u1ED1";
        btn.classList.remove("is-copy-failed");
        btn.classList.add("is-copied");
        if (statusEl) {
          statusEl.classList.remove("is-error");
          statusEl.classList.add("is-success");
          statusEl.textContent = "\u0110\u00E3 sao ch\u00E9p s\u1ED1 \u0111i\u1EC7n tho\u1EA1i v\u00E0o b\u1ED9 nh\u1EDB t\u1EA1m.";
        }
        resetTimer = window.setTimeout(function () {
          btn.textContent = defaultText;
          btn.classList.remove("is-copied");
        }, 2000);
      }

      function markCopyFailed() {
        clearResetTimer();
        btn.textContent = "Kh\u00F4ng sao ch\u00E9p \u0111\u01B0\u1EE3c";
        btn.classList.remove("is-copied");
        btn.classList.add("is-copy-failed");
        if (statusEl) {
          statusEl.classList.remove("is-success");
          statusEl.classList.add("is-error");
          statusEl.textContent = "Kh\u00F4ng th\u1EC3 t\u1EF1 sao ch\u00E9p. Vui l\u00F2ng ch\u1ECDn tr\u1EF1c ti\u1EBFp s\u1ED1 \u0111i\u1EC7n tho\u1EA1i \u1EDF tr\u00EAn.";
        }
        resetTimer = window.setTimeout(function () {
          btn.textContent = defaultText;
          btn.classList.remove("is-copy-failed");
        }, 2500);
      }

      btn.addEventListener("click", function () {
        var phone = btn.getAttribute("data-tf-copy-phone");
        if (!phone) {
          markCopyFailed();
          return;
        }
        if (navigator.clipboard && typeof navigator.clipboard.writeText === "function") {
          navigator.clipboard.writeText(phone).then(markCopied).catch(function () {
            if (fallbackCopyText(phone)) {
              markCopied();
            } else {
              markCopyFailed();
            }
          });
        } else if (fallbackCopyText(phone)) {
          markCopied();
        } else {
          markCopyFailed();
        }
      });
    });
  }

  function initRoomGalleryAndLightbox() {
    var gallery = document.querySelector("[data-tf-gallery]");
    if (!gallery) {
      return;
    }

    var stageFrame = gallery.querySelector("[data-tf-gallery-stage]");
    var mainLink = gallery.querySelector("[data-tf-gallery-main-link]");
    var mainImg = gallery.querySelector("[data-tf-gallery-main]");
    var thumbs = Array.prototype.slice.call(gallery.querySelectorAll("[data-tf-gallery-thumb]"));
    var prevBtn = gallery.querySelector("[data-tf-gallery-prev]");
    var nextBtn = gallery.querySelector("[data-tf-gallery-next]");
    var zoomBtn = gallery.querySelector("[data-tf-gallery-zoom]");
    var counterEl = gallery.querySelector("[data-tf-gallery-counter]");
    var coverBadge = gallery.querySelector("[data-tf-gallery-cover-badge]");

    var lightbox = document.getElementById("tf-gallery-lightbox");
    var lbImg = lightbox ? lightbox.querySelector("[data-tf-lightbox-img]") : null;
    var lbStage = lightbox ? lightbox.querySelector("[data-tf-lightbox-stage]") : null;
    var lbCounter = lightbox ? lightbox.querySelector("[data-tf-lightbox-counter]") : null;
    var lbCaption = lightbox ? lightbox.querySelector("[data-tf-lightbox-caption]") : null;
    var lbPrev = lightbox ? lightbox.querySelector("[data-tf-lightbox-prev]") : null;
    var lbNext = lightbox ? lightbox.querySelector("[data-tf-lightbox-next]") : null;
    var lbClose = lightbox ? lightbox.querySelector("[data-tf-lightbox-close]") : null;

    if (!thumbs.length || !mainImg || !stageFrame) {
      return;
    }

    gallery.classList.add("tf-pub-gallery-ready");

    var slides = thumbs.map(function (btn, idx) {
      return {
        index: idx,
        src: btn.getAttribute("data-src") || "",
        alt: btn.getAttribute("data-alt") || "",
        caption: btn.getAttribute("data-caption") || "",
        cover: btn.getAttribute("data-cover") === "true"
      };
    });

    var currentIndex = 0;
    for (var i = 0; i < thumbs.length; i++) {
      if (thumbs[i].classList.contains("is-active")) {
        currentIndex = i;
        break;
      }
    }

    var lastFocused = null;
    var bgNodes = [
      document.querySelector(".tf-header"),
      document.querySelector("[data-tf-detail-id]"),
      document.querySelector(".tf-pub-mobile-bar"),
      document.querySelector(".tf-footer")
    ].filter(Boolean);

    function setBackgroundInert(state) {
      bgNodes.forEach(function (el) {
        if ("inert" in el) {
          el.inert = state;
        }
        if (state) {
          el.setAttribute("aria-hidden", "true");
        } else {
          el.removeAttribute("aria-hidden");
        }
      });
    }

    function syncMediaElement(imgEl, frameEl, src, alt) {
      if (!imgEl || !frameEl) {
        return;
      }
      frameEl.classList.remove("is-media-fallback");
      imgEl.hidden = false;
      imgEl.removeAttribute("aria-hidden");
      if (imgEl.getAttribute("src") !== src) {
        imgEl.setAttribute("src", src);
      }
      imgEl.setAttribute("alt", alt);
      if (imgEl.complete && imgEl.naturalWidth === 0) {
        frameEl.classList.add("is-media-fallback");
        imgEl.hidden = true;
        imgEl.setAttribute("aria-hidden", "true");
      }
    }

    function selectSlide(nextIdx) {
      if (!slides.length) {
        return;
      }
      var wrapped = ((nextIdx % slides.length) + slides.length) % slides.length;
      currentIndex = wrapped;
      var slide = slides[wrapped];

      syncMediaElement(mainImg, stageFrame, slide.src, slide.alt);
      if (mainLink && slide.src) {
        mainLink.setAttribute("href", slide.src);
      }

      if (counterEl) {
        counterEl.textContent = String(wrapped + 1) + " / " + String(slides.length);
      }
      if (coverBadge) {
        coverBadge.hidden = !slide.cover;
      }

      thumbs.forEach(function (btn, idx) {
        var active = idx === wrapped;
        btn.classList.toggle("is-active", active);
        if (active) {
          btn.setAttribute("aria-current", "true");
        } else {
          btn.removeAttribute("aria-current");
        }
      });

      if (lightbox && !lightbox.hidden) {
        syncMediaElement(lbImg, lbStage, slide.src, slide.alt);
        if (lbCounter) {
          lbCounter.textContent = String(wrapped + 1) + " / " + String(slides.length);
        }
        if (lbCaption) {
          lbCaption.textContent = slide.caption || slide.alt;
        }
      }
    }

    function openLightbox(triggerEl) {
      if (!lightbox || !lbImg || !lbStage) {
        return;
      }
      lastFocused = triggerEl || document.activeElement;
      lightbox.hidden = false;
      setBackgroundInert(true);
      document.body.classList.add("tf-pub-drawer-locked");
      selectSlide(currentIndex);
      if (lbClose) {
        lbClose.focus();
      }
    }

    function closeLightbox() {
      if (!lightbox || lightbox.hidden) {
        return;
      }
      lightbox.hidden = true;
      setBackgroundInert(false);
      document.body.classList.remove("tf-pub-drawer-locked");
      if (lastFocused && typeof lastFocused.focus === "function") {
        lastFocused.focus();
      }
    }

    thumbs.forEach(function (btn, idx) {
      btn.addEventListener("click", function (event) {
        event.preventDefault();
        selectSlide(idx);
      });
      btn.addEventListener("keydown", function (event) {
        if (event.key === "ArrowRight") {
          event.preventDefault();
          var rIdx = (idx + 1) % slides.length;
          selectSlide(rIdx);
          thumbs[rIdx].focus();
        } else if (event.key === "ArrowLeft") {
          event.preventDefault();
          var lIdx = (idx - 1 + slides.length) % slides.length;
          selectSlide(lIdx);
          thumbs[lIdx].focus();
        }
      });
    });

    if (prevBtn) {
      prevBtn.addEventListener("click", function () {
        selectSlide(currentIndex - 1);
      });
    }
    if (nextBtn) {
      nextBtn.addEventListener("click", function () {
        selectSlide(currentIndex + 1);
      });
    }
    if (zoomBtn) {
      zoomBtn.addEventListener("click", function () {
        openLightbox(zoomBtn);
      });
    }
    if (mainLink) {
      mainLink.addEventListener("click", function (event) {
        event.preventDefault();
        openLightbox(zoomBtn || mainLink);
      });
    } else {
      mainImg.addEventListener("click", function () {
        openLightbox(zoomBtn || mainImg);
      });
    }

    if (lbImg && lbStage) {
      lbImg.addEventListener("error", function () {
        lbStage.classList.add("is-media-fallback");
        lbImg.hidden = true;
        lbImg.setAttribute("aria-hidden", "true");
      });
      lbImg.addEventListener("load", function () {
        if (lbImg.naturalWidth > 0) {
          lbStage.classList.remove("is-media-fallback");
          lbImg.hidden = false;
          lbImg.removeAttribute("aria-hidden");
        }
      });
    }

    if (lbPrev) {
      lbPrev.addEventListener("click", function () {
        selectSlide(currentIndex - 1);
      });
    }
    if (lbNext) {
      lbNext.addEventListener("click", function () {
        selectSlide(currentIndex + 1);
      });
    }
    if (lbClose) {
      lbClose.addEventListener("click", closeLightbox);
    }

    if (lightbox) {
      lightbox.addEventListener("click", function (event) {
        if (event.target === lightbox) {
          closeLightbox();
        }
      });

      document.addEventListener("keydown", function (event) {
        if (lightbox.hidden) {
          return;
        }
        if (event.key === "Escape") {
          event.preventDefault();
          closeLightbox();
        } else if (event.key === "ArrowLeft") {
          event.preventDefault();
          selectSlide(currentIndex - 1);
        } else if (event.key === "ArrowRight") {
          event.preventDefault();
          selectSlide(currentIndex + 1);
        } else if (event.key === "Tab") {
          var focusables = getFocusable(lightbox);
          if (!focusables.length) {
            event.preventDefault();
            return;
          }
          var first = focusables[0];
          var last = focusables[focusables.length - 1];
          if (!lightbox.contains(document.activeElement)) {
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
    }

    selectSlide(currentIndex);
  }

  document.addEventListener("DOMContentLoaded", function () {
    initPricePresets();
    initAutoSubmitControls();
    initFilterDrawer();
    initCopyPhone();
    initRoomGalleryAndLightbox();
  });
})();
