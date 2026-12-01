-- =============================================================
-- Canyon Ranch — Sample Data
-- Fictional sample data for the academic case study only.
-- Run AFTER CanyonRanchDB_Updated.sql, on CanyonRanchDB, in SSMS.
--
-- Notes / deviations from the final report, documented honestly:
-- * The report says every core table has at least 15 rows. That holds
--   for Guest, Reservation, ServiceAppointment, Staff, Service,
--   Package and Transaction in this file. It cannot hold for
--   Property: the case has only 5 properties, so 5 rows are given.
-- * Stay, appointment and folio dates are in June–August 2026,
--   matching the report's August 2026 peak-month finding.
-- * Every appointment falls within its stay's arrival/departure dates,
--   and every foreign key references an existing row.
-- =============================================================
USE CanyonRanchDB;
GO

-- STAFF (18 rows) --
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000001', N'Elena', N'Martinez', '2021-03-15', N'Full-time', N'Therapist');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000002', N'James', N'Okafor', '2020-06-01', N'Full-time', N'Physician');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000003', N'Priya', N'Nair', '2022-01-10', N'Full-time', N'Trainer');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000004', N'Lucas', N'Meyer', '2019-09-01', N'Full-time', N'Coordinator');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000005', N'Aisha', N'Bello', '2021-11-01', N'Part-time', N'Therapist');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000006', N'Noah', N'Kim', '2023-02-01', N'Full-time', N'Trainer');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000007', N'Sofia', N'Rossi', '2020-04-20', N'Full-time', N'Therapist');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000008', N'David', N'Nguyen', '2022-08-15', N'On call', N'Physician');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000009', N'Maya', N'Patel', '2021-05-05', N'Full-time', N'Coordinator');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000010', N'Omar', N'Hassan', '2019-12-01', N'Full-time', N'Therapist');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000011', N'Grace', N'Liu', '2023-04-01', N'Part-time', N'Trainer');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000012', N'Ben', N'Carter', '2020-10-12', N'Full-time', N'Coordinator');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000013', N'Lena', N'Fischer', '2022-03-01', N'Full-time', N'Therapist');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000014', N'Carlos', N'Reyes', '2021-07-19', N'Full-time', N'Trainer');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000015', N'Hannah', N'Brooks', '2023-01-09', N'On call', N'Therapist');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000016', N'Tom', N'Walsh', '2020-02-14', N'Full-time', N'Coordinator');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000017', N'Zoe', N'Adams', '2022-09-30', N'Part-time', N'Therapist');
INSERT INTO staff.STAFF (StaffID, FirstName, LastName, HireDate, EmploymentStatus, Role) VALUES (N'S000018', N'Ryan', N'Cole', '2021-08-23', N'Full-time', N'Trainer');
GO

-- PGCOORDINATOR (4 rows) --
INSERT INTO staff.PGCOORDINATOR (StaffID) VALUES (N'S000004');
INSERT INTO staff.PGCOORDINATOR (StaffID) VALUES (N'S000009');
INSERT INTO staff.PGCOORDINATOR (StaffID) VALUES (N'S000012');
INSERT INTO staff.PGCOORDINATOR (StaffID) VALUES (N'S000016');
GO

