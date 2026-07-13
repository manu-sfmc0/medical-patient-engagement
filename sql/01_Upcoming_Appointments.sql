/* ============================================================================
   Query Activity: Upcoming_Appointments_72HR
   Purpose: Builds the audience for the 72-hour Appointment Reminder email.
            Selects all active patients with a Scheduled/Confirmed appointment
            occurring between 71 and 73 hours from now, who have not yet
            received the 72-hour reminder and who have opted in to
            appointment reminder communications.
   Target Data Extension: Audience_Appointment_Reminder_72HR (Overwrite)
   Automation: Runs hourly via Automation Studio scheduled automation
               "Appointment_Reminder_Cadence" -> triggers Email Send Activity
               "Appointment_Reminder_72HR_Email".
   Author: SFMC Solution Architect (Portfolio Project - Fictional Data)
   ============================================================================ */

SELECT
    pm.PatientID,                                   -- Unique patient identifier, used for AMPscript lookups downstream
    pm.SubscriberKey,                                -- Required for sendable relationship in the Email Send Activity
    pm.EmailAddress,                                 -- Send target email address
    pm.FirstName,                                    -- Used for AMPscript personalization ("Hi [FirstName]")
    pm.PreferredName,                                -- Preferred name overrides FirstName when populated
    aps.AppointmentID,                               -- Needed to update ReminderSent72HR flag post-send
    aps.AppointmentType,                             -- Displayed in the email body (e.g., "Annual Checkup")
    aps.AppointmentDate,                             -- Displayed and used for countdown/formatting in AMPscript
    aps.ProviderName,                                -- Displayed in the email body
    aps.ClinicLocation,                              -- Displayed in the email body
    aps.IsTelehealth                                 -- Used to conditionally show telehealth join instructions
FROM
    Patient_Master AS pm
INNER JOIN
    Appointment_Schedule AS aps
        ON pm.PatientID = aps.PatientID              -- Join patient master to their appointment records
INNER JOIN
    Patient_Preferences AS pp
        ON pm.PatientID = pp.PatientID                -- Join to check communication preferences
WHERE
    pm.PatientStatus = 'Active'                       -- Only communicate with active patients
    AND pm.EmailOptIn = 1                              -- Respect master email opt-in
    AND pp.DoNotContact = 0                            -- Respect global suppression flag
    AND pp.AppointmentRemindersOptIn = 1               -- Respect specific appointment reminder opt-in
    AND aps.AppointmentStatus IN ('Scheduled', 'Confirmed')  -- Exclude cancelled/completed appointments
    AND aps.ReminderSent72HR = 0                       -- Prevent duplicate sends
    AND aps.AppointmentDate BETWEEN DATEADD(hour, 71, GETDATE())  -- Lower bound of the 72-hour window
                                 AND DATEADD(hour, 73, GETDATE()) -- Upper bound of the 72-hour window
ORDER BY
    aps.AppointmentDate ASC;                           -- Process soonest appointments first
