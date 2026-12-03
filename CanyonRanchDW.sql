-- =============================================================
-- Canyon Ranch - Data Warehouse (CR_DW)
-- SQL Server / SSMS. Fictional sample data only.
--
-- Run AFTER CanyonRanchDB_Updated.sql and CanyonRanchSampleData.sql.
-- The script creates its own CanyonRanchDW database and loads it
-- from CanyonRanchDB.
--
-- Design (Milestone 3):
-- * Star schema in the CR_DW schema: one fact table and six
--   dimensions, all with INT IDENTITY surrogate keys. Each dimension
--   keeps its OLTP business key (GuestID, ServiceID, ...) for
--   traceability back to CanyonRanchDB.
-- * Fact table fact_ServiceAppointment. Grain: one row per service
--   appointment. Measures, all fully additive across every
--   dimension:
--     NetRevenue       service revenue earned; StandardPrice for a
--                      completed appointment, 0 for cancelled or
--                      no-show ones (complimentary services are free)
--     DurationMinutes  service minutes delivered (completed only)
--     AppointmentCount 1 per booked appointment, any status
--   A semi-additive measure (one that cannot be summed over time,
--   such as a membership balance) would need a periodic snapshot
--   fact; it does not occur at appointment grain.
-- * dim_Date holds every date from 2000-01-01 to 2010-12-31, the
--   operating history the brief specifies, with day, month,
--   quarter, year, day of week and a peak-season flag.
--   Peak season = January to April, the high season at the
--   flagship Tucson resort (an assumption; the case gives no
--   exact dates).
-- * dim_Guest is a Slowly Changing Dimension Type 2. Address
--   (City, State), Email and LoyaltyTier keep their history in new
--   rows with StartDate, EndDate and IsCurrent, maintained by
--   CR_DW.usp_ApplyGuestChange. Name corrections would be handled
--   as Type 1 (overwrite).
-- * Every fact-to-dimension foreign key is added with ALTER TABLE,
--   named explicitly, ON DELETE NO ACTION / ON UPDATE NO ACTION.
-- * Extra-credit ETL: INSERT...SELECT from CanyonRanchDB, followed
--   by a reconciliation query against the relational source.
-- =============================================================

CREATE DATABASE CanyonRanchDW;
GO

USE CanyonRanchDW;
GO

CREATE SCHEMA CR_DW;
GO

-- -------------------------------------------------------------
-- Dimensions
-- -------------------------------------------------------------
CREATE TABLE CR_DW.dim_Date (
  DateKey      INT          NOT NULL,   -- yyyymmdd
  FullDate     DATE         NOT NULL,
  Year         INT          NOT NULL,
  Quarter      TINYINT      NOT NULL,
  Month        TINYINT      NOT NULL,
  MonthName    NVARCHAR(10) NOT NULL,
  Day          TINYINT      NOT NULL,
  Weekday      TINYINT      NOT NULL,   -- Sunday = 1 ... Saturday = 7
  DayName      NVARCHAR(10) NOT NULL,
  IsWeekend    BIT          NOT NULL,
  IsPeakSeason BIT          NOT NULL,   -- January-April
  PRIMARY KEY (DateKey)
);

CREATE TABLE CR_DW.dim_Guest (
  GuestKey    INT IDENTITY(1,1) NOT NULL,
  GuestID     NCHAR(7)     NOT NULL,
  FirstName   NVARCHAR(25) NOT NULL,
  LastName    NVARCHAR(25) NOT NULL,
  Email       NVARCHAR(25) NOT NULL,
  City        NVARCHAR(25) NOT NULL,
  State       NVARCHAR(25) NOT NULL,
  LoyaltyTier NVARCHAR(25) NOT NULL,
  StartDate   DATE         NOT NULL,
  EndDate     DATE         NULL,
  IsCurrent   BIT          NOT NULL DEFAULT 1,
  PRIMARY KEY (GuestKey)
);

CREATE TABLE CR_DW.dim_Service (
  ServiceKey      INT IDENTITY(1,1) NOT NULL,
  ServiceID       NCHAR(7)      NOT NULL,
  ServiceName     NVARCHAR(25)  NOT NULL,
  ServiceCategory NVARCHAR(25)  NOT NULL,
  StandardPrice   DECIMAL(10,2) NOT NULL,
  DurationMinutes INT           NOT NULL,
  PRIMARY KEY (ServiceKey)
);

