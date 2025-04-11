document.addEventListener("DOMContentLoaded", function () {
  const form = document.querySelector("form");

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

  function setError(fieldKey, message) {
    const field = fields[fieldKey];
    const errorElement = document.getElementById(errorIds[fieldKey]);
    field.classList.add("error-border");
    errorElement.textContent = message;
  }

  function clearError(fieldKey) {
    const field = fields[fieldKey];
    const errorElement = document.getElementById(errorIds[fieldKey]);
    field.classList.remove("error-border");
    errorElement.textContent = "";
  }

  form.addEventListener("submit", function (event) {
    let isValid = true;

    // Reset all errors and borders
    for (let key in fields) {
      clearError(key);
    }

    // Required field checks
    if (!fields.title.value.trim()) {
      setError("title", "Title is required");
      isValid = false;
    }

    if (!fields.clientName.value.trim()) {
      setError("clientName", "Client name is required");
      isValid = false;
    }

    if (!fields.description.value.trim()) {
      setError("description", "Description is required");
      isValid = false;
    }

    if (!fields.userId.value) {
      setError("userId", "Contract holder is required");
      isValid = false;
    }

    if (!fields.status.value) {
      setError("status", "Status is required");
      isValid = false;
    }

    // Amount validation
    const amountValue = parseFloat(fields.amount.value);
    if (isNaN(amountValue) || amountValue <= 0) {
      setError("amount", "Amount must be greater than 0");
      isValid = false;
    }

    // Start and End Date validations
    if (fields.startDate.value && fields.endDate.value) {
      const startDate = new Date(fields.startDate.value);
      const endDate = new Date(fields.endDate.value);
      const startYear = startDate.getFullYear();
      const endYear = endDate.getFullYear();

      if (startYear.toString().length !== 4) {
        setError("startDate", "Start date must have a 4-digit year");
        isValid = false;
      }

      if (endYear.toString().length !== 4) {
        setError("endDate", "End date must have a 4-digit year");
        isValid = false;
      }

      if (endDate <= startDate) {
        setError("endDate", "End date must be after the start date");
        isValid = false;
      }
    }

    if (!isValid) {
      event.preventDefault();
    }
  });
});
