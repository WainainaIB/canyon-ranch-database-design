-- =============================================================
-- Canyon Ranch — Data Warehouse (CR_DW)
-- SQL Server / SSMS. Fictional sample data only.
--
-- Run AFTER CanyonRanchDB_Updated.sql and
-- CanyonRanchSampleData.sql, on the CanyonRanchDB database.
--
-- What this is, per the final report (Milestone 3):
-- * Star schema in the CR_DW schema, in a CanyonRanchDW database.
-- * Fact table: fact_ServiceAppointment, grain one row per
--   service appointment, measures NetRevenue and AppointmentCount.
-- * Six dimensions, all with INT IDENTITY surrogate keys, keeping
--   the original business key for traceability.
-- * SCD Type 2 on dim_Guest (StartDate, EndDate, IsCurrent).
-- * dim_Date populated with a recursive CTE.
-- * All fact-to-dimension FKs added with ALTER TABLE,
--   ON DELETE NO ACTION / ON UPDATE NO ACTION, explicitly named.
-- * Extra-credit ETL: INSERT...SELECT loads from CanyonRanchDB.
--
-- Documented deviation from the report:
-- * The report says dim_Date runs 2000-01-01 to 2010-12-31, but its
--   own peak-month query finds August 2026 as the peak month, and
--   the sample data in this repo is dated June-August 2026.
--   A 2000-2010 dim_Date cannot join to 2026 fact rows, so the
--   ETL below would load no fact rows. dim_Date is therefore
--   populated 2000-01-01 to 2026-12-31, using the same recursive
--   CTE and the same weekday rule (Sunday = 1, Saturday = 7).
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
  DateKey    INT          NOT NULL,
  FullDate   DATE         NOT NULL,
  Year       INT          NOT NULL,
  Month      INT          NOT NULL,
  Day        INT          NOT NULL,
  Weekday    INT          NOT NULL,
  MonthName  NVARCHAR(25) NOT NULL,
  PRIMARY KEY (DateKey)
);

CREATE TABLE CR_DW.dim_Guest (
  GuestKey   INT IDENTITY(1,1) NOT NULL,
  GuestID    NCHAR(7)     NOT NULL,
  FirstName  NVARCHAR(25) NOT NULL,
  LastName   NVARCHAR(25) NOT NULL,
  Email      NVARCHAR(25) NOT NULL,
  City       NVARCHAR(25) NOT NULL,
  State      NVARCHAR(25) NOT NULL,
  LoyaltyTier NVARCHAR(25) NOT NULL,
  StartDate  DATE         NOT NULL,
  EndDate    DATE         NULL,
  IsCurrent  BIT          NOT NULL DEFAULT 1,
  PRIMARY KEY (GuestKey)
);