CREATE TABLE CR_DW.dim_Staff (
  StaffKey  INT IDENTITY(1,1) NOT NULL,
  StaffID   NCHAR(7)     NOT NULL,
  FirstName NVARCHAR(25) NOT NULL,
  LastName  NVARCHAR(25) NOT NULL,
  Role      NVARCHAR(25) NOT NULL,
  PRIMARY KEY (StaffKey)
);

CREATE TABLE CR_DW.dim_Property (
  PropertyKey  INT IDENTITY(1,1) NOT NULL,
  PropertyID   NCHAR(7)     NOT NULL,
  PropertyName NVARCHAR(25) NOT NULL,
  Location     NVARCHAR(25) NOT NULL,
  PropertyType NVARCHAR(25) NOT NULL,
  PRIMARY KEY (PropertyKey)
);

CREATE TABLE CR_DW.dim_Package (
  PackageKey  INT IDENTITY(1,1) NOT NULL,
  PackageID   NCHAR(7)     NOT NULL,
  PackageName NVARCHAR(25) NOT NULL,
  Season      NVARCHAR(25) NULL,
  RoomType    NVARCHAR(25) NULL,
  NoOfNights  INT          NULL,
  PRIMARY KEY (PackageKey)
);

-- -------------------------------------------------------------
-- Fact table
-- PackageKey is NULL for stays booked without a package
-- (for example SpaClub visits).
-- -------------------------------------------------------------
CREATE TABLE CR_DW.fact_ServiceAppointment (
  FactKey          INT IDENTITY(1,1) NOT NULL,
  DateKey          INT           NOT NULL,
  GuestKey         INT           NOT NULL,
  ServiceKey       INT           NOT NULL,
  StaffKey         INT           NOT NULL,
  PropertyKey      INT           NOT NULL,
  PackageKey       INT           NULL,
  AppointmentID    INT           NOT NULL,   -- degenerate dimension (OLTP key)
  NetRevenue       DECIMAL(10,2) NOT NULL,
  DurationMinutes  INT           NOT NULL,
  AppointmentCount INT           NOT NULL DEFAULT 1,
  PRIMARY KEY (FactKey)
);
GO

-- -------------------------------------------------------------
-- Foreign keys, added with ALTER TABLE and explicitly named.
-- ON DELETE NO ACTION / ON UPDATE NO ACTION: dimension records
-- must never be hard-deleted, or historical fact rows are orphaned,
-- and surrogate keys never change.
-- -------------------------------------------------------------
ALTER TABLE CR_DW.fact_ServiceAppointment
  ADD CONSTRAINT FK_Fact_Date
  FOREIGN KEY (DateKey) REFERENCES CR_DW.dim_Date (DateKey)
  ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE CR_DW.fact_ServiceAppointment
  ADD CONSTRAINT FK_Fact_Guest
  FOREIGN KEY (GuestKey) REFERENCES CR_DW.dim_Guest (GuestKey)
  ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE CR_DW.fact_ServiceAppointment
  ADD CONSTRAINT FK_Fact_Service
  FOREIGN KEY (ServiceKey) REFERENCES CR_DW.dim_Service (ServiceKey)
  ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE CR_DW.fact_ServiceAppointment
  ADD CONSTRAINT FK_Fact_Staff
  FOREIGN KEY (StaffKey) REFERENCES CR_DW.dim_Staff (StaffKey)
  ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE CR_DW.fact_ServiceAppointment
  ADD CONSTRAINT FK_Fact_Property
  FOREIGN KEY (PropertyKey) REFERENCES CR_DW.dim_Property (PropertyKey)
  ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE CR_DW.fact_ServiceAppointment
  ADD CONSTRAINT FK_Fact_Package
  FOREIGN KEY (PackageKey) REFERENCES CR_DW.dim_Package (PackageKey)
  ON DELETE NO ACTION ON UPDATE NO ACTION;
GO