-- GUEST (18 rows) --
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000001', N'Anna', N'Smith', '1985-04-12', N'Female', N'anna.smith@ex.com', N'12 Desert Lane', N'Tucson', N'AZ', N'85701', 6, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000002', N'Mark', N'Johnson', '1978-09-03', N'Male', N'mark.johnson@ex.com', N'45 Canyon Road', N'Lenox', N'MA', N'01240', 3, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000003', N'Sara', N'Lee', '1990-01-25', N'Female', N'sara.lee@ex.com', N'8 Palm Court', N'Las Vegas', N'NV', N'89109', 12, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000004', N'Tom', N'Brown', '1982-06-30', N'Male', N'tom.brown@ex.com', N'21 Lake Drive', N'Kissimmee', N'FL', N'34741', 2, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000005', N'Emily', N'Davis', '1995-11-18', N'Female', N'emily.davis@ex.com', N'77 Hill Street', N'Tucson', N'AZ', N'85701', 8, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000006', N'Chris', N'Wilson', '1975-02-14', N'Male', N'chris.wilson@ex.com', N'9 Ocean View', N'Lenox', N'MA', N'01240', 1, 1);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000007', N'Nina', N'Garcia', '1988-07-07', N'Female', N'nina.garcia@ex.com', N'34 Maple Ave', N'Las Vegas', N'NV', N'89109', 5, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000008', N'Paul', N'Miller', '1980-12-01', N'Male', N'paul.miller@ex.com', N'56 River Road', N'Kissimmee', N'FL', N'34741', 4, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000009', N'Laura', N'Taylor', '1992-03-22', N'Female', N'laura.taylor@ex.com', N'18 Sunset Blvd', N'Tucson', N'AZ', N'85701', 9, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000010', N'Kevin', N'Anderson', '1986-08-09', N'Male', N'kevin.anderson@ex.com', N'63 Pine Street', N'Lenox', N'MA', N'01240', 2, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000011', N'Julia', N'Thomas', '1991-05-16', N'Female', N'julia.thomas@ex.com', N'27 Birch Lane', N'Las Vegas', N'NV', N'89109', 11, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000012', N'Sam', N'White', '1979-10-28', N'Male', N'sam.white@ex.com', N'41 Cedar Way', N'Kissimmee', N'FL', N'34741', 3, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000013', N'Kate', N'Harris', '1984-01-30', N'Female', N'kate.harris@ex.com', N'15 Elm Street', N'Tucson', N'AZ', N'85701', 7, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000014', N'Dan', N'Clark', '1993-04-05', N'Male', N'dan.clark@ex.com', N'82 Oak Avenue', N'Lenox', N'MA', N'01240', 1, 1);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000015', N'Mia', N'Lewis', '1989-09-19', N'Female', N'mia.lewis@ex.com', N'19 Willow Rd', N'Las Vegas', N'NV', N'89109', 6, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000016', N'Alex', N'Walker', '1983-11-11', N'Male', N'alex.walker@ex.com', N'70 Harbor St', N'Kissimmee', N'FL', N'34741', 10, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000017', N'Ruth', N'Hall', '1977-06-17', N'Female', N'ruth.hall@ex.com', N'23 Garden Path', N'Tucson', N'AZ', N'85701', 4, 0);
INSERT INTO booking.GUEST (GuestID, FirstName, LastName, DateOfBirth, Gender, Email, Street, City, State, ZipCode, No_Of_Visits, IsFirstTime) VALUES (N'G000018', N'Joe', N'Young', '1994-02-08', N'Male', N'joe.young@ex.com', N'58 Forest Dr', N'Lenox', N'MA', N'01240', 2, 0);
GO

-- GUEST_PHONENO (18 rows) --
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0101', N'G000001');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0102', N'G000002');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0103', N'G000003');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0104', N'G000004');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0105', N'G000005');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0106', N'G000006');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0107', N'G000007');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0108', N'G000008');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0109', N'G000009');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0110', N'G000010');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0111', N'G000011');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0112', N'G000012');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0113', N'G000013');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0114', N'G000014');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0115', N'G000015');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0116', N'G000016');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0117', N'G000017');
INSERT INTO booking.GUEST_PHONENO (PhoneNo, GuestID) VALUES (N'605-555-0118', N'G000018');
GO

-- PROPERTY (5 rows — the case has only 5 properties) --
INSERT INTO property.PROPERTY (PropertyID, PropertyName, Location, PropertyType) VALUES (N'P000001', N'Tucson', N'Tucson, Arizona', N'Destination');
INSERT INTO property.PROPERTY (PropertyID, PropertyName, Location, PropertyType) VALUES (N'P000002', N'Berkshires', N'Lenox, Massachusetts', N'Destination');
INSERT INTO property.PROPERTY (PropertyID, PropertyName, Location, PropertyType) VALUES (N'P000003', N'Las Vegas', N'Las Vegas, Nevada', N'SpaClub');
INSERT INTO property.PROPERTY (PropertyID, PropertyName, Location, PropertyType) VALUES (N'P000004', N'Kissimmee', N'Kissimmee, Florida', N'SpaClub');
INSERT INTO property.PROPERTY (PropertyID, PropertyName, Location, PropertyType) VALUES (N'P000005', N'Queen Mary II', N'At Sea', N'SpaClub');
GO

-- ROOM (15 rows) --
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000001', N'101', N'Deluxe', 2, 250.0, N'P000001');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000002', N'102', N'Luxury Suite', 4, 400.0, N'P000002');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000003', N'103', N'Deluxe', 2, 250.0, N'P000003');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000004', N'104', N'Luxury Suite', 4, 400.0, N'P000004');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000005', N'105', N'Deluxe', 2, 250.0, N'P000005');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000006', N'106', N'Luxury Suite', 4, 400.0, N'P000001');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000007', N'107', N'Deluxe', 2, 250.0, N'P000002');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000008', N'108', N'Luxury Suite', 4, 400.0, N'P000003');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000009', N'109', N'Deluxe', 2, 250.0, N'P000004');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000010', N'110', N'Luxury Suite', 4, 400.0, N'P000005');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000011', N'111', N'Deluxe', 2, 250.0, N'P000001');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000012', N'112', N'Luxury Suite', 4, 400.0, N'P000002');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000013', N'113', N'Deluxe', 2, 250.0, N'P000003');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000014', N'114', N'Luxury Suite', 4, 400.0, N'P000004');
INSERT INTO property.ROOM (RoomID, RoomNo, RoomType, Capacity, BaseRate, PropertyID) VALUES (N'R000015', N'115', N'Deluxe', 2, 250.0, N'P000005');
GO

