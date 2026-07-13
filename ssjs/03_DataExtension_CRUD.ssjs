<script runat="server" language="javascript">
/* ==============================================================================
   Script: DataExtension_CRUD.ssjs
   Purpose: Demonstrates Create, Read, Update, and Delete operations against
            Data Extensions using the SSJS "Platform.Function" DE methods
            (DataExtension.Init, .Rows.Add, .Rows.Lookup, .Rows.Update, .Rows.Remove).
   Data Extension used: Patient_Preferences (see data-extensions/Patient_Preferences.json)
   ============================================================================== */

Platform.Load("core", "1.1.1");

/* --------------------------------------------------------------------------
   CREATE: Insert a new Patient_Preferences row for a newly registered patient.
   -------------------------------------------------------------------------- */
function createPatientPreferences(patientId) {
  try {
    var de = DataExtension.Init("Patient_Preferences");

    var newRow = {
      PatientID: patientId,
      PreferredChannel: "Email",
      AppointmentRemindersOptIn: true,
      PrescriptionRemindersOptIn: true,
      VaccinationRemindersOptIn: true,
      AnnualCheckupRemindersOptIn: true,
      NewsletterOptIn: false,
      PromotionalOptIn: false,
      PreferredLanguage: "en",
      DoNotContact: false,
      LastUpdatedSource: "EHR Sync",
      ModifiedDate: Now()
    };

    var insertResult = de.Rows.Add(newRow);
    return { success: true, result: insertResult };

  } catch (ex) {
    return { success: false, error: "createPatientPreferences failed: " + Stringify(ex) };
  }
}

/* --------------------------------------------------------------------------
   READ: Retrieve a patient's current preference row.
   -------------------------------------------------------------------------- */
function readPatientPreferences(patientId) {
  try {
    var de = DataExtension.Init("Patient_Preferences");
    var rows = de.Rows.Lookup(["PatientID"], [patientId]);

    if (rows && rows.length > 0) {
      return { success: true, data: rows[0] };
    } else {
      return { success: false, error: "No Patient_Preferences row found for PatientID: " + patientId };
    }

  } catch (ex) {
    return { success: false, error: "readPatientPreferences failed: " + Stringify(ex) };
  }
}

/* --------------------------------------------------------------------------
   UPDATE: Update specific preference fields for a patient.
   -------------------------------------------------------------------------- */
function updatePatientPreferences(patientId, updates) {
  try {
    var de = DataExtension.Init("Patient_Preferences");

    /* Always stamp ModifiedDate on any update for audit purposes */
    updates.ModifiedDate = Now();

    var updateResult = de.Rows.Update(updates, ["PatientID"], [patientId]);
    return { success: true, rowsAffected: updateResult };

  } catch (ex) {
    return { success: false, error: "updatePatientPreferences failed: " + Stringify(ex) };
  }
}

/* --------------------------------------------------------------------------
   DELETE: Remove a preference row (e.g., when a patient record is purged
   per the retention policy defined in data-extensions/README.md).
   -------------------------------------------------------------------------- */
function deletePatientPreferences(patientId) {
  try {
    var de = DataExtension.Init("Patient_Preferences");
    var deleteResult = de.Rows.Remove(["PatientID"], [patientId]);
    return { success: true, rowsRemoved: deleteResult };

  } catch (ex) {
    return { success: false, error: "deletePatientPreferences failed: " + Stringify(ex) };
  }
}

/* --------------------------------------------------------------------------
   Example usage / smoke test of all four CRUD operations.
   -------------------------------------------------------------------------- */
var samplePatientId = "PT-000001";

var createResp = createPatientPreferences(samplePatientId);
Write("Create result: " + Stringify(createResp) + "<br>");

var readResp = readPatientPreferences(samplePatientId);
Write("Read result: " + Stringify(readResp) + "<br>");

var updateResp = updatePatientPreferences(samplePatientId, { NewsletterOptIn: true });
Write("Update result: " + Stringify(updateResp) + "<br>");

/* Delete is commented out in this example to avoid destructive execution;
   uncomment only in a controlled test environment.
var deleteResp = deletePatientPreferences(samplePatientId);
Write("Delete result: " + Stringify(deleteResp) + "<br>");
*/

</script>
