/* ============================================================================
   Query Activity: Inactive_Patients_ReEngagement
   Purpose: Identifies patients with no visit, email open/click, or profile
            activity in the last 18 months, for exclusion from routine sends
            and inclusion in a separate win-back/re-engagement campaign
            (outside the scope of this project's standard reminders).
   Target Data Extension: Audience_Inactive_Patients (Overwrite)
   Automation: Runs monthly on the 1st at 03:00 via
               "Monthly_Data_Hygiene_Batch" automation. Output is reviewed
               by the Marketing Ops team before any re-engagement send.
   ============================================================================ */

SELECT
    pm.PatientID,                                       -- Unique patient identifier
    pm.SubscriberKey,                                    -- Sendable relationship key
    pm.EmailAddress,                                     -- Contact target for potential win-back campaign
    pm.FirstName,                                        -- Personalization field
    pm.LastVisitDate,                                     -- Last completed appointment date
    pm.LastActivityDate,                                   -- Last activity of any kind
    DATEDIFF(month, pm.LastActivityDate, GETDATE()) AS MonthsInactive
        -- Drives segmentation tiering (18-24 months vs. 24+ months) for
        -- differentiated win-back messaging strategies
FROM
    Patient_Master AS pm
WHERE
    pm.PatientStatus = 'Active'                            -- Still marked active in the EHR, but engagement has lapsed
    AND pm.LastActivityDate <= DATEADD(month, -18, GETDATE())  -- No activity in 18+ months
    AND NOT EXISTS (
        -- Exclude anyone with a future appointment already scheduled;
        -- they are not truly "inactive" even if past activity is old.
        SELECT 1
        FROM Appointment_Schedule AS aps
        WHERE aps.PatientID = pm.PatientID
          AND aps.AppointmentStatus IN ('Scheduled', 'Confirmed')
          AND aps.AppointmentDate > GETDATE()
    )
ORDER BY
    MonthsInactive DESC;                                      -- Longest-inactive patients first