-- DEPARTMENT (15 rows) --
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000001', 105000, N'Director1', N'Last1', N'P000001');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000002', 110000, N'Director2', N'Last2', N'P000002');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000003', 115000, N'Director3', N'Last3', N'P000003');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000004', 120000, N'Director4', N'Last4', N'P000004');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000005', 125000, N'Director5', N'Last5', N'P000005');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000006', 130000, N'Director6', N'Last6', N'P000001');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000007', 135000, N'Director7', N'Last7', N'P000002');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000008', 140000, N'Director8', N'Last8', N'P000003');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000009', 145000, N'Director9', N'Last9', N'P000004');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000010', 150000, N'Director10', N'Last10', N'P000005');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000011', 155000, N'Director11', N'Last11', N'P000001');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000012', 160000, N'Director12', N'Last12', N'P000002');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000013', 165000, N'Director13', N'Last13', N'P000003');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000014', 170000, N'Director14', N'Last14', N'P000004');
INSERT INTO property.DEPARTMENT (DepartmentID, DeptBudget, DirFirstName, DirLastName, PropertyID) VALUES (N'E000015', 175000, N'Director15', N'Last15', N'P000005');
GO

-- PACKAGE (15 rows) --
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000001', N'Deluxe Retreat', N'Summer', N'Deluxe', 3, 2);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000002', N'Luxury Suite', N'Winter', N'Luxury Suite', 5, 2);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000003', N'Wellness Week', N'Spring', N'Deluxe', 7, 1);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000004', N'Family Escape', N'Summer', N'Double', 4, 4);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000005', N'Couples Retreat', N'Autumn', N'Double', 3, 2);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000006', N'Solo Reset', N'Winter', N'Single', 3, 1);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000007', N'Fitness Focus', N'Spring', N'Single', 5, 1);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000008', N'Spa Weekend', N'Summer', N'Deluxe', 3, 2);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000009', N'Long Stay', N'Autumn', N'Luxury Suite', 7, 2);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000010', N'Short Break', N'Winter', N'Single', 3, 1);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000011', N'Health Check', N'Spring', N'Deluxe', 4, 1);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000012', N'Active Holiday', N'Summer', N'Double', 6, 2);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000013', N'Relaxation', N'Autumn', N'Deluxe', 5, 2);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000014', N'Premium Week', N'Winter', N'Luxury Suite', 7, 2);
INSERT INTO package.PACKAGE (PackageID, PackageName, Season, RoomType, NoOfNights, PartySize) VALUES (N'K000015', N'Budget Stay', N'Spring', N'Single', 3, 1);
GO

-- SERVICEVOUCHER (15 rows) --
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH001', N'K000001', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH002', N'K000002', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH003', N'K000003', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH004', N'K000004', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH005', N'K000005', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH006', N'K000006', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH007', N'K000007', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH008', N'K000008', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH009', N'K000009', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH010', N'K000010', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH011', N'K000011', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH012', N'K000012', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH013', N'K000013', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH014', N'K000014', 150.00, 3);
INSERT INTO package.SERVICEVOUCHER (VoucherType, PackageID, DollarAllowance, ServiceCountAllowance) VALUES (N'VCH015', N'K000015', 150.00, 3);
GO

