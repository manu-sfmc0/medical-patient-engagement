/* ============================================================================
   Query Activity: Missed_Appointments_Followup
   Purpose: Identifies appointments marked as "No-Show" in the last 24 hours
            so a follow-up/reschedule email can be triggered. Helps reduce
            repeat no-shows and supports patient re-engagement.
   Target Data Extension: Audience_Missed_Appointment_Followup (Overwrite)
   Automation: Runs daily at 06:00 via "Daily_Patient_Engagement_Batch"
               automation -> triggers Email Send Activity
               "Missed_Appointment_Followup_Email".
   ============================================================================ */

SELECT
    pm.PatientID,                                    -- Unique patient identifier
    pm.SubscriberKey,                                 -- Sendable relationship key
    pm.EmailAddress,                                  -- Send target
    pm.FirstName,                                     -- Personalization field
    aps.AppointmentID,                                -- Reference to the missed appointment
    aps.AppointmentType,                              -- Type of appointment missed
    aps.AppointmentDate,                              -- Original scheduled date/time
    aps.ProviderName,                                 -- Provider the patient missed
    aps.ClinicLocation,                               -- Clinic location for rescheduling context
    ISNULL(noshow.NoShowCountLast90Days, 0) AS NoShowCountLast90Days
        -- Count of no-shows in the last 90 days, used to flag high-risk patients
        -- for outreach prioritization in the email subject line logic (AMPscript IF block)
FROM
    Patient_Master AS pm
INNER JOIN
    Appointment_Schedule AS aps
        ON pm.PatientID = aps.PatientID
LEFT JOIN
    (
        -- Pre-aggregated subquery: counts no-shows per patient over the last 90 days
        -- Kept separate from the main join to avoid inflating row counts and to
        -- keep the window/aggregate logic simple and performant.
        SELECT
            PatientID,
            COUNT(AppointmentID) AS NoShowCountLast90Days
        FROM
            Appointment_Schedule
        WHERE
            AppointmentStatus = 'No-Show'
            AND AppointmentDate >= DATEADD(day, -90, GETDATE())  -- 90-day lookback window
        GROUP BY
            PatientID
    ) AS noshow
        ON noshow.PatientID = pm.PatientID
WHERE
    pm.PatientStatus = 'Active'                        -- Only active patients
    AND pm.EmailOptIn = 1                               -- Respect email opt-in
    AND aps.AppointmentStatus = 'No-Show'                -- Only missed appointments
    AND aps.AppointmentDate >= DATEADD(hour, -24, GETDATE())  -- Missed within the last 24 hours
    AND aps.AppointmentDate < GETDATE()                  -- Must be in the past (sanity check)
ORDER BY
    aps.AppointmentDate DESC;                            -- Most recently missed first
