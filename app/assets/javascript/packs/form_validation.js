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