-- RESERVATION (18 rows) --
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0001', '2026-06-05', '2026-06-09', 2, N'Deluxe Retreat', N'Destination', N'Deluxe', N'S000004', N'G000001');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0002', '2026-06-09', '2026-06-13', 2, N'Luxury Suite', N'Destination', N'Deluxe', N'S000009', N'G000002');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0003', '2026-06-13', '2026-06-17', 2, N'Wellness Week', N'Destination', N'Deluxe', N'S000012', N'G000003');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0004', '2026-06-17', '2026-06-21', 2, N'Family Escape', N'Destination', N'Deluxe', N'S000016', N'G000004');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0005', '2026-06-21', '2026-06-25', 2, N'Couples Retreat', N'Destination', N'Deluxe', N'S000004', N'G000005');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0006', '2026-06-25', '2026-06-29', 2, N'Solo Reset', N'Destination', N'Deluxe', N'S000009', N'G000006');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0007', '2026-06-29', '2026-07-03', 2, N'Fitness Focus', N'Destination', N'Deluxe', N'S000012', N'G000007');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0008', '2026-07-03', '2026-07-07', 2, N'Spa Weekend', N'Destination', N'Deluxe', N'S000016', N'G000008');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0009', '2026-07-07', '2026-07-11', 2, N'Long Stay', N'Destination', N'Deluxe', N'S000004', N'G000009');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0010', '2026-07-11', '2026-07-15', 2, N'Short Break', N'Destination', N'Deluxe', N'S000009', N'G000010');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0011', '2026-07-15', '2026-07-19', 2, N'Health Check', N'Destination', N'Deluxe', N'S000012', N'G000011');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0012', '2026-07-19', '2026-07-23', 2, N'Active Holiday', N'Destination', N'Deluxe', N'S000016', N'G000012');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0013', '2026-07-23', '2026-07-27', 2, N'Relaxation', N'Destination', N'Deluxe', N'S000004', N'G000013');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0014', '2026-07-27', '2026-07-31', 2, N'Premium Week', N'Destination', N'Deluxe', N'S000009', N'G000014');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0015', '2026-07-31', '2026-08-04', 2, N'Budget Stay', N'Destination', N'Deluxe', N'S000012', N'G000015');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0016', '2026-08-04', '2026-08-08', 2, N'Deluxe Retreat', N'Destination', N'Deluxe', N'S000016', N'G000016');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0017', '2026-08-08', '2026-08-12', 2, N'Luxury Suite', N'Destination', N'Deluxe', N'S000004', N'G000017');
INSERT INTO booking.RESERVATION (ReservationID, ArrivalDate, DepartureDate, NoOfGuest, PackageSelected, PropertyType, RoomType, StaffID, GuestID) VALUES (N'RES0018', '2026-08-12', '2026-08-16', 2, N'Wellness Week', N'Destination', N'Deluxe', N'S000009', N'G000018');
GO

-- STAY (18 rows) --
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00001', '2026-06-05', '2026-06-09', 2, N'G000001', N'P000001', N'K000001', N'S000004');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00002', '2026-06-09', '2026-06-13', 2, N'G000002', N'P000002', N'K000002', N'S000009');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00003', '2026-06-13', '2026-06-17', 2, N'G000003', N'P000003', N'K000003', N'S000012');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00004', '2026-06-17', '2026-06-21', 2, N'G000004', N'P000004', N'K000004', N'S000016');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00005', '2026-06-21', '2026-06-25', 2, N'G000005', N'P000005', N'K000005', N'S000004');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00006', '2026-06-25', '2026-06-29', 2, N'G000006', N'P000001', N'K000006', N'S000009');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00007', '2026-06-29', '2026-07-03', 2, N'G000007', N'P000002', N'K000007', N'S000012');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00008', '2026-07-03', '2026-07-07', 2, N'G000008', N'P000003', N'K000008', N'S000016');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00009', '2026-07-07', '2026-07-11', 2, N'G000009', N'P000004', N'K000009', N'S000004');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00010', '2026-07-11', '2026-07-15', 2, N'G000010', N'P000005', N'K000010', N'S000009');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00011', '2026-07-15', '2026-07-19', 2, N'G000011', N'P000001', N'K000011', N'S000012');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00012', '2026-07-19', '2026-07-23', 2, N'G000012', N'P000002', N'K000012', N'S000016');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00013', '2026-07-23', '2026-07-27', 2, N'G000013', N'P000003', N'K000013', N'S000004');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00014', '2026-07-27', '2026-07-31', 2, N'G000014', N'P000004', N'K000014', N'S000009');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00015', '2026-07-31', '2026-08-04', 2, N'G000015', N'P000005', N'K000015', N'S000012');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00016', '2026-08-04', '2026-08-08', 2, N'G000016', N'P000001', N'K000001', N'S000016');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00017', '2026-08-08', '2026-08-12', 2, N'G000017', N'P000002', N'K000002', N'S000004');
INSERT INTO booking.STAY (StayID, ArrivalDate, DepartureDate, PartySize, GuestID, PropertyID, PackageID, StaffID) VALUES (N'ST00018', '2026-08-12', '2026-08-16', 2, N'G000018', N'P000003', N'K000003', N'S000009');
GO

-- SERVICECATEGORY (5 rows) --
INSERT INTO service.SERVICECATEGORY (CategoryID, CategoryName) VALUES (N'C000001', N'Health and Healing');
INSERT INTO service.SERVICECATEGORY (CategoryID, CategoryName) VALUES (N'C000002', N'Spa');
INSERT INTO service.SERVICECATEGORY (CategoryID, CategoryName) VALUES (N'C000003', N'Sports');
INSERT INTO service.SERVICECATEGORY (CategoryID, CategoryName) VALUES (N'C000004', N'Complimentary');
INSERT INTO service.SERVICECATEGORY (CategoryID, CategoryName) VALUES (N'C000005', N'Nutrition');
GO