-- -------------------------------------------------------------
-- dim_Date population: recursive CTE, 2000-01-01 to 2010-12-31.
-- The weekday number is computed from a known Sunday (1900-01-07),
-- and day and month names come from CHOOSE, so the result does not
-- depend on the server's DATEFIRST or language settings.
-- -------------------------------------------------------------
WITH Dates AS (
  SELECT CAST('2000-01-01' AS DATE) AS FullDate
  UNION ALL
  SELECT DATEADD(DAY, 1, FullDate)
  FROM Dates
  WHERE FullDate < '2010-12-31'
)
INSERT INTO CR_DW.dim_Date
  (DateKey, FullDate, Year, Quarter, Month, MonthName, Day, Weekday, DayName, IsWeekend, IsPeakSeason)
SELECT
  CAST(CONVERT(CHAR(8), d.FullDate, 112) AS INT),
  d.FullDate,
  YEAR(d.FullDate),
  DATEPART(QUARTER, d.FullDate),
  MONTH(d.FullDate),
  CHOOSE(MONTH(d.FullDate), N'January', N'February', N'March', N'April', N'May', N'June',
         N'July', N'August', N'September', N'October', N'November', N'December'),
  DAY(d.FullDate),
  w.Weekday,
  CHOOSE(w.Weekday, N'Sunday', N'Monday', N'Tuesday', N'Wednesday', N'Thursday', N'Friday', N'Saturday'),
  CASE WHEN w.Weekday IN (1, 7) THEN 1 ELSE 0 END,
  CASE WHEN MONTH(d.FullDate) BETWEEN 1 AND 4 THEN 1 ELSE 0 END
FROM Dates AS d
CROSS APPLY (SELECT DATEDIFF(DAY, '19000107', d.FullDate) % 7 + 1 AS Weekday) AS w
OPTION (MAXRECURSION 0);
GO

-- -------------------------------------------------------------
-- SCD Type 2 maintenance for dim_Guest.
-- Call it when a guest's address, e-mail or loyalty tier changes.
-- It closes the current row (EndDate = day before the change,
-- IsCurrent = 0) and inserts a new current row. Parameters left
-- NULL keep their current value; if nothing changes, no row is
-- added.
-- -------------------------------------------------------------
CREATE OR ALTER PROCEDURE CR_DW.usp_ApplyGuestChange
    @GuestID       NCHAR(7),
    @EffectiveDate DATE,
    @Email         NVARCHAR(25) = NULL,
    @City          NVARCHAR(25) = NULL,
    @State         NVARCHAR(25) = NULL,
    @LoyaltyTier   NVARCHAR(25) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @CurrentKey   INT,
            @CurrentStart DATE,
            @FirstName    NVARCHAR(25),
            @LastName     NVARCHAR(25),
            @OldEmail     NVARCHAR(25),
            @OldCity      NVARCHAR(25),
            @OldState     NVARCHAR(25),
            @OldTier      NVARCHAR(25);

    SELECT @CurrentKey   = GuestKey,
           @CurrentStart = StartDate,
           @FirstName    = FirstName,
           @LastName     = LastName,
           @OldEmail     = Email,
           @OldCity      = City,
           @OldState     = State,
           @OldTier      = LoyaltyTier
    FROM CR_DW.dim_Guest
    WHERE GuestID = @GuestID
      AND IsCurrent = 1;

    IF @CurrentKey IS NULL
    BEGIN
        RAISERROR('Guest %s has no current row in dim_Guest.', 16, 1, @GuestID);
        RETURN;
    END;

    IF @EffectiveDate <= @CurrentStart
    BEGIN
        RAISERROR('The change must take effect after the current row''s StartDate.', 16, 1);
        RETURN;
    END;

    SET @Email       = ISNULL(@Email, @OldEmail);
    SET @City        = ISNULL(@City, @OldCity);
    SET @State       = ISNULL(@State, @OldState);
    SET @LoyaltyTier = ISNULL(@LoyaltyTier, @OldTier);

    IF @Email = @OldEmail AND @City = @OldCity AND @State = @OldState AND @LoyaltyTier = @OldTier
    BEGIN
        PRINT 'No tracked attribute changed; dim_Guest is unchanged.';
        RETURN;
    END;

    BEGIN TRANSACTION;

    UPDATE CR_DW.dim_Guest
    SET EndDate   = DATEADD(DAY, -1, @EffectiveDate),
        IsCurrent = 0
    WHERE GuestKey = @CurrentKey;

    INSERT INTO CR_DW.dim_Guest
      (GuestID, FirstName, LastName, Email, City, State, LoyaltyTier, StartDate, EndDate, IsCurrent)
    VALUES
      (@GuestID, @FirstName, @LastName, @Email, @City, @State, @LoyaltyTier, @EffectiveDate, NULL, 1);

    COMMIT TRANSACTION;
