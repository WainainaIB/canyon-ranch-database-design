-- =============================================================
-- Canyon Ranch — Data Warehouse Queries
-- SQL Server / SSMS. Run on CanyonRanchDW, after CanyonRanchDW.sql.
-- These are the four warehouse queries from the final report
-- (Milestone 3), written and tested by the team's Data Analytics
-- Developer. Fictional sample data only.
-- =============================================================
USE CanyonRanchDW;
GO

-- -------------------------------------------------------------
-- Query 1: ROLLUP — total revenue by service category,
-- by property, and by property and year combined.
-- -------------------------------------------------------------
SELECT
  ds.ServiceCategory,
  SUM(f.NetRevenue) AS TotalRevenue
FROM CR_DW.fact_ServiceAppointment f
JOIN CR_DW.dim_Service ds ON f.ServiceKey = ds.ServiceKey
GROUP BY ROLLUP (ds.ServiceCategory);
GO

SELECT
  dp.PropertyName,
  dd.Year,
  ds.ServiceCategory,
  SUM(fsa.NetRevenue) AS TotalRevenue
FROM CR_DW.fact_ServiceAppointment fsa
JOIN CR_DW.dim_Property dp ON fsa.PropertyKey = dp.PropertyKey
JOIN CR_DW.dim_Date dd ON fsa.DateKey = dd.DateKey
JOIN CR_DW.dim_Service ds ON fsa.ServiceKey = ds.ServiceKey
GROUP BY ROLLUP (dp.PropertyName, dd.Year, ds.ServiceCategory)
ORDER BY dp.PropertyName, dd.Year DESC;
GO

-- -------------------------------------------------------------
-- Query 2: GROUPING SETS — appointment counts by property alone,
-- service category alone, property + category, and grand total.
-- -------------------------------------------------------------
SELECT
  dp.PropertyName,
  ds.ServiceCategory,
  SUM(f.AppointmentCount) AS TotalAppointments
FROM CR_DW.fact_ServiceAppointment f
JOIN CR_DW.dim_Property dp ON f.PropertyKey = dp.PropertyKey
JOIN CR_DW.dim_Service ds ON f.ServiceKey = ds.ServiceKey
GROUP BY GROUPING SETS (
  (dp.PropertyName, ds.ServiceCategory),
  (dp.PropertyName),
  (ds.ServiceCategory),
  ()
)
ORDER BY dp.PropertyName, ds.ServiceCategory;
GO

-- -------------------------------------------------------------
-- Query 3: Time-series window function — appointments per property
-- per month, with a 3-month rolling average. Months more than 15%
-- above the rolling average are flagged as seasonal peaks.
-- -------------------------------------------------------------
WITH MonthlyAppointments AS (
  SELECT
    dp.PropertyName,
    dd.Year,
    dd.Month,
    SUM(f.AppointmentCount) AS TotalAppointments
  FROM CR_DW.fact_ServiceAppointment f
  JOIN CR_DW.dim_Property dp ON f.PropertyKey = dp.PropertyKey
  JOIN CR_DW.dim_Date dd ON f.DateKey = dd.DateKey
  GROUP BY dp.PropertyName, dd.Year, dd.Month
)
SELECT
  PropertyName,
  Year,
  Month,
  TotalAppointments,
  AVG(TotalAppointments) OVER (
    PARTITION BY PropertyName
    ORDER BY Year, Month
    ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
  ) AS RollingAvg_3Months,
  CASE
    WHEN TotalAppointments > 1.15 * AVG(TotalAppointments) OVER (
      PARTITION BY PropertyName
      ORDER BY Year, Month
      ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) THEN 'Peak Month'
    ELSE 'Normal'
  END AS TrendFlag
FROM MonthlyAppointments
ORDER BY PropertyName, Year, Month;
GO

-- -------------------------------------------------------------
-- Query 4: Business intelligence — average revenue per guest by
-- package type, property, and visit-frequency tier.
-- Business question: which package / property combinations bring
-- in the highest-spending repeat guests, so management can target
-- loyalty offers at the guests most worth retaining?
-- -------------------------------------------------------------
WITH GuestVisitStats AS (
  SELECT
    f.GuestKey,
    f.PropertyKey,
    COUNT(*) AS TotalVisits,
    SUM(f.NetRevenue) AS TotalRevenue
  FROM CR_DW.fact_ServiceAppointment f
  GROUP BY f.GuestKey, f.PropertyKey
),
GuestTier AS (
  SELECT
    gvs.*,
    CASE
      WHEN TotalVisits >= 10 THEN 'High Frequency'
      WHEN TotalVisits BETWEEN 4 AND 9 THEN 'Medium Frequency'
      ELSE 'Low Frequency'
    END AS VisitTier
  FROM GuestVisitStats gvs
)
SELECT
  dp.PropertyName,
  VisitTier,
  COUNT(*) AS NumberOfGuests,
  AVG(TotalRevenue) AS AvgRevenuePerGuest,
  AVG(TotalVisits) AS AvgVisits
FROM GuestTier gt
JOIN CR_DW.dim_Property dp ON gt.PropertyKey = dp.PropertyKey
GROUP BY dp.PropertyName, VisitTier
ORDER BY dp.PropertyName, VisitTier;
GO
