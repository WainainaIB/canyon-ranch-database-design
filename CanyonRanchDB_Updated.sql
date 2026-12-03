-- =============================================================
-- Canyon Ranch - Relational Database (SQL Server / SSMS)
-- Physical schema: 8 schemas, 26 tables, constraints, 3 indexes
-- and 2 views. Run this script first, then CanyonRanchSampleData.sql.
-- =============================================================

CREATE DATABASE CanyonRanchDB;
GO

USE CanyonRanchDB;
GO

-- =============================================================
-- SCHEMAS
-- =============================================================
CREATE SCHEMA booking;
GO
CREATE SCHEMA property;
GO
CREATE SCHEMA service;
GO
CREATE SCHEMA billing;
GO
CREATE SCHEMA package;
GO
CREATE SCHEMA staff;
GO
CREATE SCHEMA activity;
GO
CREATE SCHEMA products;
GO

-- =============================================================
-- TABLES
-- Tables are created in dependency order. Every foreign key has
-- an explicit ON DELETE / ON UPDATE rule, with the reason given
-- in the comment above the table.
-- =============================================================

-- ---------------------------------------------------------------
-- 1. STAFF (no dependencies)
-- ---------------------------------------------------------------
CREATE TABLE staff.STAFF (
  StaffID          NCHAR(7)     NOT NULL,
  FirstName        NVARCHAR(25) NOT NULL,
  LastName         NVARCHAR(25) NOT NULL,
  HireDate         DATE         NOT NULL,
  EmploymentStatus NVARCHAR(25) NOT NULL,
  Role             NVARCHAR(25) NOT NULL,
  PRIMARY KEY (StaffID),
  CONSTRAINT CK_Staff_EmploymentStatus
    CHECK (EmploymentStatus IN (N'Full-time', N'Part-time', N'On call')),
  CONSTRAINT CK_Staff_Role
    CHECK (Role IN (N'Therapist', N'Physician', N'Trainer', N'Coordinator'))
);