END;
GO

-- -------------------------------------------------------------
-- Extra-credit ETL: load dimensions and fact from CanyonRanchDB.
-- Transformations:
-- * LoyaltyTier is derived from lifetime visits (No_Of_Visits):
--   10+ = High Frequency, 4-9 = Medium Frequency, 1-3 = Low Frequency.
-- * SCD Type 2 initial load: one current row per guest, StartDate =
--   the guest's first stay (2000-01-01 if none), EndDate = NULL.
-- * Fact rows look up surrogate keys by business key; the guest row
--   is the version in effect on the appointment date.
-- * DateKey = appointment date as yyyymmdd.
-- * NetRevenue and DurationMinutes count completed appointments only.
-- -------------------------------------------------------------
INSERT INTO CR_DW.dim_Guest
  (GuestID, FirstName, LastName, Email, City, State, LoyaltyTier, StartDate, EndDate, IsCurrent)
SELECT
  g.GuestID, g.FirstName, g.LastName, g.Email, g.City, g.State,
  CASE
    WHEN g.No_Of_Visits >= 10 THEN N'High Frequency'
    WHEN g.No_Of_Visits >= 4  THEN N'Medium Frequency'
    ELSE N'Low Frequency'
  END,
  COALESCE(MIN(s.ArrivalDate), CAST('2000-01-01' AS DATE)),
  NULL,
  1
FROM CanyonRanchDB.booking.GUEST AS g
LEFT JOIN CanyonRanchDB.booking.STAY AS s ON s.GuestID = g.GuestID
GROUP BY g.GuestID, g.FirstName, g.LastName, g.Email, g.City, g.State, g.No_Of_Visits;
GO

INSERT INTO CR_DW.dim_Service
  (ServiceID, ServiceName, ServiceCategory, StandardPrice, DurationMinutes)
SELECT s.ServiceID, s.ServiceName, sc.CategoryName, s.StandardPrice, s.DurationMinutes
FROM CanyonRanchDB.service.SERVICE AS s
JOIN CanyonRanchDB.service.SERVICECATEGORY AS sc ON sc.CategoryID = s.CategoryID;
GO

INSERT INTO CR_DW.dim_Staff (StaffID, FirstName, LastName, Role)
SELECT StaffID, FirstName, LastName, Role
FROM CanyonRanchDB.staff.STAFF;
GO

INSERT INTO CR_DW.dim_Property (PropertyID, PropertyName, Location, PropertyType)
SELECT PropertyID, PropertyName, Location, PropertyType
FROM CanyonRanchDB.property.PROPERTY;
GO

INSERT INTO CR_DW.dim_Package (PackageID, PackageName, Season, RoomType, NoOfNights)
SELECT PackageID, PackageName, Season, RoomType, NoOfNights
FROM CanyonRanchDB.package.PACKAGE;
GO

INSERT INTO CR_DW.fact_ServiceAppointment
  (DateKey, GuestKey, ServiceKey, StaffKey, PropertyKey, PackageKey,
   AppointmentID, NetRevenue, DurationMinutes, AppointmentCount)
SELECT
  CAST(CONVERT(CHAR(8), sa.ScheduledDateTime, 112) AS INT),
  dg.GuestKey,
  ds.ServiceKey,
  dst.StaffKey,
  dp.PropertyKey,
  dpk.PackageKey,
  sa.AppointmentID,
  CASE WHEN sa.Status = N'Completed' THEN svc.StandardPrice   ELSE 0 END,
  CASE WHEN sa.Status = N'Completed' THEN svc.DurationMinutes ELSE 0 END,
  1
FROM CanyonRanchDB.service.SERVICEAPPOINTMENT AS sa
JOIN CanyonRanchDB.booking.STAY     AS st  ON st.StayID     = sa.StayID
JOIN CanyonRanchDB.service.SERVICE  AS svc ON svc.ServiceID = sa.ServiceID
JOIN CR_DW.dim_Guest                AS dg  ON dg.GuestID    = st.GuestID
                                          AND CAST(sa.ScheduledDateTime AS DATE) >= dg.StartDate
                                          AND (dg.EndDate IS NULL
                                               OR CAST(sa.ScheduledDateTime AS DATE) <= dg.EndDate)
