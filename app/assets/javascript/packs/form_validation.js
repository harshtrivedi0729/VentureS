document.addEventListener("DOMContentLoaded", function () {
  const form = document.getElementById("login-form");

  if (form) {
    form.addEventListener("submit", function (event) {
      let isValid = true;

      // Email validation
      const email = document.getElementById("email");
      const emailError = document.getElementById("email-error");
      const emailPattern = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;

      if (!email.value.trim()) {
        emailError.textContent = "Email is required";
        email.classList.add("is-invalid");
        isValid = false;
      } else if (!emailPattern.test(email.value.trim())) {
        emailError.textContent = "Invalid Email format";
        email.classList.add("is-invalid");
        isValid = false;
      } else {
        emailError.textContent = "";
        email.classList.remove("is-invalid");
      }

      // Password validation
      const password = document.getElementById("password");
      const passwordError = document.getElementById("password-error");

      if (!password.value.trim()) {
        passwordError.textContent = "Password is required";
        password.classList.add("is-invalid");
        isValid = false;
      } else if (password.value.length < 8) {
        passwordError.textContent = "Password must be at least 8 characters";
        password.classList.add("is-invalid");
        isValid = false;
      } else {
        passwordError.textContent = "";
        password.classList.remove("is-invalid");
      }

      // Prevent form submission if validation fails
      if (!isValid) {
        event.preventDefault();
      }

    });
  }
});



document.addEventListener("DOMContentLoaded", function () {
  const otpForm = document.getElementById("otp-form");
  const otpInput = document.getElementById("otp-input");
  const otpError = document.getElementById("otp-error");
  const otpContainer = document.getElementById("otp-container");
  const otpLength = 6; // OTP length
  let hasClickedSubmit = false; // Track if the user clicked "Verify OTP"

  otpInput.addEventListener("input", function () {
    if (hasClickedSubmit) {
      validateOTP();
    }
  });

  otpForm.addEventListener("submit", function (event) {
    hasClickedSubmit = true; // Enable validation messages after clicking submit
    if (!validateOTP()) {
      event.preventDefault(); // Prevent submission if OTP is invalid
    }
  });

  function validateOTP() {
    const otpValue = otpInput.value.trim();
    const isNumeric = /^\d+$/.test(otpValue);

    if (!otpValue) {
      showError("OTP is required.");
      return false;
    } else if (otpValue.length !== otpLength || !isNumeric) {
      showError(`OTP must be ${otpLength} digits long and contain only numbers.`);
      return false;
    } else {
      hideError();
      return true;
    }
  }

  function showError(message) {
    otpError.textContent = message;
    otpError.style.display = "block";
    otpInput.classList.add("border-danger");
    otpContainer.classList.add("bg-light-danger", "p-2", "rounded");
  }

  function hideError() {
    otpError.style.display = "none";
    otpInput.classList.remove("border-danger");
    otpContainer.classList.remove("bg-light-danger", "p-2", "rounded");
  }
});



document.addEventListener("DOMContentLoaded", function () {
  const TEXT_TYPE_ID = 1; // replace with actual ID of "Text"

  function toggleOptions(selectElement) {
    const selectedValue = parseInt(selectElement.value);
    const questionName = selectElement.dataset.questionName;

    const optionsContainer = document.querySelector(
      `.options-container[data-question-name='${questionName}']`
    );

    if (optionsContainer) {
      if (selectedValue === TEXT_TYPE_ID) {
        optionsContainer.classList.add("d-none");
      } else {
        optionsContainer.classList.remove("d-none");
      }
    }
  }

  document.querySelectorAll(".question-type-select").forEach((select) => {
    toggleOptions(select);
    select.addEventListener("change", function () {
      toggleOptions(this);
    });
  });

  // For dynamically added questions (delegated)
  document.addEventListener("change", function (e) {
    if (e.target && e.target.classList.contains("question-type-select")) {
      toggleOptions(e.target);
    }
  });
});
