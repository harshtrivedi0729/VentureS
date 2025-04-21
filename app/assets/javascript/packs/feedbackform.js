document.addEventListener("DOMContentLoaded", function () {
    let questionIndex = $("#questions .question-fields").length; // Ensure unique index

    // Fetch the options for the question type dropdown
    let questionTypeOptions = $("#question-type-options").data("options");

    // Remove Option
    $(document).on("click", ".remove-option", function (e) {
        e.preventDefault();
        $(this).closest(".option-fields").remove();
    });

    // Remove Question
    $(document).on("click", ".remove-question", function (e) {
        e.preventDefault();
        $(this).closest(".question-fields").remove();
    });

    // Add Option (Ensure Unique Index for Each Option)
    $(document).on("click", ".add-option", function (e) {
        e.preventDefault();
        let container = $(this).closest(".options-container");
        let questionName = container.data("question-name");
        let newOptionIndex = container.find(".option-fields").length;

        let newOptionHTML = `
<div class="option-fields mb-2">
  <input type="text" name="${questionName}[options_attributes][${newOptionIndex}][option_text]" class="form-control fs-5" placeholder="Enter Option" required>
  <input type="hidden" name="${questionName}[options_attributes][${newOptionIndex}][_destroy]" value="false">
  <a href="#" class="btn btn-danger btn-sm remove-option">Remove Option</a>
</div>
`;
        container.append(newOptionHTML);
    });

    // Add Question (Ensure Unique Indexing for Each Question)
    $(document).on("click", ".add-question", function (e) {
        e.preventDefault();

        let newQuestionHTML = `
<div class="question-fields border p-3 mb-3">
<label class="form-label fs-5 fw-bold">Enter Question</label>
<input type="text" name="form[questions_attributes][${questionIndex}][question_text]" class="form-control fs-5" required>

<label class="form-label fs-5 fw-bold mt-2">Question Type</label>
<select name="form[questions_attributes][${questionIndex}][question_type_id]" class="form-select fs-5 question-type-dropdown" required>
<option value="">Choose Question Type</option>
${questionTypeOptions}
</select>

<div class="mt-3 options-container" data-question-name="form[questions_attributes][${questionIndex}]">
<div class="option-fields mb-2">
  <input type="text" name="form[questions_attributes][${questionIndex}][options_attributes][0][option_text]" class="form-control fs-5" placeholder="Enter Option" required>
  <input type="hidden" name="form[questions_attributes][${questionIndex}][options_attributes][0][_destroy]" value="false">
  <a href="#" class="btn btn-danger btn-sm remove-option">Remove Option</a>
</div>
<a href="#" class="btn btn-secondary btn-sm add-option mt-2">Add Option</a>
</div>

<input type="hidden" name="form[questions_attributes][${questionIndex}][_destroy]" value="false">
<a href="#" class="btn btn-danger btn-sm remove-question mt-2">Remove Question</a>
</div>
`;

        // Append the new question to the questions container
        $("#questions").append(newQuestionHTML);

        // Increment the question index for the next question
        questionIndex++;

    });
});



document.addEventListener("DOMContentLoaded", function () {
    document.getElementsByClassName("feedback-form").addEventListener("submit", function (event) {
        console.log( document.getElementsByClassName("feedback-form"))
        let isValid = true;
        let errorMessage = "This question is mandatory to answer.";

        document.querySelectorAll(".form-group").forEach((group) => {
            let input = group.querySelector("input, select, textarea");
            let errorDiv = group.querySelector(".error-message");

            if (errorDiv) errorDiv.remove(); // Remove existing errors

            if (!input || (input.value.trim() === "" || (input.type === "checkbox" && !input.checked))) {
                isValid = false;
                let error = document.createElement("div");
                error.className = "error-message text-danger mt-2";
                error.innerText = errorMessage;
                group.appendChild(error);
            }
        });

        if (!isValid) {
            event.preventDefault(); // Stop form submission if invalid
        }
    });
});


