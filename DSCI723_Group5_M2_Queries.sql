-- =============================================================
-- Canyon Ranch - Milestone 2 Advanced SQL (Queries 1-6)
-- Run on CanyonRanchDB after CanyonRanchDB_Updated.sql and
-- CanyonRanchSampleData.sql. Each query answers the business
-- question set in the project brief.
--
-- Revenue convention used throughout: service revenue is the
-- StandardPrice of COMPLETED appointments. Cancelled and no-show
-- appointments earn nothing, and complimentary services are free.
-- The data warehouse ETL uses the same rule, so relational and
-- warehouse totals reconcile.
-- =============================================================
USE CanyonRanchDB;
GO

-- -------------------------------------------------------------
-- Query 1 (Multi-table JOIN)
-- Business question: for every stay, who was the guest, where and
-- when did they stay, which package did they buy, what was the
-- total on their folio, and which program coordinator looked
-- after them?
-- PACKAGE and GUESTFOLIO are LEFT JOINs: SpaClub visits have no
-- package, and a stay is listed even before anything is charged.
-- -------------------------------------------------------------
SELECT
    g.FirstName + ' ' + g.LastName       AS GuestName,
    p.PropertyName,
    s.ArrivalDate,
    s.DepartureDate,
    ISNULL(pk.PackageName, N'No package') AS PackageName,
    ISNULL(SUM(f.Amount), 0)             AS TotalCharges,
    c.FirstName + ' ' + c.LastName       AS ProgramCoordinator
FROM booking.STAY AS s
JOIN booking.GUEST       AS g  ON g.GuestID    = s.GuestID
JOIN property.PROPERTY   AS p  ON p.PropertyID = s.PropertyID
JOIN staff.STAFF         AS c  ON c.StaffID    = s.StaffID
LEFT JOIN package.PACKAGE    AS pk ON pk.PackageID = s.PackageID
LEFT JOIN billing.GUESTFOLIO AS f  ON f.StayID     = s.StayID
GROUP BY
    s.StayID, g.FirstName, g.LastName, p.PropertyName,
    s.ArrivalDate, s.DepartureDate, pk.PackageName,
    c.FirstName, c.LastName
ORDER BY s.ArrivalDate, GuestName;
GO

-- -------------------------------------------------------------
-- Query 2 (Aggregate + GROUP BY / HAVING)
-- Business question: at one property, which service categories
-- bring in more than $10,000, and how much does each guest spend
-- in those categories on average?
-- Set @PropertyID to the property to analyse (P000001 = Tucson).
-- Average revenue per guest = total revenue / distinct guests.
-- -------------------------------------------------------------
DECLARE @PropertyID NCHAR(7) = N'P000001';

SELECT
    p.PropertyName,
    sc.CategoryName,
    COUNT(DISTINCT st.GuestID)                       AS Guests,
    SUM(sv.StandardPrice)                            AS TotalRevenue,
    CAST(SUM(sv.StandardPrice) / COUNT(DISTINCT st.GuestID)
         AS DECIMAL(10,2))                           AS AvgRevenuePerGuest
FROM booking.STAY AS st
JOIN property.PROPERTY          AS p  ON p.PropertyID  = st.PropertyID
JOIN service.SERVICEAPPOINTMENT AS sa ON sa.StayID     = st.StayID
JOIN service.SERVICE            AS sv ON sv.ServiceID  = sa.ServiceID
JOIN service.SERVICECATEGORY    AS sc ON sc.CategoryID = sv.CategoryID
WHERE st.PropertyID = @PropertyID
  AND sa.Status = N'Completed'
GROUP BY p.PropertyName, sc.CategoryName
HAVING SUM(sv.StandardPrice) > 10000
ORDER BY TotalRevenue DESC;
GO

