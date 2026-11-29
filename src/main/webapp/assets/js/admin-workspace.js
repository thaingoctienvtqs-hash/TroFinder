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

  function initConfirmDisclosures() {
    var disclosures = document.querySelectorAll("[data-tf-confirm-disclosure]");
    if (!disclosures.length) {
      return;
    }

    function closeDisclosure(det, restoreFocus) {
      if (!det || !det.open) {
        return;
      }
      det.open = false;
      if (restoreFocus) {
        var summary = det.querySelector("summary");
        if (summary) {
          summary.focus();
        }
      }
    }

    disclosures.forEach(function (det) {
      var cancelBtn = det.querySelector("[data-tf-confirm-cancel]");
      if (cancelBtn) {
        cancelBtn.addEventListener("click", function () {
          closeDisclosure(det, true);
        });
      }

      det.addEventListener("toggle", function () {
        if (!det.open) {
          return;
        }
        disclosures.forEach(function (other) {
          if (other !== det && other.open) {
            other.open = false;
          }
        });
        var firstInput = det.querySelector("textarea, input:not([type='hidden'])");
        if (firstInput) {
          firstInput.focus();
        }
      });
    });

    document.addEventListener("keydown", function (event) {
      if (event.key !== "Escape") {
        return;
      }
      var lightbox = document.getElementById("tf-admin-lightbox");
      if (lightbox && !lightbox.hidden) {
        return;
      }
      disclosures.forEach(function (det) {
        if (det.open) {
          event.preventDefault();
          closeDisclosure(det, true);
        }
      });
    });

    document.addEventListener("click", function (event) {
      disclosures.forEach(function (det) {
        if (det.open && !det.contains(event.target)) {
          closeDisclosure(det, false);
        }
      });
    });
  }

  function initCharCounters() {
    var fields = document.querySelectorAll("[data-tf-char-input]");
    fields.forEach(function (input) {
      var container = input.closest("form, .tf-field, .tf-admin-reject-panel") || input.parentElement;
      var counter = container ? container.querySelector("[data-tf-char-count]") : null;
      var max = parseInt(input.getAttribute("maxlength") || "0", 10);
      if (!counter || !(max > 0)) {
        return;
      }

      function refresh() {
        var len = Array.from(input.value || "").length;
        counter.textContent = String(len) + " / " + String(max) + " k\u00FD t\u1EF1";
        counter.classList.toggle("is-over", len > max);
      }

      input.addEventListener("input", refresh);
      refresh();
    });
  }

  function initHashRoomReveal() {
    function openRoomFromHash() {
      var hash = window.location.hash || "";
      if (!/^#room-[0-9]+$/.test(hash)) {
        return;
      }
      var target = document.getElementById(hash.slice(1));
      if (!target) {
        return;
      }
      document.querySelectorAll(".tf-admin-room-card.is-highlighted").forEach(function (el) {
        el.classList.remove("is-highlighted");
      });
      target.classList.add("is-highlighted");
      var preview = target.querySelector("[data-tf-admin-preview]");
      if (preview && !preview.open) {
        preview.open = true;
      }
      target.scrollIntoView({ behavior: "smooth", block: "start" });
    }

    window.addEventListener("hashchange", openRoomFromHash);
    openRoomFromHash();
  }

  function initAdminLightbox() {
    var modal = document.getElementById("tf-admin-lightbox");
    if (!modal) {
      return;
    }

    var triggers = Array.from(document.querySelectorAll("[data-tf-lightbox-trigger]"));
    if (!triggers.length) {
      return;
    }

    if (modal.parentElement !== document.body && document.body) {
      document.body.appendChild(modal);
    }

    var titleEl = modal.querySelector("[data-tf-lightbox-title]");
    var stageEl = modal.querySelector("[data-tf-lightbox-stage]");
    var imgEl = modal.querySelector("[data-tf-lightbox-img]");
    var counterEl = modal.querySelector("[data-tf-lightbox-counter]");
    var rawLinkEl = modal.querySelector("[data-tf-lightbox-raw]");
    var prevBtn = modal.querySelector("[data-tf-lightbox-prev]");
    var nextBtn = modal.querySelector("[data-tf-lightbox-next]");
    var closeBtn = modal.querySelector("[data-tf-lightbox-close]");

    var activeGroup = [];
    var currentIndex = 0;
    var lastTrigger = null;

    function setBackgroundInert(inertState) {
      var workspace = document.querySelector(".tf-workspace");
      var skipLink = document.querySelector(".tf-skip-link");
      [workspace, skipLink].forEach(function (el) {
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

    function showSlide(index) {
      if (!activeGroup.length) {
        return;
      }
      currentIndex = (index + activeGroup.length) % activeGroup.length;
      var item = activeGroup[currentIndex];
      var url = item.getAttribute("href") || "";
      var roomTitle = item.getAttribute("data-tf-room-title") || "\u1EA2nh ph\u00F2ng tr\u1ECD";

      if (titleEl) {
        titleEl.textContent = roomTitle;
      }
      if (counterEl) {
        counterEl.textContent = "\u1EA2nh " + String(currentIndex + 1) + " / " + String(activeGroup.length);
      }
      if (rawLinkEl) {
        rawLinkEl.setAttribute("href", url);
      }
      if (stageEl && imgEl) {
        stageEl.classList.remove("is-media-fallback");
        imgEl.hidden = false;
        imgEl.removeAttribute("aria-hidden");
        imgEl.setAttribute("alt", roomTitle + " - \u1EA2nh " + String(currentIndex + 1));
        imgEl.setAttribute("src", url);
      }
      var hasMultiple = activeGroup.length > 1;
      if (prevBtn) {
        prevBtn.disabled = !hasMultiple;
      }
      if (nextBtn) {
        nextBtn.disabled = !hasMultiple;
      }
    }

    function openModal(trigger) {
      var roomId = trigger.getAttribute("data-tf-room-id") || "";
      activeGroup = triggers.filter(function (el) {
        return (el.getAttribute("data-tf-room-id") || "") === roomId;
      });
      if (!activeGroup.length) {
        activeGroup = [trigger];
      }
      lastTrigger = trigger;
      if (modal.parentElement !== document.body && document.body) {
        document.body.appendChild(modal);
      }
      modal.hidden = false;
      setBackgroundInert(true);
      showSlide(Math.max(0, activeGroup.indexOf(trigger)));
      if (closeBtn) {
        closeBtn.focus();
      }
    }

    function closeModal() {
      if (modal.hidden) {
        return;
      }
      modal.hidden = true;
      setBackgroundInert(false);
      if (lastTrigger && typeof lastTrigger.focus === "function") {
        lastTrigger.focus();
      }
      lastTrigger = null;
    }

    triggers.forEach(function (trigger) {
      trigger.addEventListener("click", function (event) {
        event.preventDefault();
        openModal(trigger);
      });
    });

    if (imgEl && stageEl) {
      imgEl.addEventListener("error", function () {
        stageEl.classList.add("is-media-fallback");
        imgEl.hidden = true;
        imgEl.setAttribute("aria-hidden", "true");
      });
      imgEl.addEventListener("load", function () {
        if (imgEl.naturalWidth > 0) {
          stageEl.classList.remove("is-media-fallback");
          imgEl.hidden = false;
          imgEl.removeAttribute("aria-hidden");
        }
      });
    }

    if (prevBtn) {
      prevBtn.addEventListener("click", function () {
        showSlide(currentIndex - 1);
      });
    }
    if (nextBtn) {
      nextBtn.addEventListener("click", function () {
        showSlide(currentIndex + 1);
      });
    }
    if (closeBtn) {
      closeBtn.addEventListener("click", closeModal);
    }

    modal.addEventListener("click", function (event) {
      if (event.target === modal) {
        closeModal();
      }
    });

    document.addEventListener("keydown", function (event) {
      if (modal.hidden) {
        return;
      }
      if (event.key === "Escape") {
        event.preventDefault();
        closeModal();
      } else if (event.key === "ArrowLeft") {
        event.preventDefault();
        showSlide(currentIndex - 1);
      } else if (event.key === "ArrowRight") {
        event.preventDefault();
        showSlide(currentIndex + 1);
      } else if (event.key === "Tab") {
        var focusables = getFocusable(modal);
        if (!focusables.length) {
          event.preventDefault();
          return;
        }
        var first = focusables[0];
        var last = focusables[focusables.length - 1];
        if (!modal.contains(document.activeElement)) {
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

  document.addEventListener("DOMContentLoaded", function () {
    initConfirmDisclosures();
    initCharCounters();
    initHashRoomReveal();
    initAdminLightbox();
  });
})();
