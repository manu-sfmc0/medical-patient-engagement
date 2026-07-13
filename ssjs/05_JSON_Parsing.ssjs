<script runat="server" language="javascript">
/* ==============================================================================
   Script: JSON_Parsing.ssjs
   Purpose: Demonstrates parsing, building, and safely navigating JSON payloads
            in SSJS — e.g., handling a fictional EHR webhook payload containing
            new appointment data before writing it into Appointment_Schedule.
   ============================================================================== */

Platform.Load("core", "1.1.1");

/* --------------------------------------------------------------------------
   Example fictional inbound JSON payload (as would arrive via a CloudPage
   configured to accept POSTed JSON from an EHR integration, or as the body
   of a REST API response).
   -------------------------------------------------------------------------- */
var rawJsonPayload = '{'
  + '"patientId": "PT-000045",'
  + '"appointment": {'
  +   '"type": "Annual Checkup",'
  +   '"dateTime": "2026-08-02T14:30:00",'
  +   '"provider": "Dr. Amara Chen",'
  +   '"location": "Meridian Health - Riverside Clinic",'
  +   '"telehealth": false'
  + '},'
  + '"metadata": {'
  +   '"source": "EHR_WEBHOOK",'
  +   '"receivedAt": "2026-07-13T08:15:00"'
  + '}'
+ '}';

/* --------------------------------------------------------------------------
   Utility: safeParseJson(jsonString)
   Wraps ParseJSON with error handling since malformed JSON throws an
   exception that would otherwise halt script execution.
   -------------------------------------------------------------------------- */
function safeParseJson(jsonString) {
  try {
    var parsed = Platform.Function.ParseJSON(jsonString);
    return { success: true, data: parsed };
  } catch (ex) {
    return { success: false, error: "JSON parse failure: " + Stringify(ex) };
  }
}

/* --------------------------------------------------------------------------
   Utility: safeGet(obj, path, defaultValue)
   Safely navigates a nested object path (e.g., "appointment.provider")
   without throwing if an intermediate key is missing — the SSJS equivalent
   of optional chaining, since older SSJS engines don't support "?.".
   -------------------------------------------------------------------------- */
function safeGet(obj, path, defaultValue) {
  try {
    var parts = path.split(".");
    var current = obj;
    for (var i = 0; i < parts.length; i++) {
      if (current === null || current === undefined) {
        return defaultValue;
      }
      current = current[parts[i]];
    }
    return (current === undefined || current === null) ? defaultValue : current;
  } catch (ex) {
    return defaultValue;
  }
}

/* --------------------------------------------------------------------------
   Example usage: parse the payload and extract fields for a DE insert.
   -------------------------------------------------------------------------- */
var parseResult = safeParseJson(rawJsonPayload);

if (parseResult.success) {
  var patientId       = safeGet(parseResult.data, "patientId", null);
  var apptType         = safeGet(parseResult.data, "appointment.type", "Unknown");
  var apptDateTime       = safeGet(parseResult.data, "appointment.dateTime", null);
  var providerName          = safeGet(parseResult.data, "appointment.provider", "Unassigned");
  var isTelehealth             = safeGet(parseResult.data, "appointment.telehealth", false);
  var payloadSource               = safeGet(parseResult.data, "metadata.source", "UNKNOWN_SOURCE");

  Write("Parsed appointment for patient " + patientId + ": " + apptType +
        " with " + providerName + " at " + apptDateTime + "<br>");

  /* --------------------------------------------------------------------------
     Building a NEW JSON payload for an outbound API call (e.g., an
     acknowledgement callback to the fictional EHR system).
     -------------------------------------------------------------------------- */
  var ackPayload = {
    status: "received",
    patientId: patientId,
    processedAt: Now(),
    source: payloadSource
  };

  var ackJsonString = Stringify(ackPayload);
  Write("Acknowledgement payload built: " + ackJsonString);

} else {
  Write("Failed to parse inbound JSON payload: " + parseResult.error);
  /* In production: log via InsertDE to an Error_Log DE, see 06_Logging_And_Error_Handling.ssjs */
}

</script>