-- -------------------------------------------------------------
-- Query 3 (CTE)
-- Business question: what are the five most frequently booked
-- services at each property, and how much revenue do they earn?
-- Bookings count every appointment (any status); revenue counts
-- completed appointments only. Ties at fifth place are broken by
-- revenue, then by service name, so exactly five rows are kept.
-- -------------------------------------------------------------
WITH ServiceBookings AS (
    SELECT
        p.PropertyID,
        p.PropertyName,
        s.ServiceName,
        sc.CategoryName,
        COUNT(*) AS TotalBookings,
        SUM(CASE WHEN sa.Status = N'Completed' THEN s.StandardPrice ELSE 0 END) AS TotalRevenue
    FROM service.SERVICEAPPOINTMENT AS sa
    JOIN booking.STAY            AS st ON st.StayID     = sa.StayID
    JOIN property.PROPERTY       AS p  ON p.PropertyID  = st.PropertyID
    JOIN service.SERVICE         AS s  ON s.ServiceID   = sa.ServiceID
    JOIN service.SERVICECATEGORY AS sc ON sc.CategoryID = s.CategoryID
    GROUP BY p.PropertyID, p.PropertyName, s.ServiceID, s.ServiceName, sc.CategoryName
),
Ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY PropertyID
                              ORDER BY TotalBookings DESC, TotalRevenue DESC, ServiceName) AS BookingRank
    FROM ServiceBookings
)
SELECT PropertyName, BookingRank, ServiceName, CategoryName, TotalBookings, TotalRevenue
FROM Ranked
WHERE BookingRank <= 5
ORDER BY PropertyName, BookingRank;
GO

-- -------------------------------------------------------------
-- Query 4 (Window functions: RANK and LAG)
-- Business question: how do guests rank at each property by what
-- they spend per visit, and which guests spent more than 20% more
-- on a return visit to the same property than on their previous
-- visit there?
-- Part 1 ranks every visit; Part 2 keeps only the 20%+ increases.
-- -------------------------------------------------------------
-- Part 1: rank visits by spend at each property, with the guest's previous spend there
WITH StaySpend AS (
    SELECT
        s.PropertyID,
        s.StayID,
        s.GuestID,
        g.FirstName,
        g.LastName,
        s.ArrivalDate,
        SUM(CASE WHEN sa.Status = N'Completed' THEN se.StandardPrice ELSE 0 END) AS TotalSpend
    FROM booking.STAY AS s
    JOIN booking.GUEST              AS g  ON g.GuestID   = s.GuestID
    JOIN service.SERVICEAPPOINTMENT AS sa ON sa.StayID   = s.StayID
    JOIN service.SERVICE            AS se ON se.ServiceID = sa.ServiceID
    GROUP BY s.PropertyID, s.StayID, s.GuestID, g.FirstName, g.LastName, s.ArrivalDate
)
SELECT
    PropertyID,
    StayID,
    GuestID,
    FirstName,
    LastName,
    ArrivalDate,
    TotalSpend,
    RANK() OVER (PARTITION BY PropertyID ORDER BY TotalSpend DESC)          AS SpendRankAtProperty,
    LAG(TotalSpend) OVER (PARTITION BY GuestID, PropertyID ORDER BY ArrivalDate) AS PreviousSpendHere
FROM StaySpend
ORDER BY PropertyID, SpendRankAtProperty;
GO

-- Part 2: return visits where spend rose by more than 20%
WITH StaySpend AS (
    SELECT
        s.PropertyID,
        s.StayID,
        s.GuestID,
        g.FirstName,
        g.LastName,
        s.ArrivalDate,
        SUM(CASE WHEN sa.Status = N'Completed' THEN se.StandardPrice ELSE 0 END) AS TotalSpend
    FROM booking.STAY AS s
    JOIN booking.GUEST              AS g  ON g.GuestID   = s.GuestID
    JOIN service.SERVICEAPPOINTMENT AS sa ON sa.StayID   = s.StayID
    JOIN service.SERVICE            AS se ON se.ServiceID = sa.ServiceID
    GROUP BY s.PropertyID, s.StayID, s.GuestID, g.FirstName, g.LastName, s.ArrivalDate
),
SpendCompare AS (
    SELECT *,
           LAG(TotalSpend) OVER (PARTITION BY GuestID, PropertyID ORDER BY ArrivalDate) AS PreviousSpend
    FROM StaySpend
)
SELECT
    PropertyID,
    GuestID,
    FirstName,
    LastName,
    ArrivalDate,
    PreviousSpend,
    TotalSpend,
    CAST(100.0 * (TotalSpend - PreviousSpend) / NULLIF(PreviousSpend, 0) AS DECIMAL(6,1)) AS PctIncrease
FROM SpendCompare
WHERE PreviousSpend > 0
  AND TotalSpend > PreviousSpend * 1.20
ORDER BY PctIncrease DESC;
GO

