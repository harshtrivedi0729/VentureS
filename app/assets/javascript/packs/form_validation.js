document.addEventListener("DOMContentLoaded", function () {
  const form = document.getElementById("login-form");

  if (form) {
    form.addEventListener("submit", function (event) {
      let isValid = true;

      // Email validation
      const email = document.getElementById("email");
      const emailError = document.getElementById("email-error");
      const emailPattern = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
      if (!emailPattern.test(email.value.trim())) {
        emailError.textContent = "<%= t('sessions.invalid_email') %>";
        isValid = false;
      } else {
        emailError.textContent = "";
      }

      // Password validation
      const password = document.getElementById("password");
      const passwordError = document.getElementById("password-error");
      if (password.value.length < 6) {
        passwordError.textContent = "<%= t('sessions.password_min_length') %>";
        isValid = false;
      } else {
        passwordError.textContent = "";
      }

      // Prevent form submission if validation fails
      if (!isValid) {
        event.preventDefault();
      }
    });
  }
});