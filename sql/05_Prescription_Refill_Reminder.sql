/* ============================================================================
   Query Activity: Prescription_Refill_Reminder_Audience
   Purpose: Calculates each active prescription's estimated "days supply
            remaining" (LastFillDate + DaysSupply) and selects patients whose
            supply will run out within 5 days, who still have refills
            remaining, and who have not been reminded for this fill cycle.
   Target Data Extension: Audience_Prescription_Refill_Reminder (Overwrite)
   Automation: Runs daily at 05:00 via "Daily_Patient_Engagement_Batch"
               automation -> triggers Email Send Activity
               "Prescription_Refill_Reminder_Email".
   ============================================================================ */

SELECT
    pm.PatientID,                                        -- Unique patient identifier
    pm.SubscriberKey,                                     -- Sendable relationship key
    pm.EmailAddress,                                      -- Send target
    pm.FirstName,                                         -- Personalization field
    ph.PrescriptionID,                                     -- Needed to update RefillReminderSentDate post-send
    ph.MedicationName,                                     -- Displayed in the email body
    ph.Dosage,                                             -- Displayed in the email body
    ph.PharmacyName,                                       -- Displayed for refill pickup context
    ph.RefillsRemaining,                                    -- Used to decide refill vs. "contact provider" messaging
    DATEADD(day, ph.DaysSupply, ph.LastFillDate) AS EstimatedRunOutDate,
        -- Calculated field: the date the current supply is expected to run out
    DATEDIFF(day, GETDATE(), DATEADD(day, ph.DaysSupply, ph.LastFillDate)) AS DaysUntilRunOut
        -- Number of days remaining until the patient runs out; drives urgency copy in AMPscript
FROM
    Patient_Master AS pm
INNER JOIN
    Prescription_History AS ph
        ON pm.PatientID = ph.PatientID
INNER JOIN
    Patient_Preferences AS pp
        ON pm.PatientID = pp.PatientID
WHERE
    pm.PatientStatus = 'Active'                             -- Only active patients
    AND pm.EmailOptIn = 1                                     -- Respect master email opt-in
    AND pp.DoNotContact = 0                                    -- Respect global suppression
    AND pp.PrescriptionRemindersOptIn = 1                       -- Respect specific opt-in
    AND ph.IsActive = 1                                          -- Only active prescriptions
    AND ph.RefillsRemaining > 0                                   -- Must have refills available
    AND DATEADD(day, ph.DaysSupply, ph.LastFillDate)              -- Supply run-out date...
            BETWEEN GETDATE() AND DATEADD(day, 5, GETDATE())         -- ...falls within the next 5 days
    AND (
            ph.RefillReminderSentDate IS NULL                        -- Never reminded for this fill, OR
            OR ph.RefillReminderSentDate < ph.LastFillDate             -- reminder predates the current fill cycle
        )
ORDER BY
    DaysUntilRunOut ASC;                                            -- Most urgent (running out soonest) first