-- SERVICECATEGORY_SUBCATEGORY (10 rows) --
INSERT INTO service.SERVICECATEGORY_SUBCATEGORY (CategoryID, SubCategory) VALUES (N'C000001', N'Massage');
INSERT INTO service.SERVICECATEGORY_SUBCATEGORY (CategoryID, SubCategory) VALUES (N'C000001', N'Therapy');
INSERT INTO service.SERVICECATEGORY_SUBCATEGORY (CategoryID, SubCategory) VALUES (N'C000002', N'Facial');
INSERT INTO service.SERVICECATEGORY_SUBCATEGORY (CategoryID, SubCategory) VALUES (N'C000002', N'Sauna');
INSERT INTO service.SERVICECATEGORY_SUBCATEGORY (CategoryID, SubCategory) VALUES (N'C000003', N'Yoga');
INSERT INTO service.SERVICECATEGORY_SUBCATEGORY (CategoryID, SubCategory) VALUES (N'C000003', N'Pilates');
INSERT INTO service.SERVICECATEGORY_SUBCATEGORY (CategoryID, SubCategory) VALUES (N'C000004', N'Lecture');
INSERT INTO service.SERVICECATEGORY_SUBCATEGORY (CategoryID, SubCategory) VALUES (N'C000004', N'Meditation');
INSERT INTO service.SERVICECATEGORY_SUBCATEGORY (CategoryID, SubCategory) VALUES (N'C000005', N'Consult');
INSERT INTO service.SERVICECATEGORY_SUBCATEGORY (CategoryID, SubCategory) VALUES (N'C000005', N'Workshop');
GO

-- SERVICE (18 rows) --
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000001', N'Massage Therapy', N'Full-body massage', 60, 120.00, 0, N'C000002');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000002', N'Yoga Class', N'Guided yoga session', 60, 45.00, 0, N'C000003');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000003', N'Nutrition Consult', N'One-to-one nutrition', 45, 90.00, 0, N'C000005');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000004', N'Hydrotherapy', N'Water-based therapy', 45, 110.00, 0, N'C000001');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000005', N'Pilates', N'Core strength class', 60, 55.00, 0, N'C000003');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000006', N'Sauna Session', N'Guided sauna', 30, 35.00, 0, N'C000002');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000007', N'Meditation', N'Guided meditation', 30, 25.00, 1, N'C000004');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000008', N'Fitness Assessment', N'Health and fitness check', 60, 95.00, 0, N'C000001');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000009', N'Facial Treatment', N'Skin care facial', 60, 130.00, 0, N'C000002');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000010', N'Strength Training', N'Personal training', 60, 80.00, 0, N'C000003');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000011', N'Lecture Wellness', N'Wellness lecture', 60, 0.00, 1, N'C000004');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000012', N'Acupuncture', N'Acupuncture session', 45, 105.00, 0, N'C000001');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000013', N'Swimming Lesson', N'Pool coaching', 45, 50.00, 0, N'C000003');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000014', N'Diet Workshop', N'Group nutrition workshop', 90, 60.00, 0, N'C000005');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000015', N'Aromatherapy', N'Essential oil therapy', 45, 85.00, 0, N'C000002');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000016', N'Hiking Guide', N'Guided outdoor hike', 120, 40.00, 0, N'C000003');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000017', N'Sleep Coaching', N'Sleep health consult', 45, 75.00, 0, N'C000001');
INSERT INTO service.SERVICE (ServiceID, ServiceName, Description, DurationMinutes, StandardPrice, IsComplimentary, CategoryID) VALUES (N'V000018', N'Spa Manicure', N'Manicure and care', 45, 65.00, 0, N'C000002');
GO

-- DELIVERS (18 rows) --
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000001', N'V000001');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000002', N'V000002');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000003', N'V000003');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000004', N'V000004');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000005', N'V000005');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000006', N'V000006');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000007', N'V000007');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000008', N'V000008');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000009', N'V000009');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000010', N'V000010');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000011', N'V000011');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000012', N'V000012');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000013', N'V000013');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000014', N'V000014');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000015', N'V000015');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000016', N'V000016');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000017', N'V000017');
INSERT INTO service.DELIVERS (StaffID, ServiceID) VALUES (N'S000018', N'V000018');
GO