document.addEventListener("DOMContentLoaded", function () {
    let submitButton = document.getElementById("submitFormBtn");

    submitButton.addEventListener("click", function (event) {
        let isValid = true;

        // Validate text input fields
        document.querySelectorAll(".required-text").forEach(function (input) {
            let errorContainer = getErrorContainer(input);
            if (!input.value.trim()) {
                isValid = false;
                showError(input, errorContainer, "You have to answer this question.");
            } else {
                removeError(input, errorContainer);
            }
        });

        // Validate dropdown fields
        document.querySelectorAll(".required-select").forEach(function (select) {
            let errorContainer = getErrorContainer(select);
            if (select.value.trim() === "" || select.value === "Select") {
                isValid = false;
                showError(select, errorContainer, "You must select an option.");
            } else {
                removeError(select, errorContainer);
            }
        });

        // Validate checkbox groups
        document.querySelectorAll(".checkbox-group").forEach(function (group) {
            let checkboxes = group.querySelectorAll(".required-checkbox");
            let isChecked = Array.from(checkboxes).some(checkbox => checkbox.checked);
            let errorContainer = getErrorContainer(group);

            if (!isChecked) {
                isValid = false;
                showError(group, errorContainer, "You must select at least one option.");
            } else {
                removeError(group, errorContainer);
            }
        });

        // Validate radio button groups
        document.querySelectorAll(".radio-group").forEach(function (group) {
            let radios = group.querySelectorAll(".required-radio");
            let isChecked = Array.from(radios).some(radio => radio.checked);
            let errorContainer = getErrorContainer(group);

            if (!isChecked) {
                isValid = false;
                showError(group, errorContainer, "You must select one option.");
            } else {
                removeError(group, errorContainer);
            }
        });

        if (!isValid) {
            event.preventDefault(); // Prevent form submission if validation fails
        }
    });

    // Function to show an inline error message
    function showError(element, errorContainer, message) {
        element.classList.add("border", "border-danger", "rounded");
        errorContainer.innerHTML = `<small class="text-danger">${message}</small>`;
    }

    // Function to remove error highlighting and message
    function removeError(element, errorContainer) {
        element.classList.remove("border", "border-danger", "rounded");
        errorContainer.innerHTML = "";
    }

    // Function to get or create the error message container
    function getErrorContainer(element) {
        let errorContainer = element.nextElementSibling;
        if (!errorContainer || !errorContainer.classList.contains("error-message")) {
            errorContainer = document.createElement("div");
            errorContainer.classList.add("error-message");
            element.parentNode.insertBefore(errorContainer, element.nextSibling);
        }
        return errorContainer;
    }

    // ** Remove validation error when user types in text input **
    document.querySelectorAll(".required-text").forEach(function (input) {
        input.addEventListener("input", function () {
            let errorContainer = getErrorContainer(input);
            removeError(input, errorContainer);
        });
    });

    // ** Remove validation error when user selects an option from dropdown **
    document.querySelectorAll(".required-select").forEach(function (select) {
        select.addEventListener("change", function () {
            let errorContainer = getErrorContainer(select);
            removeError(select, errorContainer);
        });
    });

    // ** Remove validation error when user selects a checkbox **
    document.querySelectorAll(".checkbox-group .required-checkbox").forEach(function (checkbox) {
        checkbox.addEventListener("change", function () {
            let group = checkbox.closest(".checkbox-group");
            let errorContainer = getErrorContainer(group);
            removeError(group, errorContainer);
        });
    });

    // ** Remove validation error when user selects a radio button **
    document.querySelectorAll(".radio-group .required-radio").forEach(function (radio) {
        radio.addEventListener("change", function () {
            let group = radio.closest(".radio-group");
            let errorContainer = getErrorContainer(group);
            removeError(group, errorContainer);
        });
    });
});

