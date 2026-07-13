/* ============================================================================
   Query Activity: Active_Newsletter_Subscribers
   Purpose: Builds the send audience for the Monthly Health Newsletter.
            Combines full patients who have opted in via Patient_Preferences
            with standalone newsletter-only signups from
            Health_Newsletter_Subscribers, de-duplicating on email address.
   Target Data Extension: Audience_Monthly_Newsletter (Overwrite)
   Automation: Runs monthly on the 1st at 08:00 via
               "Monthly_Newsletter_Batch" automation -> triggers
               Email Send Activity "Monthly_Health_Newsletter_Email".
   ============================================================================ */

SELECT
    source.PatientID,                                    -- Null for newsletter-only signups
    source.SubscriberKey,                                 -- Sendable relationship key
    source.EmailAddress,                                  -- Send target (de-duplication key)
    source.FirstName,                                     -- Personalization field
    source.TopicsOfInterest                                -- Used to select relevant Health Tips content blocks
FROM
    (
        -- Branch 1: Full patients who opted into the newsletter via Preference Center
        SELECT
            pm.PatientID,
            pm.SubscriberKey,
            pm.EmailAddress,
            pm.FirstName,
            NULL AS TopicsOfInterest                       -- Full patients don't set explicit topics (yet)
        FROM
            Patient_Master AS pm
        INNER JOIN
            Patient_Preferences AS pp
                ON pm.PatientID = pp.PatientID
        WHERE
            pm.PatientStatus = 'Active'
            AND pm.EmailOptIn = 1
            AND pp.DoNotContact = 0
            AND pp.NewsletterOptIn = 1

        UNION ALL

        -- Branch 2: Standalone newsletter-only subscribers (not necessarily patients)
        SELECT
            hns.PatientID,
            hns.SubscriberKey,
            hns.EmailAddress,
            hns.FirstName,
            hns.TopicsOfInterest
        FROM
            Health_Newsletter_Subscribers AS hns
        WHERE
            hns.SubscriptionStatus = 'Active'
    ) AS source
GROUP BY
    source.PatientID, source.SubscriberKey, source.EmailAddress,
    source.FirstName, source.TopicsOfInterest
    -- GROUP BY used here (rather than DISTINCT) to collapse any patient who appears
    -- in both branches (e.g., a patient who separately signed up via the standalone
    -- newsletter CloudPage before their EHR record was matched).
ORDER BY
    source.EmailAddress ASC;
