-- =============================================================
-- Canyon Ranch - Data Warehouse Queries (Milestone 3)
-- SQL Server / SSMS. Run on CanyonRanchDW, after CanyonRanchDW.sql.
-- Fictional sample data only.
--
-- Revenue = fact_ServiceAppointment.NetRevenue, the standard price
-- of completed appointments (cancelled and no-show appointments
-- and complimentary services contribute 0). AppointmentCount
-- counts every booked appointment, whatever its status.
-- =============================================================
USE CanyonRanchDW;
GO

-- -------------------------------------------------------------
-- Query 1 (ROLLUP): total revenue at three levels:
--   (1) by service category,
--   (2) by property,
--   (3) by property and year combined.
-- Part A rolls up by service category; Part B rolls up property
-- and year, which returns the property-and-year rows, a subtotal
-- per property and the grand total. Part B is sorted by property
-- and by year descending, with each property's subtotal after its
-- years and the grand total last.
-- -------------------------------------------------------------

-- Part A: revenue by service category, with the grand total
SELECT
  CASE WHEN GROUPING(ds.ServiceCategory) = 1
       THEN N'All categories' ELSE ds.ServiceCategory END AS ServiceCategory,
  SUM(f.NetRevenue) AS TotalRevenue
FROM CR_DW.fact_ServiceAppointment AS f
JOIN CR_DW.dim_Service AS ds ON ds.ServiceKey = f.ServiceKey
GROUP BY ROLLUP (ds.ServiceCategory)
ORDER BY GROUPING(ds.ServiceCategory), TotalRevenue DESC;
GO

-- Part B: revenue by property and year, property subtotals and the grand total
SELECT
  CASE WHEN GROUPING(dp.PropertyName) = 1
       THEN N'All properties' ELSE dp.PropertyName END AS PropertyName,
  CASE WHEN GROUPING(dd.Year) = 1
       THEN N'All years' ELSE CAST(dd.Year AS NVARCHAR(4)) END AS [Year],
  CASE
    WHEN GROUPING(dp.PropertyName) = 1 THEN N'Grand total'
    WHEN GROUPING(dd.Year) = 1         THEN N'Property total'
    ELSE N'Property and year'
  END AS AggregationLevel,
  SUM(f.NetRevenue) AS TotalRevenue
FROM CR_DW.fact_ServiceAppointment AS f
JOIN CR_DW.dim_Property AS dp ON dp.PropertyKey = f.PropertyKey
JOIN CR_DW.dim_Date     AS dd ON dd.DateKey     = f.DateKey
GROUP BY ROLLUP (dp.PropertyName, dd.Year)
ORDER BY GROUPING(dp.PropertyName), dp.PropertyName, GROUPING(dd.Year), dd.Year DESC;
GO

-- -------------------------------------------------------------
-- Query 2 (GROUPING SETS): appointment counts by
--   (a) property alone, (b) service category alone,
--   (c) property and service category together, (d) grand total.
-- GROUPING() labels each row's level, so a subtotal is never
-- mistaken for a missing value.
-- -------------------------------------------------------------
SELECT
  CASE
    WHEN GROUPING(dp.PropertyName) = 0 AND GROUPING(ds.ServiceCategory) = 0 THEN N'(c) Property and category'
    WHEN GROUPING(dp.PropertyName) = 0                                      THEN N'(a) Property'
    WHEN GROUPING(ds.ServiceCategory) = 0                                   THEN N'(b) Service category'
    ELSE N'(d) Grand total'
  END AS AggregationLevel,
  CASE WHEN GROUPING(dp.PropertyName) = 1
       THEN N'All properties' ELSE dp.PropertyName END AS PropertyName,
  CASE WHEN GROUPING(ds.ServiceCategory) = 1
       THEN N'All categories' ELSE ds.ServiceCategory END AS ServiceCategory,
  SUM(f.AppointmentCount) AS TotalAppointments
FROM CR_DW.fact_ServiceAppointment AS f
JOIN CR_DW.dim_Property AS dp ON dp.PropertyKey = f.PropertyKey
JOIN CR_DW.dim_Service  AS ds ON ds.ServiceKey  = f.ServiceKey
GROUP BY GROUPING SETS (
  (dp.PropertyName),
  (ds.ServiceCategory),
  (dp.PropertyName, ds.ServiceCategory),
  ()
)
ORDER BY AggregationLevel, PropertyName, ServiceCategory;
GO

