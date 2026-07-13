/* ============================================================================
   Query Activity: Duplicate_Patient_Cleanup
   Purpose: Data hygiene query that identifies likely duplicate patient
            records based on matching normalized (lowercased, trimmed) email
            address AND matching DateOfBirth + LastName. Surfaces all but the
            most recently modified record per duplicate group for manual
            review/merge by Marketing Operations. Does NOT auto-delete.
   Target Data Extension: Audience_Duplicate_Patient_Review (Overwrite)
   Automation: Runs weekly (Sundays 02:00) via "Weekly_Data_Hygiene_Batch"
               automation. Output is reviewed manually; no automated send
               is triggered from this query.
   ============================================================================ */

SELECT
    dup.PatientID,
    dup.EmailAddress,
    dup.FirstName,
    dup.LastName,
    dup.DateOfBirth,
    dup.ModifiedDate,
    dup.DuplicateGroupKey,                                -- Grouping key used by ops to cluster duplicate records
    dup.RowRankInGroup                                     -- 1 = most recently modified (likely the "surviving" record)
FROM
    (
        SELECT
            pm.PatientID,
            pm.EmailAddress,
            pm.FirstName,
            pm.LastName,
            pm.DateOfBirth,
            pm.ModifiedDate,
            -- Duplicate grouping key: normalized email + last name + DOB
            LOWER(LTRIM(RTRIM(pm.EmailAddress))) + '|' +
                LOWER(LTRIM(RTRIM(pm.LastName))) + '|' +
                CONVERT(varchar(10), pm.DateOfBirth, 23) AS DuplicateGroupKey,
            -- Rank each record within its duplicate group, most recently modified = 1
            ROW_NUMBER() OVER (
                PARTITION BY
                    LOWER(LTRIM(RTRIM(pm.EmailAddress))),
                    LOWER(LTRIM(RTRIM(pm.LastName))),
                    pm.DateOfBirth
                ORDER BY
                    pm.ModifiedDate DESC
            ) AS RowRankInGroup
        FROM
            Patient_Master AS pm
    ) AS dup
WHERE
    dup.DuplicateGroupKey IN (
        -- Only include groups that actually have more than one record
        SELECT
            LOWER(LTRIM(RTRIM(pm2.EmailAddress))) + '|' +
                LOWER(LTRIM(RTRIM(pm2.LastName))) + '|' +
                CONVERT(varchar(10), pm2.DateOfBirth, 23)
        FROM
            Patient_Master AS pm2
        GROUP BY
            LOWER(LTRIM(RTRIM(pm2.EmailAddress))),
            LOWER(LTRIM(RTRIM(pm2.LastName))),
            pm2.DateOfBirth
        HAVING
            COUNT(*) > 1
    )
ORDER BY
    dup.DuplicateGroupKey, dup.RowRankInGroup ASC;
