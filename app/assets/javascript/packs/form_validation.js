document.addEventListener("DOMContentLoaded", function () {
  const form = document.getElementById("signup-form");

  if (form) {
    form.addEventListener("submit", function (event) {
      let isValid = true;

      // Name validation
      const name = document.getElementById("name");
      const nameError = document.getElementById("name-error");
      if (name.value.trim() === "") {
        nameError.textContent = "Name is required.";
        isValid = false;
      } else {
        nameError.textContent = "";
      }

      // Email validation
      const email = document.getElementById("email");
      const emailError = document.getElementById("email-error");
      const emailPattern = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
      if (!emailPattern.test(email.value.trim())) {
        emailError.textContent = "Enter a valid email address.";
        isValid = false;
      } else {
        emailError.textContent = "";
      }

      // Password validation
      const password = document.getElementById("password");
      const passwordError = document.getElementById("password-error");
      if (password.value.length < 6) {
        passwordError.textContent = "Password must be at least 6 characters.";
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
