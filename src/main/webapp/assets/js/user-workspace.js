(function () {
  "use strict";

  var MAX_IMAGES_PER_ROOM = 5;
  var MAX_IMAGE_BYTES = 5 * 1024 * 1024;

  function formatBytes(bytes) {
    if (!bytes || bytes < 1024) {
      return String(bytes || 0) + " B";
    }
    if (bytes < 1024 * 1024) {
      return (bytes / 1024).toFixed(1).replace(".", ",") + " KB";
    }
    return (bytes / (1024 * 1024)).toFixed(2).replace(".", ",") + " MB";
  }

  function isAcceptedImageFile(file) {
    if (!file) {
      return false;
    }
    if (file.type === "image/jpeg" || file.type === "image/png") {
      return true;
    }
    if (!file.type) {
      var name = (file.name || "").toLowerCase();
      return name.endsWith(".jpg") || name.endsWith(".jpeg") || name.endsWith(".png");
    }
    return false;
  }

  function fileKey(file) {
    return [file.name, file.size, file.lastModified].join("|");
  }

  function initDeleteDisclosures() {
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

      det.addEventListener("keydown", function (event) {
        if (event.key === "Escape" && det.open) {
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

  function initVndPricePreview() {
    var priceInput = document.getElementById("room-price");
    var previewEl = document.getElementById("room-price-preview");
    if (!priceInput || !previewEl) {
      return;
    }

    var formatter = typeof Intl !== "undefined" && Intl.NumberFormat
      ? new Intl.NumberFormat("vi-VN")
      : null;

    function update() {
      var raw = (priceInput.value || "").trim();
      if (!raw || !/^[0-9]+$/.test(raw)) {
        previewEl.textContent = "Nh\u1EADp gi\u00E1 thu\u00EA h\u00E0ng th\u00E1ng b\u1EB1ng \u0111\u1ED3ng (V\u00ED d\u1EE5: 2500000).";
        return;
      }
      var num = parseInt(raw, 10);
      if (!(num > 0)) {
        previewEl.textContent = "Gi\u00E1 thu\u00EA ph\u1EA3i l\u1EDBn h\u01A1n 0 \u0111\u1ED3ng.";
        return;
      }
      var formatted = formatter ? formatter.format(num) : String(num);
      previewEl.textContent = "Hi\u1EC3n th\u1ECB c\u00F4ng khai: " + formatted + " \u0111/th\u00E1ng";
    }

    priceInput.addEventListener("input", update);
    update();
  }

  function initRoomImageUploadManager() {
    var zone = document.querySelector("[data-tf-upload-zone]");
    if (!zone) {
      return;
    }

    var input = zone.querySelector("#room-images-input");
    var dropArea = zone.querySelector("[data-tf-upload-drop]");
    var previewsEl = zone.querySelector("[data-tf-upload-previews]");
    var feedbackEl = zone.querySelector("[data-tf-upload-feedback]");
    var countEl = zone.querySelector("[data-tf-upload-count]");
    if (!input || !previewsEl) {
      return;
    }

    var existingCount = parseInt(zone.getAttribute("data-existing-count") || "0", 10);
    if (isNaN(existingCount) || existingCount < 0) {
      existingCount = 0;
    }
    var maxRemaining = Math.max(0, MAX_IMAGES_PER_ROOM - existingCount);
    var supportsDataTransfer = typeof DataTransfer === "function";
    var queuedFiles = [];
    var activeUrls = [];

    function revokeActiveUrls() {
      while (activeUrls.length) {
        var url = activeUrls.pop();
        try {
          URL.revokeObjectURL(url);
        } catch (e) {
          // Ignore already revoked object URL.
        }
      }
    }

    function setFeedback(messages, isError) {
      if (!feedbackEl) {
        return;
      }
      if (!messages || !messages.length) {
        feedbackEl.hidden = true;
        feedbackEl.classList.remove("is-error", "is-info");
        feedbackEl.textContent = "";
        return;
      }
      feedbackEl.hidden = false;
      feedbackEl.classList.toggle("is-error", !!isError);
      feedbackEl.classList.toggle("is-info", !isError);
      feedbackEl.textContent = messages.join(" ");
    }

    function syncInputFiles() {
      if (!supportsDataTransfer) {
        return;
      }
      try {
        var dt = new DataTransfer();
        queuedFiles.forEach(function (file) {
          dt.items.add(file);
        });
        input.files = dt.files;
      } catch (e) {
        // Fallback silently if browser disallows assigning input.files.
      }
    }

    function renderPreviews() {
      revokeActiveUrls();
      previewsEl.innerHTML = "";

      if (countEl) {
        countEl.textContent = "\u0110\u00E3 ch\u1ECDn " + String(queuedFiles.length) + " / " + String(maxRemaining) + " \u1EA3nh m\u1EDBi";
      }

      if (!queuedFiles.length) {
        previewsEl.hidden = true;
        return;
      }

      previewsEl.hidden = false;
      queuedFiles.forEach(function (file, index) {
        var url = URL.createObjectURL(file);
        activeUrls.push(url);

        var card = document.createElement("div");
        card.className = "tf-upload-preview-card";
        card.setAttribute("data-tf-upload-preview-item", "");

        var thumb = document.createElement("img");
        thumb.className = "tf-upload-preview-card__img";
        thumb.src = url;
        thumb.alt = file.name || ("\u1EA2nh m\u1EDBi #" + String(index + 1));

        var meta = document.createElement("div");
        meta.className = "tf-upload-preview-card__meta";

        var nameSpan = document.createElement("span");
        nameSpan.className = "tf-upload-preview-card__name";
        nameSpan.textContent = file.name || ("image-" + String(index + 1));

        var sizeSpan = document.createElement("span");
        sizeSpan.className = "tf-upload-preview-card__size";
        sizeSpan.textContent = formatBytes(file.size);

        meta.appendChild(nameSpan);
        meta.appendChild(sizeSpan);
        card.appendChild(thumb);
        card.appendChild(meta);

        if (supportsDataTransfer) {
          var removeBtn = document.createElement("button");
          removeBtn.type = "button";
          removeBtn.className = "tf-btn tf-btn--ghost tf-btn--sm tf-upload-preview-card__remove";
          removeBtn.textContent = "B\u1ECF ch\u1ECDn";
          removeBtn.setAttribute("aria-label", "B\u1ECF ch\u1ECDn \u1EA3nh " + (file.name || String(index + 1)));
          removeBtn.addEventListener("click", function () {
            queuedFiles.splice(index, 1);
            syncInputFiles();
            renderPreviews();
            if (!queuedFiles.length) {
              setFeedback([], false);
            }
          });
          card.appendChild(removeBtn);
        }

        previewsEl.appendChild(card);
      });
    }

    function addCandidates(fileList, replaceWhenNoDataTransfer) {
      var incoming = Array.prototype.slice.call(fileList || []);
      if (!incoming.length) {
        return;
      }
      var errors = [];

      if (maxRemaining <= 0) {
        setFeedback(["Tin \u0111\u0103ng \u0111\u00E3 c\u00F3 \u0111\u1EE7 5 \u1EA3nh. H\u00E3y x\u00F3a b\u1EDBt \u1EA3nh hi\u1EC7n c\u00F3 n\u1EBFu mu\u1ED1n t\u1EA3i \u1EA3nh m\u1EDBi."], true);
        if (supportsDataTransfer) {
          queuedFiles = [];
          syncInputFiles();
          renderPreviews();
        }
        return;
      }

      if (!supportsDataTransfer || replaceWhenNoDataTransfer) {
        queuedFiles = [];
      }

      incoming.forEach(function (file) {
        if (!isAcceptedImageFile(file)) {
          errors.push("T\u1EC7p \"" + file.name + "\" kh\u00F4ng \u0111\u00FAng \u0111\u1ECBnh d\u1EA1ng JPG ho\u1EB7c PNG.");
          return;
        }
        if (file.size <= 0 || file.size > MAX_IMAGE_BYTES) {
          errors.push("T\u1EC7p \"" + file.name + "\" c\u00F3 dung l\u01B0\u1EE3ng " + formatBytes(file.size) + " (t\u1ED1i \u0111a 5 MB).");
          return;
        }
        var exists = queuedFiles.some(function (q) { return fileKey(q) === fileKey(file); });
        if (exists) {
          return;
        }
        if (queuedFiles.length >= maxRemaining) {
          errors.push("Ch\u1EC9 c\u00F3 th\u1EC3 t\u1EA3i th\u00EAm t\u1ED1i \u0111a " + String(maxRemaining) + " \u1EA3nh (t\u1ED5ng 5 \u1EA3nh/tin).");
          return;
        }
        queuedFiles.push(file);
      });

      syncInputFiles();
      renderPreviews();
      setFeedback(errors, errors.length > 0);
    }

    input.addEventListener("change", function () {
      addCandidates(input.files, !supportsDataTransfer);
    });

    if (dropArea) {
      ["dragenter", "dragover"].forEach(function (type) {
        dropArea.addEventListener(type, function (event) {
          event.preventDefault();
          event.stopPropagation();
          dropArea.classList.add("is-dragover");
        });
      });

      ["dragleave", "drop"].forEach(function (type) {
        dropArea.addEventListener(type, function (event) {
          event.preventDefault();
          event.stopPropagation();
          dropArea.classList.remove("is-dragover");
        });
      });

      dropArea.addEventListener("drop", function (event) {
        if (event.dataTransfer && event.dataTransfer.files && event.dataTransfer.files.length) {
          addCandidates(event.dataTransfer.files, false);
        }
      });
    }

    window.addEventListener("pagehide", revokeActiveUrls);
    window.addEventListener("unload", revokeActiveUrls);
  }

  function initDirtyEditGuard() {
    var form = document.querySelector('form[data-tf-room-form="edit"]');
    if (!form) {
      return;
    }

    function snapshot() {
      var data = [];
      var fields = form.querySelectorAll("input, select, textarea");
      fields.forEach(function (el) {
        if (!el.name || el.type === "hidden") {
          return;
        }
        if (el.type === "checkbox" || el.type === "radio") {
          if (el.checked) {
            data.push(el.name + "=" + el.value);
          }
        } else if (el.type === "file") {
          data.push(el.name + "#len=" + String(el.files ? el.files.length : 0));
        } else {
          data.push(el.name + "=" + el.value);
        }
      });
      return data.join("&");
    }

    var initialSnapshot = snapshot();
    var submittingMain = false;
    var submittingImage = false;

    function isDirty() {
      return !submittingMain && !submittingImage && snapshot() !== initialSnapshot;
    }

    form.addEventListener("submit", function () {
      submittingMain = true;
    });

    var imageActionForms = document.querySelectorAll("[data-tf-image-action-form]");
    imageActionForms.forEach(function (imgForm) {
      imgForm.addEventListener("submit", function (event) {
        if (isDirty()) {
          var ok = window.confirm("B\u1EA1n \u0111ang c\u00F3 thay \u0111\u1ED5i ch\u01B0a l\u01B0u trong bi\u1EC3u m\u1EABu s\u1EEDa tin. Thao t\u00E1c \u1EA3nh s\u1EBD t\u1EA3i l\u1EA1i trang v\u00E0 b\u1ECF c\u00E1c thay \u0111\u1ED5i ch\u01B0a l\u01B0u. Ti\u1EBFp t\u1EE5c?");
          if (!ok) {
            event.preventDefault();
            return;
          }
          submittingImage = true;
        }
      });
    });

    window.addEventListener("beforeunload", function (event) {
      if (isDirty()) {
        event.preventDefault();
        event.returnValue = "";
      }
    });
  }

  document.addEventListener("DOMContentLoaded", function () {
    initDeleteDisclosures();
    initVndPricePreview();
    initRoomImageUploadManager();
    initDirtyEditGuard();
  });
})();
