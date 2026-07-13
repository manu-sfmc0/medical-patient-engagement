/* ============================================================================
   Query Activity: Vaccination_Reminder_Audience
   Purpose: Identifies patients whose next vaccine dose is due within the next
            14 days or is already overdue, and who have not received a
            reminder in the last 7 days (to avoid over-messaging). Feeds the
            Vaccination Reminder email.
   Target Data Extension: Audience_Vaccination_Reminder (Overwrite)
   Automation: Runs weekly (Wednesdays 07:00) via
               "Weekly_Preventive_Care_Batch" automation -> triggers
               Email Send Activity "Vaccination_Reminder_Email".
   ============================================================================ */

SELECT
    pm.PatientID,                                      -- Unique patient identifier
    pm.SubscriberKey,                                   -- Sendable relationship key
    pm.EmailAddress,                                    -- Send target
    pm.FirstName,                                       -- Personalization field
    pm.PreferredClinicLocation,                         -- Suggested location for the vaccine appointment
    vr.VaccinationID,                                    -- Needed to update ReminderSentDate post-send
    vr.VaccineName,                                      -- Displayed in the email (e.g., "Influenza")
    vr.DoseNumber,                                       -- Displayed if relevant (e.g., "Dose 2 of 2")
    vr.NextDueDate,                                      -- Displayed and used for overdue vs. upcoming logic
    CASE
        WHEN vr.NextDueDate < GETDATE() THEN 'Overdue'    -- Flag for AMPscript conditional messaging
        ELSE 'Upcoming'
    END AS ReminderUrgency
FROM
    Patient_Master AS pm
INNER JOIN
    Vaccination_Records AS vr
        ON pm.PatientID = vr.PatientID
INNER JOIN
    Patient_Preferences AS pp
        ON pm.PatientID = pp.PatientID
WHERE
    pm.PatientStatus = 'Active'                          -- Only active patients
    AND pm.EmailOptIn = 1                                 -- Respect master email opt-in
    AND pp.DoNotContact = 0                                -- Respect global suppression
    AND pp.VaccinationRemindersOptIn = 1                    -- Respect specific opt-in
    AND vr.VaccinationStatus IN ('Due', 'Overdue')           -- Only doses that are due or overdue
    AND vr.NextDueDate <= DATEADD(day, 14, GETDATE())         -- Due within the next 14 days (or already past)
    AND (
            vr.ReminderSentDate IS NULL                       -- Never reminded, OR
            OR vr.ReminderSentDate <= DATEADD(day, -7, GETDATE())  -- last reminder was 7+ days ago
        )
ORDER BY
    vr.NextDueDate ASC;                                       -- Most overdue/urgent first