-- SERVICEAPPOINTMENT (30 rows; each within its stay dates) --
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00001', N'V000001', N'S000001', '2026-06-06 10:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00002', N'V000002', N'S000002', '2026-06-10 11:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00003', N'V000003', N'S000003', '2026-06-14 12:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00004', N'V000004', N'S000004', '2026-06-18 13:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00005', N'V000005', N'S000005', '2026-06-22 14:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00006', N'V000006', N'S000006', '2026-06-26 10:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00007', N'V000007', N'S000007', '2026-06-30 11:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00008', N'V000008', N'S000008', '2026-07-04 12:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00009', N'V000009', N'S000009', '2026-07-08 13:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00010', N'V000010', N'S000010', '2026-07-12 14:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00011', N'V000011', N'S000011', '2026-07-16 10:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00012', N'V000012', N'S000012', '2026-07-20 11:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00013', N'V000013', N'S000013', '2026-07-24 12:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00014', N'V000014', N'S000014', '2026-07-28 13:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00015', N'V000015', N'S000015', '2026-08-01 14:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00016', N'V000016', N'S000016', '2026-08-05 10:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00017', N'V000017', N'S000017', '2026-08-09 11:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00018', N'V000018', N'S000018', '2026-08-13 12:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00001', N'V000001', N'S000001', '2026-06-06 13:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00002', N'V000002', N'S000002', '2026-06-10 14:00:00', N'Completed', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00003', N'V000003', N'S000003', '2026-06-14 10:00:00', N'Scheduled', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00004', N'V000004', N'S000004', '2026-06-18 11:00:00', N'Scheduled', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00005', N'V000005', N'S000005', '2026-06-22 12:00:00', N'Scheduled', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00006', N'V000006', N'S000006', '2026-06-26 13:00:00', N'Scheduled', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00007', N'V000007', N'S000007', '2026-06-30 14:00:00', N'Scheduled', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00008', N'V000008', N'S000008', '2026-07-04 10:00:00', N'Scheduled', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00009', N'V000009', N'S000009', '2026-07-08 11:00:00', N'Scheduled', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00010', N'V000010', N'S000010', '2026-07-12 12:00:00', N'Scheduled', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00011', N'V000011', N'S000011', '2026-07-16 13:00:00', N'Scheduled', 0);
INSERT INTO service.SERVICEAPPOINTMENT (StayID, ServiceID, StaffID, ScheduledDateTime, Status, MedicalAlertFlag) VALUES (N'ST00012', N'V000012', N'S000012', '2026-07-20 14:00:00', N'Scheduled', 0);
GO

-- PRODUCTS (15 rows) --
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000001', N'Skin Cream', N'Beauty', 45.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000002', N'Herbal Tea', N'Wellness', 18.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000003', N'Yoga Mat', N'Fitness', 35.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000004', N'Wellness Book', N'Books', 25.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000005', N'Face Serum', N'Beauty', 60.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000006', N'Music CD', N'Music', 15.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000007', N'Protein Bar', N'Nutrition', 5.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000008', N'Spa Towel', N'Spa', 20.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000009', N'Vitamin Pack', N'Wellness', 30.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000010', N'Water Bottle', N'Fitness', 12.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000011', N'Body Lotion', N'Beauty', 28.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000012', N'Meditation Guide', N'Books', 22.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000013', N'Essential Oil', N'Wellness', 40.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000014', N'Gym Bag', N'Fitness', 50.00);
INSERT INTO products.PRODUCTS (ProductID, ProductName, Category, UnitPrice) VALUES (N'D000015', N'Sunscreen', N'Beauty', 16.00);
GO

-- ACTIVITY (15 rows) --
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000001', N'Activity 1', '2026-08-02 09:00:00', 20, N'Room 1', N'Instructor 1', N'P000001');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000002', N'Activity 2', '2026-08-03 09:00:00', 20, N'Room 2', N'Instructor 2', N'P000002');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000003', N'Activity 3', '2026-08-04 09:00:00', 20, N'Room 3', N'Instructor 3', N'P000003');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000004', N'Activity 4', '2026-08-05 09:00:00', 20, N'Room 4', N'Instructor 4', N'P000004');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000005', N'Activity 5', '2026-08-06 09:00:00', 20, N'Room 5', N'Instructor 5', N'P000005');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000006', N'Activity 6', '2026-08-07 09:00:00', 20, N'Room 6', N'Instructor 6', N'P000001');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000007', N'Activity 7', '2026-08-08 09:00:00', 20, N'Room 7', N'Instructor 7', N'P000002');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000008', N'Activity 8', '2026-08-09 09:00:00', 20, N'Room 8', N'Instructor 8', N'P000003');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000009', N'Activity 9', '2026-08-10 09:00:00', 20, N'Room 9', N'Instructor 9', N'P000004');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000010', N'Activity 10', '2026-08-01 09:00:00', 20, N'Room 10', N'Instructor 10', N'P000005');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000011', N'Activity 11', '2026-08-02 09:00:00', 20, N'Room 11', N'Instructor 11', N'P000001');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000012', N'Activity 12', '2026-08-03 09:00:00', 20, N'Room 12', N'Instructor 12', N'P000002');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000013', N'Activity 13', '2026-08-04 09:00:00', 20, N'Room 13', N'Instructor 13', N'P000003');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000014', N'Activity 14', '2026-08-05 09:00:00', 20, N'Room 14', N'Instructor 14', N'P000004');
INSERT INTO activity.ACTIVITY (ActivityID, Title, ScheduledDateTime, MaxCapacity, Location, Instructor, PropertyID) VALUES (N'A000015', N'Activity 15', '2026-08-06 09:00:00', 20, N'Room 15', N'Instructor 15', N'P000005');
GO

