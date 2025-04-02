document.getElementById('upload').addEventListener('change', function(event) {
  let reader = new FileReader();
  reader.onload = function() {
    document.getElementById('profilePreview').src = reader.result;
  }
  reader.readAsDataURL(event.target.files[0]);
});


document.addEventListener("DOMContentLoaded", function() {
  var flashToast = document.getElementById("flashToast");
  if (flashToast) {
    var toast = new bootstrap.Toast(flashToast);
    toast.show();
  }
});

document.getElementById('upload').addEventListener('change', function(event) {
  let reader = new FileReader();
  reader.onload = function() {
    document.getElementById('profilePreview').src = reader.result;
  }
  reader.readAsDataURL(event.target.files[0]);
});



document.getElementById("upload").addEventListener("change", function(event) {
  var reader = new FileReader();
  reader.onload = function() {
    document.getElementById("profilePreview").src = reader.result;
  };
  reader.readAsDataURL(event.target.files[0]);
});