JOIN CR_DW.dim_Service              AS ds  ON ds.ServiceID  = sa.ServiceID
JOIN CR_DW.dim_Staff                AS dst ON dst.StaffID   = sa.StaffID
JOIN CR_DW.dim_Property             AS dp  ON dp.PropertyID = st.PropertyID
LEFT JOIN CR_DW.dim_Package         AS dpk ON dpk.PackageID = st.PackageID;
GO

-- -------------------------------------------------------------
-- Verification 1: row counts
-- -------------------------------------------------------------
SELECT 'dim_Date' AS TableName, COUNT(*) AS [RowCount] FROM CR_DW.dim_Date
UNION ALL SELECT 'dim_Guest', COUNT(*) FROM CR_DW.dim_Guest
UNION ALL SELECT 'dim_Service', COUNT(*) FROM CR_DW.dim_Service
UNION ALL SELECT 'dim_Staff', COUNT(*) FROM CR_DW.dim_Staff
UNION ALL SELECT 'dim_Property', COUNT(*) FROM CR_DW.dim_Property
UNION ALL SELECT 'dim_Package', COUNT(*) FROM CR_DW.dim_Package
UNION ALL SELECT 'fact_ServiceAppointment', COUNT(*) FROM CR_DW.fact_ServiceAppointment;
GO

-- -------------------------------------------------------------
-- Verification 2: the warehouse reconciles with the relational
-- source (same appointment count and the same completed-service
-- revenue, in total and by property).
-- -------------------------------------------------------------
WITH SourceTotals AS (
  SELECT p.PropertyName,
         COUNT(*) AS Appointments,
         SUM(CASE WHEN sa.Status = N'Completed' THEN s.StandardPrice ELSE 0 END) AS Revenue
  FROM CanyonRanchDB.service.SERVICEAPPOINTMENT AS sa
  JOIN CanyonRanchDB.service.SERVICE    AS s  ON s.ServiceID   = sa.ServiceID
  JOIN CanyonRanchDB.booking.STAY       AS st ON st.StayID     = sa.StayID
  JOIN CanyonRanchDB.property.PROPERTY  AS p  ON p.PropertyID  = st.PropertyID
  GROUP BY p.PropertyName
),
WarehouseTotals AS (
  SELECT dp.PropertyName,
         SUM(f.AppointmentCount) AS Appointments,
         SUM(f.NetRevenue)       AS Revenue
  FROM CR_DW.fact_ServiceAppointment AS f
  JOIN CR_DW.dim_Property AS dp ON dp.PropertyKey = f.PropertyKey
  GROUP BY dp.PropertyName
)
SELECT
  s.PropertyName,
  s.Appointments AS SourceAppointments,
  w.Appointments AS WarehouseAppointments,
  s.Revenue      AS SourceRevenue,
  w.Revenue      AS WarehouseRevenue,
  CASE WHEN s.Appointments = w.Appointments AND s.Revenue = w.Revenue
       THEN 'Match' ELSE 'MISMATCH' END AS Result
FROM SourceTotals AS s
LEFT JOIN WarehouseTotals AS w ON w.PropertyName = s.PropertyName
ORDER BY s.PropertyName;
GO

-- -------------------------------------------------------------
-- SCD Type 2 demonstration: Kate Smith (G000001) moves from
-- Dallas, TX to Scottsdale, AZ on 2007-01-01. Her 2006 appointments
-- stay linked to the Dallas row; the Scottsdale row becomes current.
-- -------------------------------------------------------------
EXEC CR_DW.usp_ApplyGuestChange
    @GuestID       = N'G000001',
    @EffectiveDate = '2007-01-01',
    @City          = N'Scottsdale',
    @State         = N'AZ';

SELECT GuestKey, GuestID, FirstName, LastName, City, State, LoyaltyTier,
       StartDate, EndDate, IsCurrent
FROM CR_DW.dim_Guest
WHERE GuestID = N'G000001'
ORDER BY StartDate;
GO
