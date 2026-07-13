/* ============================================================================
   Query Activity: Monthly_Engagement_Report
   Purpose: Aggregates Send_Log data from the previous calendar month into a
            per-message-type engagement summary (volume, delivery rate, open
            rate, click rate). Used for the internal Marketing Ops monthly
            reporting dashboard/export.
   Target Data Extension: Report_Monthly_Engagement_Summary (Overwrite)
   Automation: Runs monthly on the 2nd at 06:00 via
               "Monthly_Reporting_Batch" automation -> results exported via
               a File Transfer Activity to the reporting SFTP location.
   ============================================================================ */

SELECT
    MessageType,                                          -- Category of communication (Appointment Reminder, Welcome, etc.)
    Channel,                                               -- Email or SMS
    COUNT(SendLogID) AS TotalSends,                        -- Total messages sent for this type/channel in the period
    SUM(CASE WHEN DeliveryStatus = 'Delivered' THEN 1 ELSE 0 END) AS TotalDelivered,
        -- Count of successfully delivered messages
    SUM(CASE WHEN DeliveryStatus = 'Bounced' THEN 1 ELSE 0 END) AS TotalBounced,
        -- Count of bounced messages
    SUM(CASE WHEN OpenedFlag = 1 THEN 1 ELSE 0 END) AS TotalOpens,
        -- Count of opened messages
    SUM(CASE WHEN ClickedFlag = 1 THEN 1 ELSE 0 END) AS TotalClicks,
        -- Count of messages with at least one click
    CAST(
        SUM(CASE WHEN DeliveryStatus = 'Delivered' THEN 1 ELSE 0 END) AS DECIMAL(10,2)
    ) / NULLIF(COUNT(SendLogID), 0) * 100 AS DeliveryRatePct,
        -- Delivery rate percentage; NULLIF guards against divide-by-zero
    CAST(
        SUM(CASE WHEN OpenedFlag = 1 THEN 1 ELSE 0 END) AS DECIMAL(10,2)
    ) / NULLIF(SUM(CASE WHEN DeliveryStatus = 'Delivered' THEN 1 ELSE 0 END), 0) * 100 AS OpenRatePct,
        -- Open rate percentage based on delivered messages; NULLIF guards against divide-by-zero
    CAST(
        SUM(CASE WHEN ClickedFlag = 1 THEN 1 ELSE 0 END) AS DECIMAL(10,2)
    ) / NULLIF(SUM(CASE WHEN OpenedFlag = 1 THEN 1 ELSE 0 END), 0) * 100 AS ClickToOpenRatePct
        -- Click-to-open rate based on opened messages; NULLIF guards against divide-by-zero
FROM
    Send_Log
WHERE
    SendDate >= DATEADD(month, DATEDIFF(month, 0, GETDATE()) - 1, 0)  -- First day of previous calendar month
    AND SendDate < DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)     -- First day of current calendar month (exclusive)
GROUP BY
    MessageType, Channel
ORDER BY
    MessageType ASC, Channel ASC;