-- ACTIVITYATTENDANCE (18 rows) --
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000001', N'G000001', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000002', N'G000002', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000003', N'G000003', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000004', N'G000004', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000005', N'G000005', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000006', N'G000006', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000007', N'G000007', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000008', N'G000008', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000009', N'G000009', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000010', N'G000010', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000011', N'G000011', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000012', N'G000012', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000013', N'G000013', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000014', N'G000014', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000015', N'G000015', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000001', N'G000016', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000002', N'G000017', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
INSERT INTO activity.ACTIVITYATTENDANCE (ActivityID, GuestID, AttendanceStatus, CheckInTime, CheckOutTime) VALUES (N'A000003', N'G000018', N'Attended', '2026-08-02 09:00:00', '2026-08-02 10:00:00');
GO

-- GUESTFOLIO (18 rows) --
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000001', 500.00, '2026-06-09', N'Credit Card', N'Charge', N'ST00001', N'D000001');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000002', 525.00, '2026-06-13', N'Credit Card', N'Charge', N'ST00002', N'D000002');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000003', 550.00, '2026-06-17', N'Credit Card', N'Charge', N'ST00003', N'D000003');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000004', 575.00, '2026-06-21', N'Credit Card', N'Charge', N'ST00004', N'D000004');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000005', 600.00, '2026-06-25', N'Credit Card', N'Charge', N'ST00005', N'D000005');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000006', 625.00, '2026-06-29', N'Credit Card', N'Charge', N'ST00006', N'D000006');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000007', 650.00, '2026-07-03', N'Credit Card', N'Charge', N'ST00007', N'D000007');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000008', 675.00, '2026-07-07', N'Credit Card', N'Charge', N'ST00008', N'D000008');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000009', 700.00, '2026-07-11', N'Credit Card', N'Charge', N'ST00009', N'D000009');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000010', 725.00, '2026-07-15', N'Credit Card', N'Charge', N'ST00010', N'D000010');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000011', 750.00, '2026-07-19', N'Credit Card', N'Charge', N'ST00011', N'D000011');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000012', 775.00, '2026-07-23', N'Credit Card', N'Charge', N'ST00012', N'D000012');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000013', 800.00, '2026-07-27', N'Credit Card', N'Charge', N'ST00013', N'D000013');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000014', 825.00, '2026-07-31', N'Credit Card', N'Charge', N'ST00014', N'D000014');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000015', 850.00, '2026-08-04', N'Credit Card', N'Charge', N'ST00015', N'D000015');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000016', 875.00, '2026-08-08', N'Credit Card', N'Charge', N'ST00016', N'D000001');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000017', 900.00, '2026-08-12', N'Credit Card', N'Charge', N'ST00017', N'D000002');
INSERT INTO billing.GUESTFOLIO (FolioID, Amount, TransactionDate, PaymentMethod, TransactionType, StayID, ProductID) VALUES (N'F000018', 925.00, '2026-08-16', N'Credit Card', N'Charge', N'ST00018', N'D000003');
GO

-- TRANSACTION (18 rows) --
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000001', N'Completed', N'G000001');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000002', N'Completed', N'G000002');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000003', N'Completed', N'G000003');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000004', N'Completed', N'G000004');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000005', N'Completed', N'G000005');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000006', N'Completed', N'G000006');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000007', N'Completed', N'G000007');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000008', N'Completed', N'G000008');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000009', N'Completed', N'G000009');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000010', N'Completed', N'G000010');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000011', N'Completed', N'G000011');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000012', N'Completed', N'G000012');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000013', N'Completed', N'G000013');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000014', N'Completed', N'G000014');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000015', N'Completed', N'G000015');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000016', N'Completed', N'G000016');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000017', N'Completed', N'G000017');
INSERT INTO billing.[TRANSACTION] (TransactionID, TransactionStatus, GuestID) VALUES (N'T000018', N'Completed', N'G000018');
GO

