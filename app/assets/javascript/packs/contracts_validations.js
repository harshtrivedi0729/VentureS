document.addEventListener("DOMContentLoaded", function () {
  console.log("Form called!");
  const form = document.getElementsByClassName('contract-form')[0]

  const fields = {
    title: document.getElementById("contract_title"),
    clientName: document.getElementById("contract_client_name"),
    description: document.getElementById("contract_description"),
    userId: document.getElementById("contract_user_id"),
    status: document.getElementById("contract_status"),
    amount: document.getElementById("contract_amount"),
    startDate: document.getElementById("contract_start_date"),
    endDate: document.getElementById("contract_end_date"),
  };

  const errorIds = {
    title: "error_title",
    clientName: "error_client_name",
    description: "error_description",
    userId: "error_user_id",
    status: "error_status",
    amount: "error_amount",
    startDate: "error_start_date",
    endDate: "error_end_date",
  };

  const lang = document.documentElement.dataset.lang || "en";

  const messages = {
    en: {
      titleRequired: "Title is required",
      clientNameRequired: "Client name is required",
      descriptionRequired: "Description is required",
      userIdRequired: "Contract holder is required",
      statusRequired: "Status is required",
      amountInvalid: "Amount must be greater than 0",
      startYearInvalid: "Start date must have a 4-digit year",
      endYearInvalid: "End date must have a 4-digit year",
      endDateAfterStart: "End date must be after the start date"
    },
    ja: {
      titleRequired: "タイトルは必須です",
      clientNameRequired: "クライアント名は必須です",
      descriptionRequired: "説明は必須です",
      userIdRequired: "契約担当者は必須です",
      statusRequired: "ステータスは必須です",
      amountInvalid: "金額は0より大きくなければなりません",
      startYearInvalid: "開始日は4桁の年でなければなりません",
      endYearInvalid: "終了日は4桁の年でなければなりません",
      endDateAfterStart: "終了日は開始日より後でなければなりません"
    }
  };

  function t(key) {
    return messages[lang][key] || key;
  }

  function setError(fieldKey, message) {
    const field = fields[fieldKey];
    const errorElement = document.getElementById(errorIds[fieldKey]);
    if (field) field.classList.add("error-border");
    if (errorElement) errorElement.textContent = message;
  }

  function clearError(fieldKey) {
    const field = fields[fieldKey];
    const errorElement = document.getElementById(errorIds[fieldKey]);
    if (field) field.classList.remove("error-border");
    if (errorElement) errorElement.textContent = "";
  }

  form.addEventListener("submit", function (event) {
    let isValid = true;

    // Reset all error messages
    for (let key in fields) {
      clearError(key);
    }

    if (!fields.title.value.trim()) {
      setError("title", t("titleRequired"));
      isValid = false;
    }

    if (!fields.clientName.value.trim()) {
      setError("clientName", t("clientNameRequired"));
      isValid = false;
    }

    if (!fields.description.value.trim()) {
      setError("description", t("descriptionRequired"));
      isValid = false;
    }

    if (!fields.userId.value) {
      setError("userId", t("userIdRequired"));
      isValid = false;
    }

    if (!fields.status.value) {
      setError("status", t("statusRequired"));
      isValid = false;
    }

    const amountValue = parseFloat(fields.amount.value);
    if (isNaN(amountValue) || amountValue <= 0) {
      setError("amount", t("amountInvalid"));
      isValid = false;
    }

    if (fields.startDate.value && fields.endDate.value) {
      const startDate = new Date(fields.startDate.value);
      const endDate = new Date(fields.endDate.value);

      if (startDate.getFullYear().toString().length !== 4) {
        setError("startDate", t("startYearInvalid"));
        isValid = false;
      }

      if (endDate.getFullYear().toString().length !== 4) {
        setError("endDate", t("endYearInvalid"));
        isValid = false;
      }

      if (endDate <= startDate) {
        setError("endDate", t("endDateAfterStart"));
        isValid = false;
      }
    }

    if (!isValid) {
      event.preventDefault();
    }
  });
});