-- -------------------------------------------------------------
-- Query 5 (Correlated subquery)
-- Business question: for each staff member, which guest booked
-- the most appointments with them? (The schema has no ratings,
-- so the brief's substitute question is used.) Ties are all shown.
-- -------------------------------------------------------------
SELECT *
FROM (
    SELECT
        st.StaffID,
        st.FirstName AS StaffFirstName,
        st.LastName  AS StaffLastName,
        g.GuestID,
        g.FirstName  AS GuestFirstName,
        g.LastName   AS GuestLastName,
        COUNT(*)     AS TotalAppointments
    FROM service.SERVICEAPPOINTMENT AS sa
    JOIN staff.STAFF   AS st ON st.StaffID = sa.StaffID
    JOIN booking.STAY  AS s  ON s.StayID   = sa.StayID
    JOIN booking.GUEST AS g  ON g.GuestID  = s.GuestID
    GROUP BY st.StaffID, st.FirstName, st.LastName, g.GuestID, g.FirstName, g.LastName
) AS Main
WHERE TotalAppointments = (
    SELECT MAX(AppCount)
    FROM (
        SELECT COUNT(*) AS AppCount
        FROM service.SERVICEAPPOINTMENT AS sa2
        JOIN booking.STAY AS s2 ON s2.StayID = sa2.StayID
        WHERE sa2.StaffID = Main.StaffID      -- correlation to the outer row
        GROUP BY s2.GuestID
    ) AS Sub
)
ORDER BY StaffID, GuestID;
GO

-- -------------------------------------------------------------
-- Query 6 (DML transaction): service.usp_BookServiceAppointment
-- Books a service appointment for a guest's stay. The procedure
-- checks, in order:
--   * the stay exists and belongs to the guest, and the service exists;
--   (a) the staff member is qualified to deliver the service (DELIVERS);
--   (b) the appointment starts and ends within the stay dates;
--   (c) the staff member has no other non-cancelled appointment that
--       overlaps the new one, using each service's duration.
-- Any failed check calls RAISERROR with a descriptive message and
-- nothing is inserted. The overlap check and the INSERT run in one
-- transaction, and UPDLOCK/HOLDLOCK stop two sessions from booking
-- the same slot at the same moment. MedicalAlertFlag is set when
-- the guest's health questionnaire for this stay reports pregnancy
-- or recent surgery, so the provider reviews it first.
-- -------------------------------------------------------------
CREATE OR ALTER PROCEDURE service.usp_BookServiceAppointment
    @GuestID             NCHAR(7),
    @ServiceID           NCHAR(7),
    @StaffID             NCHAR(7),
    @AppointmentDateTime DATETIME,
    @StayID              NCHAR(7)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @StayGuestID      NCHAR(7),
            @ArrivalDate      DATE,
            @DepartureDate    DATE,
            @DurationMinutes  INT,
            @AppointmentEnd   DATETIME,
            @MedicalAlert     BIT,
            @NewAppointmentID INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- The stay must exist and belong to the guest
        SELECT @StayGuestID   = GuestID,
               @ArrivalDate   = ArrivalDate,
               @DepartureDate = DepartureDate
        FROM booking.STAY
        WHERE StayID = @StayID;

        IF @StayGuestID IS NULL
            RAISERROR('Booking failed: stay %s does not exist.', 16, 1, @StayID);

        IF @StayGuestID <> @GuestID
            RAISERROR('Booking failed: stay %s does not belong to guest %s.', 16, 1, @StayID, @GuestID);

        -- The service must exist
        SELECT @DurationMinutes = DurationMinutes
        FROM service.SERVICE
        WHERE ServiceID = @ServiceID;

        IF @DurationMinutes IS NULL
            RAISERROR('Booking failed: service %s does not exist.', 16, 1, @ServiceID);

        -- (a) The staff member must be qualified to deliver the service
        IF NOT EXISTS (SELECT 1 FROM service.DELIVERS
                       WHERE StaffID = @StaffID AND ServiceID = @ServiceID)
            RAISERROR('Booking failed: staff member %s is not qualified to deliver service %s.',
                      16, 1, @StaffID, @ServiceID);

        -- (b) The appointment must fall within the stay dates
        SET @AppointmentEnd = DATEADD(MINUTE, @DurationMinutes, @AppointmentDateTime);

        IF @AppointmentDateTime < CAST(@ArrivalDate AS DATETIME)
           OR @AppointmentEnd > DATEADD(DAY, 1, CAST(@DepartureDate AS DATETIME))
            RAISERROR('Booking failed: the appointment is outside the stay dates.', 16, 1);

        -- (c) The staff member must not have an overlapping appointment
        IF EXISTS (
            SELECT 1
            FROM service.SERVICEAPPOINTMENT AS sa WITH (UPDLOCK, HOLDLOCK)
            JOIN service.SERVICE AS sv ON sv.ServiceID = sa.ServiceID
            WHERE sa.StaffID = @StaffID
              AND ISNULL(sa.Status, N'Scheduled') <> N'Cancelled'
              AND sa.ScheduledDateTime < @AppointmentEnd
              AND DATEADD(MINUTE, sv.DurationMinutes, sa.ScheduledDateTime) > @AppointmentDateTime
        )
            RAISERROR('Booking failed: staff member %s already has an appointment that overlaps this time.',
                      16, 1, @StaffID);

        -- Flag the appointment for provider review if the questionnaire reports a medical alert
        SET @MedicalAlert = CASE WHEN EXISTS (
                SELECT 1
                FROM booking.RESERVATION   AS r
                JOIN booking.HEALTHDATA    AS hd ON hd.ReservationID  = r.ReservationID
                JOIN booking.QUESTIONNAIRE AS q  ON q.QuestionnaireID = hd.QuestionnaireID
                WHERE r.GuestID = @GuestID
                  AND r.ArrivalDate = @ArrivalDate
                  AND (q.AnyRecentSurgery = 1 OR q.IsPregnant = 1)
            ) THEN 1 ELSE 0 END;

        INSERT INTO service.SERVICEAPPOINTMENT
            (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag)
        VALUES
            (@StayID, @ServiceID, @StaffID, @AppointmentDateTime, N'Scheduled', @MedicalAlert);

        SET @NewAppointmentID = SCOPE_IDENTITY();

        COMMIT TRANSACTION;

        PRINT CONCAT('Appointment booked. AppointmentID = ', @NewAppointmentID,
                     CASE WHEN @MedicalAlert = 1 THEN ' (medical alert flagged for provider review)' ELSE '' END);
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(2048) = ERROR_MESSAGE();
        RAISERROR('%s', 16, 1, @ErrorMessage);
    END CATCH
END;
GO

-- -------------------------------------------------------------
-- Demonstration: one successful call and three failing calls.
-- -------------------------------------------------------------

-- Successful call: Margaret Edwards (G000037), stay ST00001 at Tucson
-- (2005-01-02 to 2005-01-06), a massage with Elena Martinez (S000001).
-- The call is wrapped in a transaction that is rolled back, so the
-- sample data (and the warehouse loaded from it) stays unchanged.
-- Remove the ROLLBACK to keep the booking.
BEGIN TRANSACTION;

EXEC service.usp_BookServiceAppointment
    @GuestID             = N'G000037',
    @ServiceID           = N'V000001',
    @StaffID             = N'S000001',
    @AppointmentDateTime = '2005-01-03 11:00:00',
    @StayID              = N'ST00001';

SELECT TOP (1) *
FROM service.SERVICEAPPOINTMENT
ORDER BY AppointmentID DESC;

ROLLBACK TRANSACTION;
GO

-- Failing call (a): Priya Nair (S000003) is a trainer and is not
-- qualified to deliver a massage.
EXEC service.usp_BookServiceAppointment
    @GuestID             = N'G000037',
    @ServiceID           = N'V000001',
    @StaffID             = N'S000003',
    @AppointmentDateTime = '2005-01-03 11:00:00',
    @StayID              = N'ST00001';
GO

-- Failing call (b): 2005-01-08 is two days after the guest checks out.
EXEC service.usp_BookServiceAppointment
    @GuestID             = N'G000037',
    @ServiceID           = N'V000001',
    @StaffID             = N'S000001',
    @AppointmentDateTime = '2005-01-08 11:00:00',
    @StayID              = N'ST00001';
GO

-- Failing call (c): Aisha Bello (S000005) is with another guest from
-- 10:30 to 11:15 on 2005-01-23, so an 11:00 massage overlaps.
EXEC service.usp_BookServiceAppointment
    @GuestID             = N'G000019',
    @ServiceID           = N'V000001',
    @StaffID             = N'S000005',
    @AppointmentDateTime = '2005-01-23 11:00:00',
    @StayID              = N'ST00003';
GO