-- ---------------------------------------------------------------
-- 2. PGCOORDINATOR (depends on: STAFF)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE CASCADE:
--   A coordinator row is tied to a staff record. If a staff member
--   is deleted, we block it (NO ACTION) to preserve coordinator
--   assignment history. If a StaffID is corrected, cascade keeps
--   the coordinator record in sync automatically.
-- ---------------------------------------------------------------
CREATE TABLE staff.PGCOORDINATOR (
  StaffID NCHAR(7) NOT NULL,
  PRIMARY KEY (StaffID),
  FOREIGN KEY (StaffID) REFERENCES staff.STAFF(StaffID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE
);


-- ---------------------------------------------------------------
-- 3. GUEST (no dependencies)
-- ---------------------------------------------------------------
-- A guest can exist before making any reservation. E-mail is the
-- natural alternate key used to find a returning guest, so it is
-- UNIQUE. No_Of_Visits counts lifetime visits.
-- ---------------------------------------------------------------
CREATE TABLE booking.GUEST (
  GuestID       NCHAR(7)     NOT NULL,
  FirstName     NVARCHAR(25) NOT NULL,
  LastName      NVARCHAR(25) NOT NULL,
  DateOfBirth   DATE         NOT NULL,
  Gender        NVARCHAR(10) NOT NULL,
  Email         NVARCHAR(25) NOT NULL,
  Street        NVARCHAR(25) NOT NULL,
  City          NVARCHAR(25) NOT NULL,
  State         NVARCHAR(25) NOT NULL,
  ZipCode       NCHAR(20)    NOT NULL,
  No_Of_Visits  INT          NOT NULL DEFAULT 0,
  IsFirstTime   BIT          NOT NULL DEFAULT 0,
  PRIMARY KEY (GuestID),
  CONSTRAINT UQ_Guest_Email UNIQUE (Email),
  CONSTRAINT CK_Guest_Gender
    CHECK (Gender IN (N'Female', N'Male', N'Other', N'Not stated')),
  CONSTRAINT CK_Guest_Visits CHECK (No_Of_Visits >= 0),
  CONSTRAINT CK_Guest_FirstTime CHECK (IsFirstTime = 0 OR No_Of_Visits <= 1)
);


-- ---------------------------------------------------------------
-- 4. GUEST_PHONENO (depends on: GUEST)
-- ---------------------------------------------------------------
-- ON DELETE CASCADE / ON UPDATE CASCADE:
--   Phone numbers have no meaning without their guest. If a guest
--   is deleted, their phone numbers should be removed automatically
--   (CASCADE). ID corrections cascade through as well.
-- ---------------------------------------------------------------
CREATE TABLE booking.GUEST_PHONENO (
  PhoneNo NCHAR(20) NOT NULL,
  GuestID NCHAR(7)  NOT NULL,
  PRIMARY KEY (PhoneNo, GuestID),
  FOREIGN KEY (GuestID) REFERENCES booking.GUEST(GuestID)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);


-- ---------------------------------------------------------------
-- 5. RESERVATION (depends on: PGCOORDINATOR and GUEST)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE CASCADE (both FKs):
--   A reservation must always have a guest and an assigned
--   coordinator. Deleting either while reservations exist is
--   blocked (NO ACTION). GuestID and StaffID corrections cascade.
-- ---------------------------------------------------------------
CREATE TABLE booking.RESERVATION (
  ReservationID   NCHAR(7)     NOT NULL,
  ArrivalDate     DATE         NOT NULL,
  DepartureDate   DATE         NOT NULL,
  NoOfGuest       INT          NOT NULL CHECK (NoOfGuest > 0),
  PackageSelected NVARCHAR(25),
  PropertyType    NVARCHAR(25),
  RoomType        NVARCHAR(25),
  StaffID         NCHAR(7)     NOT NULL,
  GuestID         NCHAR(7)     NOT NULL,
  PRIMARY KEY (ReservationID),
  FOREIGN KEY (GuestID) REFERENCES booking.GUEST(GuestID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,
  FOREIGN KEY (StaffID) REFERENCES staff.PGCOORDINATOR(StaffID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,
  CONSTRAINT CK_Reservation_Dates CHECK (DepartureDate > ArrivalDate),
  CONSTRAINT CK_Reservation_PropertyType
    CHECK (PropertyType IN (N'Destination', N'SpaClub'))
);


-- ---------------------------------------------------------------
-- 6. CENTMEMBERSHIP (depends on: GUEST)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE CASCADE:
--   Membership records have financial and discount history value.
--   Deleting a guest while membership records exist is blocked
--   (NO ACTION) to preserve audit trails. ID updates cascade.
--   Discounts are percentages; MinStayExempt is 1 when the member
--   is exempt from the minimum-stay rule.
-- ---------------------------------------------------------------
CREATE TABLE booking.CENTMEMBERSHIP (
  MembershipID    NCHAR(7)     NOT NULL,
  GuestID         NCHAR(7)     NOT NULL,
  MembershipSDate DATE         NOT NULL,
  MembershipEDate DATE         NOT NULL,
  DiscountRate    DECIMAL(5,2) NOT NULL,
  RoomDiscount    DECIMAL(5,2) NOT NULL,
  ServiceDiscount DECIMAL(5,2) NOT NULL,
  MinStayExempt   INT          NOT NULL DEFAULT 0,
  PRIMARY KEY (MembershipID, GuestID),
  FOREIGN KEY (GuestID) REFERENCES booking.GUEST(GuestID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,
  CONSTRAINT CK_Membership_Dates CHECK (MembershipEDate > MembershipSDate),
  CONSTRAINT CK_Membership_Discounts
    CHECK (DiscountRate BETWEEN 0 AND 100
       AND RoomDiscount BETWEEN 0 AND 100
       AND ServiceDiscount BETWEEN 0 AND 100),
  CONSTRAINT CK_Membership_MinStayExempt CHECK (MinStayExempt IN (0, 1))
);

-- ---------------------------------------------------------------
-- 7. PROPERTY (no dependencies)
-- ---------------------------------------------------------------
CREATE TABLE property.PROPERTY (
  PropertyID   NCHAR(7)     NOT NULL,
  PropertyName NVARCHAR(25) NOT NULL,
  Location     NVARCHAR(25) NOT NULL,
  PropertyType NVARCHAR(25) NOT NULL,
  PRIMARY KEY (PropertyID),
  CONSTRAINT UQ_Property_Name UNIQUE (PropertyName),
  CONSTRAINT CK_Property_Type CHECK (PropertyType IN (N'Destination', N'SpaClub'))
);

-- ---------------------------------------------------------------
-- 8. ROOM (depends on: PROPERTY)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE CASCADE:
--   Rooms cannot exist without a property. Deleting a property
--   that still has rooms is blocked (NO ACTION). PropertyID
--   corrections cascade to all room records. A room number is
--   unique within its property.
-- ---------------------------------------------------------------
CREATE TABLE property.ROOM (
  RoomID     NCHAR(7)      NOT NULL,
  RoomNo     NVARCHAR(25)  NOT NULL,
  RoomType   NVARCHAR(25)  NOT NULL,
  Capacity   INT           NOT NULL,
  BaseRate   DECIMAL(10,2) NOT NULL,
  PropertyID NCHAR(7)      NOT NULL,
  PRIMARY KEY (RoomID),
  FOREIGN KEY (PropertyID) REFERENCES property.PROPERTY(PropertyID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,
  CONSTRAINT UQ_Room_PropertyRoomNo UNIQUE (PropertyID, RoomNo),
  CONSTRAINT CK_Room_Capacity CHECK (Capacity > 0),
  CONSTRAINT CK_Room_BaseRate CHECK (BaseRate >= 0)
);

-- ---------------------------------------------------------------
-- 9. DEPARTMENT (depends on: PROPERTY)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE CASCADE:
--   Departments are operationally tied to a property. Deleting a
--   property with active departments is blocked (NO ACTION).
--   PropertyID updates cascade through.
-- ---------------------------------------------------------------
CREATE TABLE property.DEPARTMENT (
  DepartmentID NCHAR(7)      NOT NULL,
  DeptBudget   DECIMAL(15,2),
  DirFirstName NVARCHAR(25),
  DirLastName  NVARCHAR(25),
  PropertyID   NCHAR(7)      NOT NULL,
  PRIMARY KEY (DepartmentID),
  FOREIGN KEY (PropertyID) REFERENCES property.PROPERTY(PropertyID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,
  CONSTRAINT CK_Department_Budget CHECK (DeptBudget >= 0)
);

-- ---------------------------------------------------------------
-- 10. PACKAGE (no dependencies)
-- ---------------------------------------------------------------
CREATE TABLE package.PACKAGE (
  PackageID   NCHAR(7)     NOT NULL,
  PackageName NVARCHAR(25) NOT NULL,
  Season      NVARCHAR(25),
  RoomType    NVARCHAR(25),
  NoOfNights  INT,
  PartySize   INT,
  PRIMARY KEY (PackageID),
  CONSTRAINT UQ_Package_Name UNIQUE (PackageName),
  CONSTRAINT CK_Package_Season
    CHECK (Season IN (N'Winter', N'Spring', N'Summer', N'Autumn')),
  CONSTRAINT CK_Package_Nights CHECK (NoOfNights > 0),
  CONSTRAINT CK_Package_PartySize CHECK (PartySize > 0)
);

-- ---------------------------------------------------------------
-- 11. SERVICEVOUCHER (depends on: PACKAGE)
-- ---------------------------------------------------------------
-- ON DELETE CASCADE / ON UPDATE CASCADE:
--   Vouchers are part of a package definition. If a package is
--   retired and deleted, its vouchers have no standalone value
--   and should be removed (CASCADE). A voucher is either a dollar
--   allowance or a service-count allowance, so at least one of
--   the two must be present.
-- ---------------------------------------------------------------
CREATE TABLE package.SERVICEVOUCHER (
  VoucherType           NCHAR(7)     NOT NULL,
  PackageID             NCHAR(7)     NOT NULL,
  DollarAllowance       DECIMAL(10,2),
  ServiceCountAllowance INT,
  PRIMARY KEY (VoucherType, PackageID),
  FOREIGN KEY (PackageID) REFERENCES package.PACKAGE(PackageID)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT CK_Voucher_HasAllowance
    CHECK (DollarAllowance IS NOT NULL OR ServiceCountAllowance IS NOT NULL),
  CONSTRAINT CK_Voucher_DollarAllowance CHECK (DollarAllowance >= 0),
  CONSTRAINT CK_Voucher_CountAllowance CHECK (ServiceCountAllowance >= 0)
);

-- ---------------------------------------------------------------
-- 12. STAY (depends on: GUEST, PROPERTY, PACKAGE, PGCOORDINATOR)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE CASCADE (GuestID, PropertyID):
--   A stay is a core business transaction. Deleting a guest or a
--   property while stay records exist is blocked (NO ACTION) to
--   preserve operational and billing history. ID corrections
--   cascade.
-- ON DELETE SET NULL / ON UPDATE CASCADE (PackageID):
--   Package is optional on a stay. If a package is removed from
--   the system, the stay record is retained but PackageID is
--   cleared (SET NULL) rather than losing the stay history.
-- ON DELETE NO ACTION / ON UPDATE NO ACTION (StaffID):
--   Deleting a coordinator with stays is blocked. A change to a
--   coordinator's StaffID is not cascaded into past stays either;
--   it has to be made deliberately, which also keeps STAY and the
--   folio lines below it out of the STAFF -> PGCOORDINATOR chain.
-- ---------------------------------------------------------------
CREATE TABLE booking.STAY (
  StayID        NCHAR(7) NOT NULL,
  ArrivalDate   DATE     NOT NULL,
  DepartureDate DATE     NOT NULL,
  PartySize     INT      NOT NULL,
  GuestID       NCHAR(7) NOT NULL,
  PropertyID    NCHAR(7) NOT NULL,
  PackageID     NCHAR(7),
  StaffID       NCHAR(7) NOT NULL,
  PRIMARY KEY (StayID),
  FOREIGN KEY (GuestID)    REFERENCES booking.GUEST(GuestID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,
  FOREIGN KEY (PropertyID) REFERENCES property.PROPERTY(PropertyID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,
  FOREIGN KEY (PackageID)  REFERENCES package.PACKAGE(PackageID)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
  FOREIGN KEY (StaffID)    REFERENCES staff.PGCOORDINATOR(StaffID)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT CK_Stay_Dates CHECK (DepartureDate > ArrivalDate),
  CONSTRAINT CK_Stay_PartySize CHECK (PartySize > 0)
);

-- ---------------------------------------------------------------
-- 13. SERVICECATEGORY (no dependencies)
-- ---------------------------------------------------------------
CREATE TABLE service.SERVICECATEGORY (
  CategoryID   NCHAR(7)     NOT NULL,
  CategoryName NVARCHAR(25) NOT NULL,
  PRIMARY KEY (CategoryID),
  CONSTRAINT UQ_ServiceCategory_Name UNIQUE (CategoryName)
);

-- ---------------------------------------------------------------
-- 14. SERVICECATEGORY_SUBCATEGORY (depends on: SERVICECATEGORY)
-- ---------------------------------------------------------------
-- ON DELETE CASCADE / ON UPDATE CASCADE:
--   Subcategories are child values of a category. Removing a
--   category removes its subcategory entries as well (CASCADE).
-- ---------------------------------------------------------------
CREATE TABLE service.SERVICECATEGORY_SUBCATEGORY (
  CategoryID  NCHAR(7)     NOT NULL,
  SubCategory NVARCHAR(25) NOT NULL,
  PRIMARY KEY (CategoryID, SubCategory),
  FOREIGN KEY (CategoryID) REFERENCES service.SERVICECATEGORY(CategoryID)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

-- ---------------------------------------------------------------
-- 15. SERVICE (depends on: SERVICECATEGORY)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE CASCADE:
--   Services are linked to categories for classification. Deleting
--   a category that still has services is blocked (NO ACTION) to
--   avoid orphaned service records. A complimentary service
--   (lecture, class, outdoor activity) is free by definition.
-- ---------------------------------------------------------------
CREATE TABLE service.SERVICE (
  ServiceID       NCHAR(7)      NOT NULL,
  ServiceName     NVARCHAR(25)  NOT NULL,
  Description     NVARCHAR(MAX),
  DurationMinutes INT           NOT NULL,
  StandardPrice   DECIMAL(10,2) NOT NULL,
  IsComplimentary BIT           NOT NULL DEFAULT 0,
  CategoryID      NCHAR(7)      NOT NULL,
  PRIMARY KEY (ServiceID),
  FOREIGN KEY (CategoryID) REFERENCES service.SERVICECATEGORY(CategoryID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,
  CONSTRAINT UQ_Service_Name UNIQUE (ServiceName),
  CONSTRAINT CK_Service_Duration CHECK (DurationMinutes > 0),
  CONSTRAINT CK_Service_Price CHECK (StandardPrice >= 0),
  CONSTRAINT CK_Service_ComplimentaryIsFree
    CHECK (IsComplimentary = 0 OR StandardPrice = 0)
);


-- ---------------------------------------------------------------
-- 16. DELIVERS (depends on: STAFF, SERVICE)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE CASCADE (both FKs):
--   DELIVERS records which services a staff member is qualified to
--   deliver. A staff member or service that still has qualification
--   records cannot be deleted (NO ACTION), so qualifications are
--   reviewed before anyone is removed. ID corrections cascade.
-- ---------------------------------------------------------------
CREATE TABLE service.DELIVERS (
  StaffID   NCHAR(7) NOT NULL,
  ServiceID NCHAR(7) NOT NULL,
  PRIMARY KEY (StaffID, ServiceID),
  FOREIGN KEY (StaffID)   REFERENCES staff.STAFF(StaffID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,
  FOREIGN KEY (ServiceID) REFERENCES service.SERVICE(ServiceID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE
);


-- ---------------------------------------------------------------
-- 17. SERVICEAPPOINTMENT (depends on: STAY, SERVICE, STAFF)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE NO ACTION (all FKs):
--   Appointment records are billing and medical history. Deleting
--   a stay, service, or staff member while appointments exist is
--   blocked (NO ACTION). Key changes are not cascaded into this
--   history either; they have to be made deliberately.
-- AppointmentID is a surrogate IDENTITY key. Status follows the
-- appointment life cycle in the case.
-- ---------------------------------------------------------------
CREATE TABLE service.SERVICEAPPOINTMENT (
  AppointmentID     INT          NOT NULL IDENTITY(1,1),
  StayID            NCHAR(7)     NOT NULL,
  ServiceID         NCHAR(7)     NOT NULL,
  StaffID           NCHAR(7)     NOT NULL,
  ScheduledDateTime DATETIME     NOT NULL,
  Status            NVARCHAR(25) DEFAULT N'Scheduled',
  MedicalAlertFlag  BIT          NOT NULL DEFAULT 0,
  PRIMARY KEY (AppointmentID),
  FOREIGN KEY (StayID)    REFERENCES booking.STAY(StayID)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  FOREIGN KEY (ServiceID) REFERENCES service.SERVICE(ServiceID)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  FOREIGN KEY (StaffID)   REFERENCES staff.STAFF(StaffID)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT CK_Appointment_Status
    CHECK (Status IN (N'Scheduled', N'Completed', N'Cancelled', N'No-show'))
);

-- ---------------------------------------------------------------
-- 18. PRODUCTS (no dependencies)
-- ---------------------------------------------------------------
CREATE TABLE products.PRODUCTS (
  ProductID   NCHAR(7)      NOT NULL,
  ProductName NVARCHAR(25)  NOT NULL,
  Category    NVARCHAR(25),
  UnitPrice   DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (ProductID),
  CONSTRAINT UQ_Products_Name UNIQUE (ProductName),
  CONSTRAINT CK_Products_UnitPrice CHECK (UnitPrice >= 0)
);

-- ---------------------------------------------------------------
-- 19. ACTIVITY (depends on: PROPERTY)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE CASCADE:
--   Activities are hosted within a property. Deleting a property
--   while activity records exist is blocked (NO ACTION) to preserve
--   the guests' activity history. PropertyID updates cascade.
-- ---------------------------------------------------------------
CREATE TABLE activity.ACTIVITY (
  ActivityID        NCHAR(7)     NOT NULL,
  Title             NVARCHAR(25) NOT NULL,
  ScheduledDateTime DATETIME     NOT NULL,
  MaxCapacity       INT          NOT NULL,
  Location          NVARCHAR(25),
  Instructor        NVARCHAR(25),
  PropertyID        NCHAR(7)     NOT NULL,
  PRIMARY KEY (ActivityID),
  FOREIGN KEY (PropertyID) REFERENCES property.PROPERTY(PropertyID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,
  CONSTRAINT CK_Activity_Capacity CHECK (MaxCapacity > 0)
);

-- ---------------------------------------------------------------
-- 20. ACTIVITYATTENDANCE (depends on: ACTIVITY, GUEST)
-- ---------------------------------------------------------------
-- ON DELETE CASCADE / ON UPDATE CASCADE (ActivityID):
--   Attendance records belong entirely to an activity. If the
--   activity is deleted, all attendance records for it are
--   removed automatically (CASCADE).
-- ON DELETE NO ACTION / ON UPDATE NO ACTION (GuestID):
--   A guest record must not be deleted while attendance records
--   reference it; block deletion (NO ACTION) to preserve the
--   guest's activity history.
-- ---------------------------------------------------------------
CREATE TABLE activity.ACTIVITYATTENDANCE (
  ActivityID       NCHAR(7)     NOT NULL,
  GuestID          NCHAR(7)     NOT NULL,
  AttendanceStatus NVARCHAR(25),
  CheckInTime      DATETIME,
  CheckOutTime     DATETIME,
  PRIMARY KEY (ActivityID, GuestID),
  FOREIGN KEY (ActivityID) REFERENCES activity.ACTIVITY(ActivityID)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (GuestID) REFERENCES booking.GUEST(GuestID)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  CONSTRAINT CK_Attendance_Status
    CHECK (AttendanceStatus IN (N'Registered', N'Attended', N'No-show')),
  CONSTRAINT CK_Attendance_Times
    CHECK (CheckOutTime IS NULL OR CheckInTime IS NULL OR CheckOutTime >= CheckInTime)
);


-- ---------------------------------------------------------------
-- 21. GUESTFOLIO (depends on: STAY, PRODUCTS)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE CASCADE (StayID):
--   Folio records are financial transactions tied to a stay.
--   Deleting a stay with folio entries is blocked (NO ACTION).
-- ON DELETE SET NULL / ON UPDATE CASCADE (ProductID):
--   ProductID is optional. If a product is removed from the
--   catalogue, the folio charge record is kept but the product
--   reference is cleared (SET NULL).
-- Each row is one folio line: a package or room charge, a service
-- charge, or a product purchase.
-- ---------------------------------------------------------------
CREATE TABLE billing.GUESTFOLIO (
  FolioID         NCHAR(7)      NOT NULL,
  Amount          DECIMAL(10,2) NOT NULL,
  TransactionDate DATE          NOT NULL,
  PaymentMethod   NVARCHAR(25),
  TransactionType NVARCHAR(25),
  StayID          NCHAR(7)      NOT NULL,
  ProductID       NCHAR(7),
  PRIMARY KEY (FolioID),
  FOREIGN KEY (StayID)    REFERENCES booking.STAY(StayID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,
  FOREIGN KEY (ProductID) REFERENCES products.PRODUCTS(ProductID)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
  CONSTRAINT CK_Folio_Amount CHECK (Amount >= 0),
  CONSTRAINT CK_Folio_PaymentMethod
    CHECK (PaymentMethod IN (N'Credit Card', N'Check', N'Corporate Billing')),
  CONSTRAINT CK_Folio_TransactionType
    CHECK (TransactionType IN (N'Package', N'Room', N'Service', N'Product', N'Tax'))
);

-- ---------------------------------------------------------------
-- 22. TRANSACTION (depends on: GUEST)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE CASCADE:
--   Transaction records are financial history for a guest.
--   Deleting a guest with transaction history is blocked
--   (NO ACTION). GuestID updates cascade.
-- ---------------------------------------------------------------
CREATE TABLE billing.[TRANSACTION] (
  TransactionID     NCHAR(7)     NOT NULL,
  TransactionStatus NVARCHAR(25),
  GuestID           NCHAR(7)     NOT NULL,
  PRIMARY KEY (TransactionID),
  FOREIGN KEY (GuestID) REFERENCES booking.GUEST(GuestID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,
  CONSTRAINT CK_Transaction_Status
    CHECK (TransactionStatus IN (N'Pending', N'Settled', N'Refunded'))
);

-- ---------------------------------------------------------------
-- 23. PAYS (depends on: TRANSACTION, GUESTFOLIO)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE NO ACTION (both FKs):
--   Payment linkage records must not be silently removed. Deleting
--   a transaction or folio line while a PAYS record exists is
--   blocked (NO ACTION). Updates are NO ACTION because both parents
--   already receive cascades that start at GUEST (through
--   TRANSACTION and through STAY -> GUESTFOLIO); SQL Server rejects
--   two cascading paths from the same table into PAYS.
-- ---------------------------------------------------------------
CREATE TABLE billing.PAYS (
  TransactionID NCHAR(7) NOT NULL,
  FolioID       NCHAR(7) NOT NULL,
  PRIMARY KEY (TransactionID, FolioID),
  FOREIGN KEY (TransactionID) REFERENCES billing.[TRANSACTION](TransactionID)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION,
  FOREIGN KEY (FolioID) REFERENCES billing.GUESTFOLIO(FolioID)
    ON DELETE NO ACTION
    ON UPDATE NO ACTION
);

-- ---------------------------------------------------------------
-- 24. QUESTIONNAIRE (regular entity, standalone with its own PK)
-- ---------------------------------------------------------------
CREATE TABLE booking.QUESTIONNAIRE (
  QuestionnaireID  NCHAR(7) NOT NULL,
  AnyRecentSurgery BIT      NOT NULL DEFAULT 0,
  IsPregnant       BIT      NOT NULL DEFAULT 0,
  PRIMARY KEY (QuestionnaireID)
);

-- ---------------------------------------------------------------
-- 25. HEALTHDATA (associative entity: links QUESTIONNAIRE to RESERVATION)
-- ---------------------------------------------------------------
-- ON DELETE NO ACTION / ON UPDATE CASCADE (both FKs):
--   Health data is a medical record that must not be silently
--   deleted. Removing a questionnaire or reservation while health
--   data exists is blocked (NO ACTION). ID updates cascade.
-- ---------------------------------------------------------------
CREATE TABLE booking.HEALTHDATA (
  QuestionnaireID NCHAR(7) NOT NULL,
  ReservationID   NCHAR(7) NOT NULL,
  PRIMARY KEY (QuestionnaireID, ReservationID),
  FOREIGN KEY (QuestionnaireID) REFERENCES booking.QUESTIONNAIRE(QuestionnaireID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE,
  FOREIGN KEY (ReservationID) REFERENCES booking.RESERVATION(ReservationID)
    ON DELETE NO ACTION
    ON UPDATE CASCADE
);

-- ---------------------------------------------------------------
-- 26. PREFERENCE (depends on: RESERVATION)
-- ---------------------------------------------------------------
-- ON DELETE CASCADE / ON UPDATE CASCADE:
--   Preferences are personal settings attached to a reservation.
--   If a reservation is removed, its preferences are removed too
--   (CASCADE) as they have no meaning without it.
-- ---------------------------------------------------------------
CREATE TABLE booking.PREFERENCE (
  ReservationID   NCHAR(7)     NOT NULL,
  MassagePressure NVARCHAR(25),
  TherapistGender NVARCHAR(25),
  TimeOfDay       NVARCHAR(25),
  PRIMARY KEY (ReservationID),
  FOREIGN KEY (ReservationID) REFERENCES booking.RESERVATION(ReservationID)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT CK_Preference_Pressure
    CHECK (MassagePressure IN (N'Light', N'Medium', N'Firm')),
  CONSTRAINT CK_Preference_TherapistGender
    CHECK (TherapistGender IN (N'Female', N'Male', N'No preference')),
  CONSTRAINT CK_Preference_TimeOfDay
    CHECK (TimeOfDay IN (N'Morning', N'Afternoon', N'Evening'))
);

-- =============================================================
-- NON-CLUSTERED INDEXES
-- =============================================================

-- Index on SERVICEAPPOINTMENT.ScheduledDateTime
-- Justification: The most common operational query is "what appointments
-- are scheduled today / this week?" Coordinators and therapists filter
-- appointments by date/time constantly. A non-clustered index on
-- ScheduledDateTime speeds up these range scans without
-- affecting the clustered primary key on AppointmentID.
CREATE NONCLUSTERED INDEX IX_ServiceAppointment_ScheduledDateTime
  ON service.SERVICEAPPOINTMENT (ScheduledDateTime);
GO

-- Index on STAY.GuestID
-- Justification: Guest lookup is the entry point for nearly every
-- front-desk operation: "find all stays for this guest." Indexing
-- GuestID on STAY avoids full table scans when retrieving a guest's
-- stay history, and it supports the joins from GUEST to STAY used by
-- the billing and appointment queries.
CREATE NONCLUSTERED INDEX IX_Stay_GuestID
  ON booking.STAY (GuestID);
GO

-- Index on GUESTFOLIO.StayID
-- Justification: Billing queries routinely aggregate or list all
-- charges for a given stay (e.g. to produce a checkout invoice).
-- StayID is the primary FK filter on GUESTFOLIO and without an index
-- every invoice generation performs a full folio table scan.
CREATE NONCLUSTERED INDEX IX_GuestFolio_StayID
  ON billing.GUESTFOLIO (StayID);
GO

-- =============================================================
-- VIEW 1 (Operational): vw_GuestStayDetail
-- =============================================================
-- Business value:
--   Program coordinators need a single, readable summary of each
--   guest's current or most recent stay without writing multi-table
--   joins. The view returns one row per appointment on that stay
--   (or one row for a stay with no appointments yet), with the
--   guest's identity, stay dates and property, each appointment's
--   service, status and medical alert flag, the health questionnaire
--   flags, and the guest's service preferences.
--
-- How it avoids duplicate rows:
--   * Only the most recent stay per guest is kept (ROW_NUMBER over
--     ArrivalDate DESC).
--   * STAY has no ReservationID column, so the reservation behind a
--     stay is matched on the same guest and arrival date. Without the
--     date match, a guest with several reservations would see every
--     appointment repeated once per reservation, with preferences
--     from the wrong booking.
--   * Questionnaire flags are rolled up to one row per reservation
--     before they are joined.
-- Joins: GUEST, STAY, PROPERTY, SERVICEAPPOINTMENT, SERVICE,
--        RESERVATION, PREFERENCE, HEALTHDATA, QUESTIONNAIRE
-- =============================================================
CREATE VIEW booking.vw_GuestStayDetail AS
SELECT
  g.GuestID,
  g.FirstName                                  AS GuestFirstName,
  g.LastName                                   AS GuestLastName,
  g.Email,
  s.StayID,
  s.ArrivalDate,
  s.DepartureDate,
  s.PartySize,
  prop.PropertyName,
  sa.AppointmentID,
  sa.ScheduledDateTime                         AS AppointmentDateTime,
  svc.ServiceName,
  sa.Status                                    AS AppointmentStatus,
  sa.MedicalAlertFlag,
  CAST(ISNULL(hq.AnyRecentSurgery, 0) AS BIT)  AS ReportedRecentSurgery,
  CAST(ISNULL(hq.IsPregnant, 0) AS BIT)        AS ReportedPregnancy,
  pref.MassagePressure,
  pref.TherapistGender,
  pref.TimeOfDay
FROM booking.GUEST AS g
INNER JOIN (
    SELECT st.StayID, st.GuestID, st.PropertyID, st.ArrivalDate,
           st.DepartureDate, st.PartySize,
           ROW_NUMBER() OVER (PARTITION BY st.GuestID
                              ORDER BY st.ArrivalDate DESC, st.StayID DESC) AS StayRank
    FROM booking.STAY AS st
) AS s
  ON s.GuestID = g.GuestID
 AND s.StayRank = 1
INNER JOIN property.PROPERTY            AS prop ON prop.PropertyID = s.PropertyID
LEFT JOIN service.SERVICEAPPOINTMENT    AS sa   ON sa.StayID       = s.StayID
LEFT JOIN service.SERVICE               AS svc  ON svc.ServiceID   = sa.ServiceID
LEFT JOIN booking.RESERVATION           AS r    ON r.GuestID       = s.GuestID
                                               AND r.ArrivalDate   = s.ArrivalDate
LEFT JOIN booking.PREFERENCE            AS pref ON pref.ReservationID = r.ReservationID
LEFT JOIN (
    SELECT hd.ReservationID,
           MAX(CAST(q.AnyRecentSurgery AS TINYINT)) AS AnyRecentSurgery,
           MAX(CAST(q.IsPregnant AS TINYINT))       AS IsPregnant
    FROM booking.HEALTHDATA AS hd
    INNER JOIN booking.QUESTIONNAIRE AS q ON q.QuestionnaireID = hd.QuestionnaireID
    GROUP BY hd.ReservationID
) AS hq
  ON hq.ReservationID = r.ReservationID;
GO

-- Sample query: the coordinator's schedule for one guest's most recent stay
-- SELECT *
-- FROM booking.vw_GuestStayDetail
-- WHERE GuestID = N'G000001'
-- ORDER BY AppointmentDateTime;

-- =============================================================
-- VIEW 2 (Analytical): vw_ServiceUtilizationByHour
-- =============================================================
-- Business value:
--   Management needs to understand when demand for services peaks
--   across each property so they can optimise staff scheduling,
--   room allocation, and promotional offers. This view aggregates
--   appointment counts by service category, property, and hour of
--   day, making it easy to identify high-demand windows (e.g.
--   "Spa bookings peak at 10am at Tucson") and quiet periods
--   where capacity could be filled with promotions or discounts.
--   Cancelled appointments are left out because they used no
--   capacity.
-- Aggregate: COUNT on AppointmentID grouped by category, property,
--            and extracted hour of ScheduledDateTime.
-- =============================================================
CREATE VIEW service.vw_ServiceUtilizationByHour AS
SELECT
  sc.CategoryName,
  prop.PropertyName,
  DATEPART(HOUR, sa.ScheduledDateTime)     AS HourOfDay,
  COUNT(sa.AppointmentID)                  AS AppointmentCount
FROM service.SERVICEAPPOINTMENT        AS sa
INNER JOIN booking.STAY                AS s    ON sa.StayID      = s.StayID
INNER JOIN property.PROPERTY           AS prop ON s.PropertyID   = prop.PropertyID
INNER JOIN service.SERVICE             AS svc  ON sa.ServiceID   = svc.ServiceID
INNER JOIN service.SERVICECATEGORY     AS sc   ON svc.CategoryID = sc.CategoryID
WHERE ISNULL(sa.Status, N'Scheduled') <> N'Cancelled'
GROUP BY
  sc.CategoryName,
  prop.PropertyName,
  DATEPART(HOUR, sa.ScheduledDateTime);
GO

-- Sample query: peak hours for each category at each property,
-- ordered to surface the busiest slots first
-- SELECT *
-- FROM service.vw_ServiceUtilizationByHour
-- ORDER BY PropertyName, CategoryName, AppointmentCount DESC;
