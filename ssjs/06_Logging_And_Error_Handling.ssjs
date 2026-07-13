<script runat="server" language="javascript">
/* ==============================================================================
   Script: Logging_And_Error_Handling.ssjs
   Purpose: Reusable, centralized logging and error-handling utility functions
            used across all CloudPages and Script Activities in this project.
            Logs are written to a fictional Error_Log Data Extension (not
            included in the primary schema list since it is an internal
            operational/support table, distinct from the seven business DEs).
   ============================================================================== */

Platform.Load("core", "1.1.1");

/* --------------------------------------------------------------------------
   Utility: logEvent(level, source, message, contextData)
   Writes a structured log entry. Falls back to Write() output (visible in
   CloudPage debug mode) if the logging DE insert itself fails, so logging
   failures never silently disappear.
   Levels: "INFO", "WARN", "ERROR"
   -------------------------------------------------------------------------- */
function logEvent(level, source, message, contextData) {
  try {
    var logDe = DataExtension.Init("System_Error_Log");

    var logRow = {
      LogID: Platform.Function.GUID(),
      LogLevel: level,
      Source: source,             // e.g., "SSJS:DataExtension_CRUD", "CloudPage:PatientRegistration"
      Message: message,
      ContextData: contextData ? Stringify(contextData) : "",
      LoggedDate: Now()
    };

    logDe.Rows.Add(logRow);
    return true;

  } catch (ex) {
    /* If logging itself fails (e.g., DE doesn't exist in a sandbox BU),
       fall back to inline output so the issue is still visible during
       development/testing rather than failing completely silently. */
    Write("<!-- LOGGING FAILURE: " + Stringify(ex) + " | Original message: " + message + " -->");
    return false;
  }
}

/* --------------------------------------------------------------------------
   Utility: tryCatchWrapper(fn, source, fallbackValue)
   Generic wrapper that executes a function, catches any exception, logs it
   via logEvent(), and returns a safe fallback value instead of propagating
   the error and crashing the page/script.
   -------------------------------------------------------------------------- */
function tryCatchWrapper(fn, source, fallbackValue) {
  try {
    return { success: true, result: fn() };
  } catch (ex) {
    logEvent("ERROR", source, "Unhandled exception: " + ex.message, { stack: Stringify(ex) });
    return { success: false, result: fallbackValue, error: ex.message };
  }
}

/* --------------------------------------------------------------------------
   Example usage 1: Direct logging calls at key points in a workflow.
   -------------------------------------------------------------------------- */
logEvent("INFO", "SSJS:Logging_And_Error_Handling", "Script execution started.", null);

/* --------------------------------------------------------------------------
   Example usage 2: Wrapping a risky operation (e.g., a REST call or DE write)
   so failures are logged and handled gracefully rather than surfacing a raw
   server error to the patient on a CloudPage.
   -------------------------------------------------------------------------- */
function riskyDataExtensionWrite() {
  var de = DataExtension.Init("Patient_Preferences");
  // Intentionally simplified example call — in production this would include
  // real field values sourced from validated form input.
  return de.Rows.Add({ PatientID: "PT-000099", ModifiedDate: Now() });
}

var wrappedResult = tryCatchWrapper(riskyDataExtensionWrite, "SSJS:Logging_And_Error_Handling", null);

if (wrappedResult.success) {
  Write("Operation completed successfully.");
} else {
  Write("Operation failed and was logged. Reference support if this persists.");
}

logEvent("INFO", "SSJS:Logging_And_Error_Handling", "Script execution completed.", null);

</script>
