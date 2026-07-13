<script runat="server" language="javascript">
/* ==============================================================================
   Script: Utility_Functions.ssjs
   Purpose: General-purpose reusable utility functions referenced across the
            CloudPages in this project (validation, formatting, ID generation).
   Import pattern: In a real SFMC implementation, this file's functions would
                    live in a single "Utility Snippet" Content Block included
                    via ContentBlockByKey() at the top of each CloudPage, so
                    they are defined exactly once and reused everywhere.
   ============================================================================== */

Platform.Load("core", "1.1.1");

/* --------------------------------------------------------------------------
   isValidEmail(emailAddress)
   Validates basic email format using a regular expression.
   -------------------------------------------------------------------------- */
function isValidEmail(emailAddress) {
  if (!emailAddress || emailAddress.length === 0) {
    return false;
  }
  var emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return emailPattern.test(emailAddress);
}

/* --------------------------------------------------------------------------
   isValidPhone(phoneNumber)
   Validates a US-style 10-digit phone number, stripping common formatting
   characters (dashes, parentheses, spaces) before checking digit count.
   -------------------------------------------------------------------------- */
function isValidPhone(phoneNumber) {
  if (!phoneNumber) {
    return false;
  }
  var digitsOnly = phoneNumber.replace(/[^0-9]/g, "");
  return digitsOnly.length === 10;
}

/* --------------------------------------------------------------------------
   isNotEmpty(value)
   Generic null/undefined/empty-string guard, used before every DE write.
   -------------------------------------------------------------------------- */
function isNotEmpty(value) {
  return (value !== null && value !== undefined && String(value).length > 0);
}

/* --------------------------------------------------------------------------
   generatePatientId()
   Generates a fictional, human-readable Patient ID in the format PT-000001.
   In production, sequence generation would be handled by the source EHR
   system; this is a portfolio-appropriate simulation using a GUID fragment.
   -------------------------------------------------------------------------- */
function generatePatientId() {
  var guidFragment = Platform.Function.GUID().replace(/-/g, "").substring(0, 6).toUpperCase();
  return "PT-" + guidFragment;
}

/* --------------------------------------------------------------------------
   formatDateForDisplay(dateValue, formatPattern)
   Wraps Platform.Function.FormatDate with a safe default pattern and
   null-check, avoiding runtime errors on missing date values.
   -------------------------------------------------------------------------- */
function formatDateForDisplay(dateValue, formatPattern) {
  if (!dateValue) {
    return "N/A";
  }
  var pattern = formatPattern || "MMMM d, yyyy";
  try {
    return Platform.Function.FormatDate(dateValue, pattern);
  } catch (ex) {
    return "N/A";
  }
}

/* --------------------------------------------------------------------------
   sanitizeInput(rawInput)
   Strips potentially dangerous characters from free-text form input before
   it is used in dynamic content or persisted to a Data Extension — a basic
   defensive measure against stored XSS via patient-submitted form fields.
   -------------------------------------------------------------------------- */
function sanitizeInput(rawInput) {
  if (!rawInput) {
    return "";
  }
  return String(rawInput)
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#x27;");
}

/* --------------------------------------------------------------------------
   Example usage / smoke tests
   -------------------------------------------------------------------------- */
Write("isValidEmail test: " + isValidEmail("patient.sample@example.com") + "<br>");
Write("isValidPhone test: " + isValidPhone("(555) 123-4567") + "<br>");
Write("generatePatientId test: " + generatePatientId() + "<br>");
Write("formatDateForDisplay test: " + formatDateForDisplay(Now(), "MMM d, yyyy") + "<br>");
Write("sanitizeInput test: " + sanitizeInput("<" + "script>alert('x')<" + "/script>") + "<br>");

</script>