CREATE TABLE CR_DW.dim_Service (
  ServiceKey     INT IDENTITY(1,1) NOT NULL,
  ServiceID      NCHAR(7)     NOT NULL,
  ServiceName    NVARCHAR(25) NOT NULL,
  ServiceCategory NVARCHAR(25) NOT NULL,
  StandardPrice  DECIMAL(10,2) NOT NULL,
  DurationMinutes INT          NOT NULL,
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
-- -------------------------------------------------------------
CREATE TABLE CR_DW.fact_ServiceAppointment (
  FactKey       INT IDENTITY(1,1) NOT NULL,
  DateKey       INT          NOT NULL,
  GuestKey      INT          NOT NULL,
  ServiceKey    INT          NOT NULL,
  StaffKey      INT          NOT NULL,
  PropertyKey   INT          NOT NULL,
  PackageKey    INT          NULL,
  AppointmentID INT          NOT NULL,
  NetRevenue    DECIMAL(10,2) NOT NULL,
  DurationMinutes INT         NOT NULL,
  AppointmentCount INT        NOT NULL DEFAULT 1,
  PRIMARY KEY (FactKey)
);
GO

-- -------------------------------------------------------------
-- Foreign keys, added with ALTER TABLE and explicitly named.
-- ON DELETE NO ACTION / ON UPDATE NO ACTION: dimension records
-- must never be hard-deleted, or historical fact rows are orphaned.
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
-- dim_Date population — recursive CTE, 2000-01-01 to 2026-12-31.
-- Weekday: Sunday = 1, Saturday = 7 (DATEPART WEEKDAY, US default).
-- -------------------------------------------------------------
;WITH Dates AS (
  SELECT CAST('2000-01-01' AS DATE) AS FullDate
  UNION ALL
  SELECT DATEADD(DAY, 1, FullDate)
  FROM Dates
  WHERE FullDate < '2026-12-31'
)
INSERT INTO CR_DW.dim_Date (DateKey, FullDate, Year, Month, Day, Weekday, MonthName)
SELECT
  CAST(CONVERT(CHAR(8), FullDate, 112) AS INT) AS DateKey,
  FullDate,
  YEAR(FullDate),
  MONTH(FullDate),
  DAY(FullDate),
  DATEPART(WEEKDAY, FullDate),
  DATENAME(MONTH, FullDate)
FROM Dates
OPTION (MAXRECURSION 0);
GO

-- -------------------------------------------------------------
-- Extra-credit ETL: load dimensions and fact from CanyonRanchDB.
-- LoyaltyTier is derived from No_Of_Visits, matching the
-- visit-frequency tiers in the report's custom BI query:
-- 10+ visits = High Frequency, 4-9 = Medium, otherwise Low.
-- SCD Type 2 initial load: StartDate = first stay date,
-- EndDate = NULL, IsCurrent = 1.
-- -------------------------------------------------------------
INSERT INTO CR_DW.dim_Guest
  (GuestID, FirstName, LastName, Email, City, State, LoyaltyTier, StartDate, EndDate, IsCurrent)
SELECT
  g.GuestID, g.FirstName, g.LastName, g.Email, g.City, g.State,
  CASE
    WHEN g.No_Of_Visits >= 10 THEN N'High Frequency'
    WHEN g.No_Of_Visits BETWEEN 4 AND 9 THEN N'Medium Frequency'
    ELSE N'Low Frequency'
  END,
  MIN(s.ArrivalDate), NULL, 1
FROM CanyonRanchDB.booking.GUEST g
LEFT JOIN CanyonRanchDB.booking.STAY s ON s.GuestID = g.GuestID
GROUP BY g.GuestID, g.FirstName, g.LastName, g.Email, g.City, g.State, g.No_Of_Visits;
GO

INSERT INTO CR_DW.dim_Service
  (ServiceID, ServiceName, ServiceCategory, StandardPrice, DurationMinutes)
SELECT
  s.ServiceID, s.ServiceName, sc.CategoryName, s.StandardPrice, s.DurationMinutes
FROM CanyonRanchDB.service.SERVICE s
JOIN CanyonRanchDB.service.SERVICECATEGORY sc ON sc.CategoryID = s.CategoryID;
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
  CAST(CONVERT(CHAR(8), CAST(sa.ScheduledDateTime AS DATE), 112) AS INT),
  dg.GuestKey, ds.ServiceKey, dstaff.StaffKey, dp.PropertyKey, dpkg.PackageKey,
  sa.AppointmentID, svc.StandardPrice, svc.DurationMinutes, 1
FROM CanyonRanchDB.service.SERVICEAPPOINTMENT sa
JOIN CanyonRanchDB.booking.STAY st ON st.StayID = sa.StayID
JOIN CanyonRanchDB.service.SERVICE svc ON svc.ServiceID = sa.ServiceID
JOIN CR_DW.dim_Guest dg ON dg.GuestID = st.GuestID AND dg.IsCurrent = 1
JOIN CR_DW.dim_Service ds ON ds.ServiceID = sa.ServiceID
JOIN CR_DW.dim_Staff dstaff ON dstaff.StaffID = sa.StaffID
JOIN CR_DW.dim_Property dp ON dp.PropertyID = st.PropertyID
LEFT JOIN CR_DW.dim_Package dpkg ON dpkg.PackageID = st.PackageID;
GO

-- Verification: row counts --
SELECT 'dim_Date' AS TableName, COUNT(*) AS RowCount FROM CR_DW.dim_Date
UNION ALL SELECT 'dim_Guest', COUNT(*) FROM CR_DW.dim_Guest
UNION ALL SELECT 'dim_Service', COUNT(*) FROM CR_DW.dim_Service
UNION ALL SELECT 'dim_Staff', COUNT(*) FROM CR_DW.dim_Staff
UNION ALL SELECT 'dim_Property', COUNT(*) FROM CR_DW.dim_Property
UNION ALL SELECT 'dim_Package', COUNT(*) FROM CR_DW.dim_Package
UNION ALL SELECT 'fact_ServiceAppointment', COUNT(*) FROM CR_DW.fact_ServiceAppointment;
GO