-- PAYS (18 rows) --
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000001', N'F000001');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000002', N'F000002');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000003', N'F000003');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000004', N'F000004');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000005', N'F000005');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000006', N'F000006');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000007', N'F000007');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000008', N'F000008');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000009', N'F000009');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000010', N'F000010');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000011', N'F000011');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000012', N'F000012');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000013', N'F000013');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000014', N'F000014');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000015', N'F000015');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000016', N'F000016');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000017', N'F000017');
INSERT INTO billing.PAYS (TransactionID, FolioID) VALUES (N'T000018', N'F000018');
GO

-- QUESTIONNAIRE (15 rows) --
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000001', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000002', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000003', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000004', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000005', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000006', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000007', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000008', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000009', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000010', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000011', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000012', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000013', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000014', 0, 0);
INSERT INTO booking.QUESTIONNAIRE (QuestionnaireID, AnyRecentSurgery, IsPregnant) VALUES (N'Q000015', 0, 0);
GO

-- HEALTHDATA (15 rows) --
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000001', N'RES0001');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000002', N'RES0002');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000003', N'RES0003');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000004', N'RES0004');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000005', N'RES0005');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000006', N'RES0006');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000007', N'RES0007');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000008', N'RES0008');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000009', N'RES0009');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000010', N'RES0010');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000011', N'RES0011');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000012', N'RES0012');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000013', N'RES0013');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000014', N'RES0014');
INSERT INTO booking.HEALTHDATA (QuestionnaireID, ReservationID) VALUES (N'Q000015', N'RES0015');
GO

-- PREFERENCE (15 rows) --
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0001', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0002', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0003', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0004', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0005', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0006', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0007', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0008', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0009', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0010', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0011', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0012', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0013', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0014', N'Medium', N'Female', N'Morning');
INSERT INTO booking.PREFERENCE (ReservationID, MassagePressure, TherapistGender, TimeOfDay) VALUES (N'RES0015', N'Medium', N'Female', N'Morning');
GO

-- CENTMEMBERSHIP (6 rows) --
INSERT INTO booking.CENTMEMBERSHIP (MembershipID, GuestID, MembershipSDate, MembershipEDate, DiscountRate, RoomDiscount, ServiceDiscount, MinStayExempt) VALUES (N'M000001', N'G000001', '2026-01-01', '2026-12-31', 10.00, 10.00, 15.00, 0);
INSERT INTO booking.CENTMEMBERSHIP (MembershipID, GuestID, MembershipSDate, MembershipEDate, DiscountRate, RoomDiscount, ServiceDiscount, MinStayExempt) VALUES (N'M000002', N'G000002', '2026-01-01', '2026-12-31', 10.00, 10.00, 15.00, 0);
INSERT INTO booking.CENTMEMBERSHIP (MembershipID, GuestID, MembershipSDate, MembershipEDate, DiscountRate, RoomDiscount, ServiceDiscount, MinStayExempt) VALUES (N'M000003', N'G000003', '2026-01-01', '2026-12-31', 10.00, 10.00, 15.00, 0);
INSERT INTO booking.CENTMEMBERSHIP (MembershipID, GuestID, MembershipSDate, MembershipEDate, DiscountRate, RoomDiscount, ServiceDiscount, MinStayExempt) VALUES (N'M000004', N'G000004', '2026-01-01', '2026-12-31', 10.00, 10.00, 15.00, 0);
INSERT INTO booking.CENTMEMBERSHIP (MembershipID, GuestID, MembershipSDate, MembershipEDate, DiscountRate, RoomDiscount, ServiceDiscount, MinStayExempt) VALUES (N'M000005', N'G000005', '2026-01-01', '2026-12-31', 10.00, 10.00, 15.00, 0);
INSERT INTO booking.CENTMEMBERSHIP (MembershipID, GuestID, MembershipSDate, MembershipEDate, DiscountRate, RoomDiscount, ServiceDiscount, MinStayExempt) VALUES (N'M000006', N'G000006', '2026-01-01', '2026-12-31', 10.00, 10.00, 15.00, 0);
GO

-- Verification: row counts --
SELECT 'STAFF' AS TableName, COUNT(*) AS RowCount FROM staff.STAFF
UNION ALL SELECT 'GUEST', COUNT(*) FROM booking.GUEST
UNION ALL SELECT 'SERVICEAPPOINTMENT', COUNT(*) FROM service.SERVICEAPPOINTMENT
UNION ALL SELECT 'SERVICE', COUNT(*) FROM service.SERVICE;
GO