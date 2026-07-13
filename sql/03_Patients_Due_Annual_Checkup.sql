/* ============================================================================
   Query Activity: Patients_Due_For_Annual_Checkup
   Purpose: Identifies active patients whose last completed "Annual Checkup"
            appointment was 11+ months ago (i.e., due within the next month
            or already overdue) and who do not already have a future annual
            checkup scheduled. Feeds the Annual Health Check Reminder email.
   Target Data Extension: Audience_Annual_Checkup_Reminder (Overwrite)
   Automation: Runs weekly (Mondays 07:00) via "Weekly_Preventive_Care_Batch"
               automation -> triggers Email Send Activity
               "Annual_Health_Check_Reminder_Email".
   ============================================================================ */

SELECT
    pm.PatientID,                                     -- Unique patient identifier
    pm.SubscriberKey,                                  -- Sendable relationship key
    pm.EmailAddress,                                   -- Send target
    pm.FirstName,                                      -- Personalization field
    pm.PreferredClinicLocation,                        -- Used to suggest scheduling at patient's home clinic
    pm.PrimaryCareProvider,                             -- Displayed as the recommended provider to see
    lastCheckup.LastCheckupDate,                        -- Date of last completed annual checkup
    DATEDIFF(month, lastCheckup.LastCheckupDate, GETDATE()) AS MonthsSinceLastCheckup
        -- Used in AMPscript to dynamically word the urgency of the message
        -- (e.g., "It's been over a year" vs. "Your annual checkup is coming up")
FROM
    Patient_Master AS pm
INNER JOIN
    Patient_Preferences AS pp
        ON pm.PatientID = pp.PatientID
INNER JOIN
    (
        -- Subquery: finds each patient's most recent COMPLETED annual checkup
        SELECT
            PatientID,
            MAX(AppointmentDate) AS LastCheckupDate
        FROM
            Appointment_Schedule
        WHERE
            AppointmentType = 'Annual Checkup'
            AND AppointmentStatus = 'Completed'
        GROUP BY
            PatientID
    ) AS lastCheckup
        ON lastCheckup.PatientID = pm.PatientID
LEFT JOIN
    (
        -- Subquery: excludes patients who already have a FUTURE annual checkup
        -- scheduled so we don't remind someone who has already booked.
        SELECT DISTINCT
            PatientID
        FROM
            Appointment_Schedule
        WHERE
            AppointmentType = 'Annual Checkup'
            AND AppointmentStatus IN ('Scheduled', 'Confirmed')
            AND AppointmentDate > GETDATE()
    ) AS futureCheckup
        ON futureCheckup.PatientID = pm.PatientID
WHERE
    pm.PatientStatus = 'Active'                          -- Only active patients
    AND pm.EmailOptIn = 1                                 -- Respect master email opt-in
    AND pp.DoNotContact = 0                               -- Respect global suppression
    AND pp.AnnualCheckupRemindersOptIn = 1                 -- Respect specific opt-in
    AND futureCheckup.PatientID IS NULL                    -- No future checkup already booked
    AND lastCheckup.LastCheckupDate <= DATEADD(month, -11, GETDATE())  -- 11+ months since last checkup
ORDER BY
    lastCheckup.LastCheckupDate ASC;                        -- Most overdue patients first
