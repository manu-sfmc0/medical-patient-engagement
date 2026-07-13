/* ============================================================================
   Query Activity: Recently_Registered_Patients
   Purpose: Identifies patients who registered within the last 24 hours and
            have not yet received their Welcome email. Feeds the Welcome
            Patient email send (typically triggered via a Journey Builder
            entry event in production, modeled here as a batch query for
            portfolio purposes).
   Target Data Extension: Audience_Welcome_Email (Overwrite)
   Automation: Runs every 30 minutes via "New_Patient_Welcome_Automation" ->
               triggers Email Send Activity "Welcome_Patient_Email".
   ============================================================================ */

SELECT
    pm.PatientID,                                    -- Unique patient identifier
    pm.SubscriberKey,                                 -- Sendable relationship key
    pm.EmailAddress,                                  -- Send target
    pm.FirstName,                                     -- Personalization field
    pm.PreferredClinicLocation,                       -- Displayed to confirm registered clinic
    pm.PrimaryCareProvider,                            -- Displayed to introduce assigned provider
    pm.RegistrationDate,                               -- Used to confirm this is a genuinely new registration
    sl.SendLogID                                        -- Used to check whether a Welcome email was already logged
FROM
    Patient_Master AS pm
LEFT JOIN
    Send_Log AS sl
        ON sl.PatientID = pm.PatientID
        AND sl.MessageType = 'Welcome'                   -- Only check for prior Welcome sends
WHERE
    pm.PatientStatus = 'Active'                           -- Only active patients
    AND pm.EmailOptIn = 1                                  -- Respect master email opt-in
    AND pm.RegistrationDate >= DATEADD(hour, -24, GETDATE())  -- Registered within the last 24 hours
    AND sl.SendLogID IS NULL                                -- No Welcome email has been logged yet
ORDER BY
    pm.RegistrationDate ASC;                                 -- Earliest registrants processed first
