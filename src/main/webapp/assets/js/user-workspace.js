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
    var labelEl = zone.querySelector("[data-tf-upload-label]");
    var previewsEl = zone.querySelector("[data-tf-upload-previews]");
    var feedbackEl = zone.querySelector("[data-tf-upload-feedback]");
    var countEl = zone.querySelector("[data-tf-upload-count]");
    var selectedEl = zone.querySelector("[data-tf-upload-selected]");
    if (!input || !previewsEl) {
      return;
    }

    var existingCount = parseInt(zone.getAttribute("data-existing-count") || "0", 10);
    if (isNaN(existingCount) || existingCount < 0) {
      existingCount = 0;
    }
    var maxRemaining = Math.max(0, MAX_IMAGES_PER_ROOM - existingCount);
    if (maxRemaining <= 0 || input.disabled) {
      zone.classList.add("is-limit-reached");
      return;
    }

    function probeInputFilesWritable() {
      if (typeof DataTransfer !== "function") {
        return false;
      }
      try {
        var existingNative = Array.prototype.slice.call(input.files || []);
        var probe = new DataTransfer();
        existingNative.forEach(function (file) {
          probe.items.add(file);
        });
        input.files = probe.files;
        return !!input.files && input.files.length === existingNative.length;
      } catch (err) {
        return false;
      }
    }

    var canSyncInput = probeInputFilesWritable();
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

    function applyNativeFallbackUI() {
      canSyncInput = false;
      zone.classList.remove("is-enhanced", "is-dragover");
      zone.classList.add("is-native-fallback");
      if (dropArea) {
        dropArea.classList.remove("is-dragover");
      }
      if (labelEl) {
        labelEl.textContent = "Ch\u1ECDn \u1EA3nh ph\u00F2ng t\u1EEB m\u00E1y t\u00EDnh (t\u1ED1i \u0111a " + String(maxRemaining) + " \u1EA3nh JPG/PNG)";
      }
    }

    if (canSyncInput) {
      zone.classList.add("is-enhanced");
      zone.classList.remove("is-native-fallback");
    } else {
      applyNativeFallbackUI();
    }

    function syncInputFiles() {
      if (!canSyncInput) {
        return false;
      }
      try {
        var dt = new DataTransfer();
        queuedFiles.forEach(function (file) {
          dt.items.add(file);
        });
        input.files = dt.files;
        if (!input.files || input.files.length !== queuedFiles.length) {
          applyNativeFallbackUI();
          return false;
        }
        return true;
      } catch (err) {
        applyNativeFallbackUI();
        return false;
      }
    }

    function renderPreviews() {
      revokeActiveUrls();
      previewsEl.innerHTML = "";

      var remainAfter = Math.max(0, maxRemaining - queuedFiles.length);
      zone.classList.toggle("is-queue-full", maxRemaining > 0 && remainAfter === 0);

      if (selectedEl) {
        selectedEl.textContent = String(queuedFiles.length);
      }

      if (countEl) {
        if (!queuedFiles.length) {
          countEl.textContent = "C\u00F3 th\u1EC3 t\u1EA3i th\u00EAm t\u1ED1i \u0111a " + String(maxRemaining) + " \u1EA3nh (\u2264 5 MB/\u1EA3nh)";
        } else if (remainAfter === 0) {
          countEl.textContent = "\u0110\u00E3 ch\u1ECDn " + String(queuedFiles.length) + " / " + String(maxRemaining) + " \u1EA3nh m\u1EDBi (\u0111\u00E3 \u0111\u1EE7 5 / 5 \u1EA3nh)";
        } else {
          countEl.textContent = "\u0110\u00E3 ch\u1ECDn " + String(queuedFiles.length) + " / " + String(maxRemaining) + " \u1EA3nh m\u1EDBi \u00B7 c\u00F2n th\u00EAm \u0111\u01B0\u1EE3c " + String(remainAfter) + " \u1EA3nh";
        }
      }

      if (!queuedFiles.length) {
        previewsEl.hidden = true;
        return;
      }

      previewsEl.hidden = false;
      queuedFiles.forEach(function (file, index) {
        var card = document.createElement("div");
        card.className = "tf-upload-preview-card";
        card.setAttribute("data-tf-upload-preview-item", "");

        var frame = document.createElement("div");
        frame.className = "tf-upload-preview-card__frame";

        var statusPill = document.createElement("span");
        statusPill.className = "tf-badge tf-badge--primary tf-upload-preview-card__pill";
        statusPill.textContent = "Ch\u1EDD t\u1EA3i l\u00EAn";
        frame.appendChild(statusPill);

        var indexPill = document.createElement("span");
        indexPill.className = "tf-upload-preview-card__index";
        indexPill.textContent = "#" + String(index + 1);
        frame.appendChild(indexPill);

        if (isAcceptedImageFile(file)) {
          var url = URL.createObjectURL(file);
          activeUrls.push(url);
          var thumb = document.createElement("img");
          thumb.className = "tf-upload-preview-card__img";
          thumb.src = url;
          thumb.alt = file.name || ("\u1EA2nh m\u1EDBi #" + String(index + 1));
          frame.appendChild(thumb);
        } else {
          var invalidThumb = document.createElement("div");
          invalidThumb.className = "tf-upload-preview-card__file-fallback";
          invalidThumb.textContent = "Kh\u00F4ng ph\u1EA3i JPG/PNG";
          frame.appendChild(invalidThumb);
        }
        card.appendChild(frame);

        var meta = document.createElement("div");
        meta.className = "tf-upload-preview-card__meta";

        var fileName = file.name || ("image-" + String(index + 1));
        var nameSpan = document.createElement("span");
        nameSpan.className = "tf-upload-preview-card__name";
        nameSpan.textContent = fileName;
        nameSpan.title = fileName;

        var sizeSpan = document.createElement("span");
        sizeSpan.className = "tf-upload-preview-card__size";
        sizeSpan.textContent = formatBytes(file.size);

        meta.appendChild(nameSpan);
        meta.appendChild(sizeSpan);
        card.appendChild(meta);

        if (canSyncInput) {
          var removeBtn = document.createElement("button");
          removeBtn.type = "button";
          removeBtn.className = "tf-btn tf-btn--secondary tf-btn--sm tf-btn--full tf-upload-preview-card__remove";
          removeBtn.textContent = "B\u1ECF ch\u1ECDn";
          removeBtn.setAttribute("aria-label", "B\u1ECF ch\u1ECDn \u1EA3nh " + fileName);
          removeBtn.addEventListener("click", function () {
            queuedFiles.splice(index, 1);
            if (!syncInputFiles()) {
              queuedFiles = Array.prototype.slice.call(input.files || []);
              renderPreviews();
              setFeedback(["Tr\u00ECnh duy\u1EC7t kh\u00F4ng h\u1ED7 tr\u1EE3 x\u00F3a ri\u00EAng t\u1EEBng \u1EA3nh. H\u00E3y ch\u1ECDn l\u1EA1i \u1EA3nh b\u1EB1ng khung ch\u1ECDn t\u1EC7p; danh s\u00E1ch xem tr\u01B0\u1EDBc \u0111ang kh\u1EDBp v\u1EDBi s\u1ED1 t\u1EC7p s\u1EBD g\u1EEDi."], true);
              return;
            }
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

    function validateFileList(files) {
      var errors = [];
      if (files.length > maxRemaining) {
        errors.push("Ch\u1EC9 c\u00F3 th\u1EC3 t\u1EA3i th\u00EAm t\u1ED1i \u0111a " + String(maxRemaining) + " \u1EA3nh (t\u1ED5ng 5 \u1EA3nh/tin).");
      }
      files.forEach(function (file) {
        if (!isAcceptedImageFile(file)) {
          errors.push("T\u1EC7p \"" + file.name + "\" kh\u00F4ng \u0111\u00FAng \u0111\u1ECBnh d\u1EA1ng JPG ho\u1EB7c PNG.");
        } else if (file.size <= 0 || file.size > MAX_IMAGE_BYTES) {
          errors.push("T\u1EC7p \"" + file.name + "\" c\u00F3 dung l\u01B0\u1EE3ng " + formatBytes(file.size) + " (t\u1ED1i \u0111a 5 MB).");
        }
      });
      return errors;
    }

    function addCandidates(fileList) {
      var incoming = Array.prototype.slice.call(fileList || []);
      if (!incoming.length) {
        return;
      }

      if (!canSyncInput) {
        queuedFiles = Array.prototype.slice.call(input.files || []);
        renderPreviews();
        var nativeErrors = validateFileList(queuedFiles);
        if (nativeErrors.length) {
          nativeErrors.push("Danh s\u00E1ch xem tr\u01B0\u1EDBc \u0111ang hi\u1EC3n th\u1ECB \u0111\u00FAng c\u00E1c t\u1EC7p trong khung ch\u1ECDn t\u1EC7p. Vui l\u00F2ng ch\u1ECDn l\u1EA1i \u0111\u00FAng \u1EA3nh h\u1EE3p l\u1EC7 tr\u01B0\u1EDBc khi g\u1EEDi.");
          setFeedback(nativeErrors, true);
        } else {
          setFeedback(["Tr\u00ECnh duy\u1EC7t \u0111ang d\u00F9ng ch\u1EBF \u0111\u1ED9 ch\u1ECDn t\u1EC7p m\u1EB7c \u0111\u1ECBnh; danh s\u00E1ch xem tr\u01B0\u1EDBc kh\u1EDBp v\u1EDBi s\u1ED1 \u1EA3nh s\u1EBD t\u1EA3i l\u00EAn."], false);
        }
        return;
      }

      var errors = [];
      if (maxRemaining <= 0) {
        queuedFiles = [];
        syncInputFiles();
        queuedFiles = Array.prototype.slice.call(input.files || []);
        renderPreviews();
        setFeedback(["Tin \u0111\u0103ng \u0111\u00E3 c\u00F3 \u0111\u1EE7 5 \u1EA3nh. H\u00E3y x\u00F3a b\u1EDBt \u1EA3nh hi\u1EC7n c\u00F3 n\u1EBFu mu\u1ED1n t\u1EA3i \u1EA3nh m\u1EDBi."], true);
        return;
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

      if (!syncInputFiles()) {
        queuedFiles = Array.prototype.slice.call(input.files || []);
        renderPreviews();
        var fallbackErrors = validateFileList(queuedFiles);
        fallbackErrors.unshift("Tr\u00ECnh duy\u1EC7t kh\u00F4ng h\u1ED7 tr\u1EE3 \u0111\u1ED3ng b\u1ED9 danh s\u00E1ch k\u00E9o-th\u1EA3/x\u00F3a t\u1EEBng t\u1EC7p; danh s\u00E1ch xem tr\u01B0\u1EDBc \u0111\u00E3 \u0111\u01B0\u1EE3c c\u1EADp nh\u1EADt theo \u0111\u00FAng khung ch\u1ECDn t\u1EC7p g\u1ED1c.");
        setFeedback(fallbackErrors, true);
        return;
      }

      renderPreviews();
      setFeedback(errors, errors.length > 0);
    }

    input.addEventListener("change", function () {
      addCandidates(input.files);
    });

    if (dropArea && canSyncInput) {
      dropArea.addEventListener("click", function (event) {
        if (!canSyncInput || maxRemaining <= 0) {
          return;
        }
        var target = event.target;
        if (target && target.closest && target.closest('label[for="room-images-input"], #room-images-input, button, a')) {
          return;
        }
        input.click();
      });

      ["dragenter", "dragover"].forEach(function (type) {
        dropArea.addEventListener(type, function (event) {
          if (!canSyncInput) {
            return;
          }
          event.preventDefault();
          event.stopPropagation();
          zone.classList.add("is-dragover");
          dropArea.classList.add("is-dragover");
        });
      });

      dropArea.addEventListener("dragleave", function (event) {
        event.preventDefault();
        event.stopPropagation();
        if (event.relatedTarget && dropArea.contains(event.relatedTarget)) {
          return;
        }
        zone.classList.remove("is-dragover");
        dropArea.classList.remove("is-dragover");
      });

      dropArea.addEventListener("drop", function (event) {
        event.preventDefault();
        event.stopPropagation();
        zone.classList.remove("is-dragover");
        dropArea.classList.remove("is-dragover");
        if (!canSyncInput) {
          return;
        }
        if (event.dataTransfer && event.dataTransfer.files && event.dataTransfer.files.length) {
          addCandidates(event.dataTransfer.files);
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