-- -------------------------------------------------------------
-- Query 3 (time-series window function): appointments per property
-- per calendar month, with a 3-month rolling average (the current
-- month and the two before it). Months whose appointments exceed the
-- rolling average by more than 15% are flagged as potential seasonal
-- peaks.
-- * Every property gets a row for every month between the first and
--   last appointment in the warehouse, including months with no
--   appointments (0), so the 3-row window always covers 3 calendar
--   months.
-- * The average is computed in DECIMAL, not INT, so it is not
--   truncated.
-- * A month is only flagged once a full 3-month window exists.
-- * IsPeakSeason (January-April) is shown so the flagged months can be
--   compared with the assumed Tucson high season.
-- -------------------------------------------------------------
WITH MonthSpine AS (
  SELECT DISTINCT dd.Year, dd.Month, dd.MonthName, dd.IsPeakSeason
  FROM CR_DW.dim_Date AS dd
  WHERE dd.DateKey BETWEEN (SELECT MIN(DateKey) FROM CR_DW.fact_ServiceAppointment)
                       AND (SELECT MAX(DateKey) FROM CR_DW.fact_ServiceAppointment)
),
MonthlyCounts AS (
  SELECT f.PropertyKey, dd.Year, dd.Month,
         SUM(f.AppointmentCount) AS Appointments
  FROM CR_DW.fact_ServiceAppointment AS f
  JOIN CR_DW.dim_Date AS dd ON dd.DateKey = f.DateKey
  GROUP BY f.PropertyKey, dd.Year, dd.Month
),
PropertyMonths AS (
  SELECT dp.PropertyName, ms.Year, ms.Month, ms.MonthName, ms.IsPeakSeason,
         ISNULL(mc.Appointments, 0) AS Appointments
  FROM CR_DW.dim_Property AS dp
  CROSS JOIN MonthSpine AS ms
  LEFT JOIN MonthlyCounts AS mc
         ON mc.PropertyKey = dp.PropertyKey
        AND mc.Year  = ms.Year
        AND mc.Month = ms.Month
),
Rolling AS (
  SELECT
    PropertyName, Year, Month, MonthName, IsPeakSeason, Appointments,
    AVG(CAST(Appointments AS DECIMAL(10,2))) OVER (
      PARTITION BY PropertyName
      ORDER BY Year, Month
      ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS RollingAvg3Months,
    COUNT(*) OVER (
      PARTITION BY PropertyName
      ORDER BY Year, Month
      ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS MonthsInWindow
  FROM PropertyMonths
)
SELECT
  PropertyName,
  Year,
  Month,
  MonthName,
  IsPeakSeason,
  Appointments,
  CAST(RollingAvg3Months AS DECIMAL(10,2)) AS RollingAvg3Months,
  CASE
    WHEN MonthsInWindow = 3
     AND Appointments > 1.15 * RollingAvg3Months THEN 'Potential peak'
    ELSE 'Normal'
  END AS TrendFlag
FROM Rolling
ORDER BY PropertyName, Year, Month;
GO

-- -------------------------------------------------------------
-- Query 4 (business intelligence; Section 3.2 requirement
-- "average revenue per guest by package type, property, and visit
-- frequency tier").
--
-- Business question: which visit-frequency tiers spend the most on
-- services per guest, overall, at each property and on each
-- package?
--
-- Decision supported: management can direct loyalty offers and
-- package upgrades at the property/package combinations where
-- repeat (Medium and High Frequency) guests spend clearly more
-- than first-time guests, and review packages where they do not.
--
-- * Joins the fact table to dim_Guest, dim_Property and dim_Package.
-- * LoyaltyTier comes from dim_Guest (from lifetime visits). It is
--   the tier on the guest row in effect at the time of each
--   appointment (SCD Type 2).
-- * A guest is counted once per group by business key (GuestID),
--   however many dim_Guest versions they have.
-- * Stays without a package are reported as 'No package'.
-- -------------------------------------------------------------
WITH GuestSpend AS (
  SELECT
    dg.GuestID,
    dg.LoyaltyTier,
    dp.PropertyName,
    ISNULL(dpk.PackageName, N'No package') AS PackageName,
    f.NetRevenue,
    f.AppointmentCount
  FROM CR_DW.fact_ServiceAppointment AS f
  JOIN CR_DW.dim_Guest    AS dg  ON dg.GuestKey    = f.GuestKey
  JOIN CR_DW.dim_Property AS dp  ON dp.PropertyKey = f.PropertyKey
  LEFT JOIN CR_DW.dim_Package AS dpk ON dpk.PackageKey = f.PackageKey
)
SELECT
  CASE
    WHEN GROUPING(PropertyName) = 0 THEN N'Property and tier'
    WHEN GROUPING(PackageName)  = 0 THEN N'Package and tier'
    ELSE N'Tier'
  END AS BreakdownLevel,
  CASE WHEN GROUPING(PropertyName) = 1 THEN N'All properties' ELSE PropertyName END AS PropertyName,
  CASE WHEN GROUPING(PackageName)  = 1 THEN N'All packages'   ELSE PackageName  END AS PackageName,
  LoyaltyTier,
  COUNT(DISTINCT GuestID)                                              AS Guests,
  SUM(NetRevenue)                                                      AS TotalRevenue,
  CAST(SUM(NetRevenue) / COUNT(DISTINCT GuestID) AS DECIMAL(10,2))     AS AvgRevenuePerGuest,
  CAST(SUM(AppointmentCount) * 1.0 / COUNT(DISTINCT GuestID) AS DECIMAL(10,2)) AS AvgAppointmentsPerGuest
FROM GuestSpend
GROUP BY GROUPING SETS (
  (LoyaltyTier),
  (PropertyName, LoyaltyTier),
  (PackageName, LoyaltyTier)
)
ORDER BY
  GROUPING(PropertyName) + GROUPING(PackageName) DESC,   -- tier summary first
  GROUPING(PropertyName),                                -- then by property
  PropertyName, PackageName, AvgRevenuePerGuest DESC;
GO
