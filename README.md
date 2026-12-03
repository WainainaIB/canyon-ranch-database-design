# Canyon Ranch: Relational Database and Data Warehouse Design

End-to-end database project for **Canyon Ranch**, a luxury wellness resort with five properties and 500+ spa, health, and hospitality services. For this team project I built the physical SQL Server database and the physical data warehouse, turning disconnected lodging, guest, and paper-based activity systems into one integrated database for daily operations and management reporting.

- **Course:** DSCI 723 — Data Management and Warehousing, University of South Dakota, Spring 2026
- **Tools:** Microsoft SQL Server · SSMS · T-SQL · ERDPlus
- **Team:** Group 5 — Sanjay Kumar Singh, Abigail Torome, Swetha Lnu, Isaac Wainaina, Sharon Wamalwa · Supervised by Dr. Bartlomiej Hanus

> All data is fictional sample data for an academic case study.

## At a glance

| | |
|---|---|
| Relational database | 26 tables, 8 schemas, normalized to 3NF |
| Physical implementation | SQL Server, with PK/FK constraints, 38 CHECK, 7 UNIQUE and 8 DEFAULT constraints, and a documented ON DELETE / ON UPDATE rule for every foreign key |
| Indexes | 3 non-clustered indexes on the most-queried columns |
| Views | 2 — one operational, one analytical |
| Sample data | 48 guests, 99 stays and 711 service appointments, January 2005 – December 2006 |
| Data warehouse | Star schema: 1 fact table, 6 dimension tables, SCD Type 2 on Guest |
| Analytical queries | 6 relational queries (including a stored procedure) and 4 warehouse queries: ROLLUP, GROUPING SETS, 3-month rolling average, and a business-intelligence query |

## Business problem

Canyon Ranch ran on disconnected systems: a legacy lodging system (CLS), a standalone guest application (Guestware), paper-based activity tracking, and no integrated point-of-sale system. Staff could not see a full guest profile, analyze service use, or make data-driven decisions.

The goal was one integrated database that supports daily operations — reservations, stays, service scheduling, billing — and management reporting on service utilization, revenue, and seasonal demand.

## What we built

### 1. Conceptual design (Milestone 1)

An ER model in ERDPlus covering guests, stays, properties, rooms, staff, services, packages, activities, products, billing, and health data. **STAY** is the central entity, linking reservations, service bookings, charges, and activities. Weak entities (CentennialMembership, ServiceVoucher) and associative entities (ServiceAppointment, ActivityAttendance, Payments) handle dependent and many-to-many relationships.

### 2. Relational schema and normalization (Milestone 2)

The ER model was mapped to **26 tables across 8 schemas** — `booking`, `property`, `service`, `billing`, `package`, `staff`, `activity`, and `products` — using the ER-to-relational mapping rules from Jukic et al. (2026).

Functional dependencies were enumerated for every relation, and each table was normalized to **Third Normal Form (3NF)**, with BCNF where applicable. Multivalued attributes (guest phone numbers, service subcategories) were mapped to their own tables.

### 3. Physical implementation in SQL Server (Milestone 2)

- Primary keys and foreign keys on every table.
- **Named CHECK and UNIQUE constraints** on the business rules: allowed values for appointment, payment and transaction status, departure after arrival, non-negative prices and budgets, complimentary services priced at zero, and unique guest e-mails, room numbers per property, and property, package, service, category and product names.
- A documented **ON DELETE / ON UPDATE** rule for every foreign key. For example, deleting a guest with stay history is blocked to protect billing records, while phone numbers are removed with the guest.
- **3 non-clustered indexes** on the most common lookups: appointments by date, stays by guest, and charges by stay.

### 4. Sample data

`CanyonRanchSampleData.sql` loads every table in dependency order, with at least 15 rows in each core table (Property has 5, as the case has five properties). The data follows the case's business rules:

- Stays run from January 2005 to December 2006, inside the 2000–2010 history covered by the warehouse date dimension.
- 29 of the 48 guests return at least once, and a few return to a different property.
- Every appointment falls within its stay, uses a staff member qualified to deliver the service, and never overlaps another appointment for the same staff member or guest. About 93% are completed; the rest are cancelled or no-shows.
- Each stay has a reservation, a health questionnaire, a folio (package or room, services, products) and a settled payment.

### 5. Analytical SQL (Milestone 2)

Service revenue throughout is the standard price of **completed** appointments; cancelled and no-show appointments earn nothing, and complimentary services are free. The warehouse uses the same rule, so the two reconcile.

- **Query 1 — Multi-table JOIN:** a summary of every stay — guest, property, arrival and departure dates, package, total folio charges, and the assigned program coordinator.
- **Query 2 — Aggregate + GROUP BY / HAVING:** total revenue and average revenue per guest by service category at one property, keeping categories above $10,000.
- **Query 3 — CTE:** the five most frequently booked services at each property, with category, bookings and revenue.
- **Query 4 — Window functions (RANK, LAG):** guests ranked at each property by spend per visit, and the guests who spent more than 20% more on a return visit to the same property.
- **Query 5 — Correlated subquery:** for each staff member, the guest who booked the most appointments with them.
- **Query 6 — Stored procedure `service.usp_BookServiceAppointment`:** books an appointment only if the staff member is qualified to deliver the service, the appointment falls within the stay dates, and the staff member has no overlapping appointment (using each service's duration). Failed checks call RAISERROR with a descriptive message. The script demonstrates one successful call (rolled back, so the script can be re-run) and three failing calls.

### 6. Views

- **`booking.vw_GuestStayDetail` (operational):** each guest's most recent stay — property, dates, every booked appointment, medical alerts from the health questionnaire, and massage, therapist and time-of-day preferences — so program coordinators do not have to write joins.
- **`service.vw_ServiceUtilizationByHour` (analytical):** appointment counts by service category, property, and hour of day (cancelled appointments excluded), to plan staff schedules and spot quiet periods for promotions.

### 7. Data warehouse (Milestone 3)

A **star schema** in the `CR_DW` schema of a separate `CanyonRanchDW` database:

- **Fact table:** `fact_ServiceAppointment`, grain **one row per service appointment**. Measures: `NetRevenue` (revenue from completed appointments), `DurationMinutes` (service minutes delivered) and `AppointmentCount`. All three are fully additive.
- **Dimensions:** `dim_Date`, `dim_Guest`, `dim_Service`, `dim_Property`, `dim_Staff`, `dim_Package`, with integer surrogate keys and the original business keys kept for traceability. All fact foreign keys are named and added with ALTER TABLE.
- **`dim_Date`** holds every date from 1 Jan 2000 to 31 Dec 2010, populated with a recursive CTE, with day, month, quarter, year, day of week, weekend and peak-season flags (January–April, Tucson's high season).
- **Slowly Changing Dimension Type 2 on Guest:** address, e-mail and loyalty tier keep their history in new rows (`StartDate`, `EndDate`, `IsCurrent`), maintained by the procedure `CR_DW.usp_ApplyGuestChange`. Fact rows link to the guest version in effect on the appointment date. The script ends with a demonstration: a guest moves from Dallas to Scottsdale, and her earlier appointments stay with the Dallas row.
- **ETL** with INSERT…SELECT from `CanyonRanchDB`, followed by a reconciliation query that checks the warehouse's appointment counts and revenue against the relational source, by property.

Warehouse queries:

- **ROLLUP:** revenue by service category, and by property and year with property subtotals and a grand total, sorted by property and year descending.
- **GROUPING SETS:** appointment counts by property, by service category, by property and category, and the grand total, each row labelled with its level.
- **3-month rolling average:** appointments per property per calendar month (months with no appointments count as zero), flagging months more than 15% above the rolling average as potential seasonal peaks.
- **Business-intelligence query:** average service revenue per guest by visit-frequency tier, overall, by property and by package, to show where repeat guests spend more and where loyalty offers would pay off.

### 8. Data privacy and ethics

Every table was classified into four sensitivity tiers: Public, Internal, Confidential, and Restricted / PHI. Five privacy risk scenarios were analyzed (insider access to health data, guest re-identification, insecure payment storage, access to preference data, and retention / right-to-erasure), with mitigations including role-based access, row-level security, encryption, audit triggers, and a retention policy. Obligations under **HIPAA, CCPA/CPRA, and GDPR** were assessed.

## My contributions — Isaac Wainaina

This was a team project. The work below is what I personally did, as recorded in the final report's contribution statements for each milestone.

### Milestone 1 — Service-side ER design

- Designed the entities and keys for **Service, Service Category, Service Appointment, Package, Service Voucher, Transaction/Charge, Product, and Lecture/Class/Activity**.
- Specified attribute types and justified the primary keys.
- Defined all relationships for those entities, with cardinality and participation.
- Built and maintained the ERDPlus diagram for that part of the model.

### Milestone 2 — DDL Developer & Constraints Specialist

- Wrote **all CREATE TABLE statements** — column names, data types, NOT NULL, UNIQUE, DEFAULT, and CHECK constraints.
- Implemented **all primary-key and foreign-key constraints**, with the ON DELETE / ON UPDATE rule for each one and a written justification.
- Created the **3 non-clustered indexes**, with justification for each.
- Created **both views**: `vw_GuestStayDetail` and `vw_ServiceUtilizationByHour`.
- Documented the DDL script and explained each constraint decision in the report.
- Made structural corrections while building the physical database, including adding an associative entity between Reservation and Questionnaire, and revising the Membership–Guest relationship to use a partial key and an identifying relationship.
- Verified that the sample data loaded without referential-integrity errors.

### Milestone 3 — Data Warehouse Physical Developer

- Created the **`CR_DW` schema** in SQL Server.
- Wrote the CREATE TABLE statements for **all fact and dimension tables**, with surrogate keys and the `fact_` / `dim_` naming convention.
- Wrote the T-SQL script to populate **`dim_Date` for 1 Jan 2000 – 31 Dec 2010** using a recursive CTE.
- Created **all foreign-key constraints** between the fact table and the dimension tables.
- Attempted the extra-credit ETL: wrote INSERT…SELECT statements to load the fact and dimension tables from the relational database.

*Work by teammates, for context: the relational schema and normalization analysis, the sample-data generation, Queries 1–3, Queries 4–6 and the stored procedure, the warehouse conceptual design and analytical queries, and the ethics and privacy analysis were owned by other team members.*

## Changes since the graded submission

After grading, the scripts were revised to match the project brief more closely. The design itself (tables, columns and relationships) is unchanged, so the ER diagram and the report still describe it.

- **Schema (`CanyonRanchDB_Updated.sql`):** added the named CHECK and UNIQUE constraints listed above (the graded script had one CHECK constraint and no UNIQUE constraints); corrected foreign-key comments that did not match the code; rebuilt `vw_GuestStayDetail` to show each guest's most recent stay with medical alerts (the old version joined every reservation of a guest to every appointment, duplicating rows, and left out stays without appointments); excluded cancelled appointments from `vw_ServiceUtilizationByHour`; saved as UTF-8.
- **Sample data (`CanyonRanchSampleData.sql`):** regenerated. The old data was dated June–August 2026, outside the 2000–2010 date dimension. It had 18 guests with one stay each and 30 appointments, too few for the brief's $10,000 filter in Query 2, and with no return visits Query 4 had nothing to compare.
- **Queries 1–6 (`DSCI723_Group5_M2_Queries.sql`):** fixed the database name (`CanyonRanchDB1`); rewrote Queries 1–3 to answer the brief's questions (stay summary with package, charges and coordinator; category revenue at one property above $10,000; top 5 services per property); made Query 4 compare return visits to the same property in both parts and count completed appointments only; rebuilt the stored procedure to check staff qualification, check overlaps using service duration rather than identical start times, let SQL Server generate the IDENTITY appointment ID (the old procedure inserted a text ID into an integer identity column), run in a transaction with TRY/CATCH, and set the medical-alert flag from the health questionnaire.
- **Warehouse (`CanyonRanchDW.sql`):** `dim_Date` now covers 2000–2010 as the brief requires and adds quarter, day name, weekend and peak-season flags; fixed a syntax error in the row-count check (`RowCount` is a reserved word); revenue counts completed appointments only; added the SCD Type 2 procedure and demonstration, fact-to-guest-version matching, a documented grain and measures, and the reconciliation query.
- **Warehouse queries (`CanyonRanchDWQueries.sql`):** added level labels and the required sort to ROLLUP and GROUPING SETS; the rolling average now includes empty months and no longer truncates to an integer; the business-intelligence query now answers the brief's requirement (revenue per guest by package, property and visit-frequency tier) instead of counting appointments as visits.

## Known gaps against the brief

These need new columns or tables, which would change the graded design, so they are listed here rather than changed:

- `DEPARTMENT` has no department name or type (Hotel, Spa, Health and Healing), and neither `STAFF` nor `SERVICE` records a department.
- `SERVICEAPPOINTMENT` does not record the room or facility used.
- The prebooking call and the program-coordinator intake session are not modelled as interactions linked to the stay.
- Product purchases on `GUESTFOLIO` have no quantity or point of sale.
- `PACKAGE` has no nightly rate.
- `RESERVATION` stores package, property type and room type as text rather than foreign keys, and neither it nor `STAY` references a room. `STAY` has no `ReservationID`; reservations and stays are matched on guest and arrival date.
- The fact table has only additive measures. A semi-additive measure, such as a membership or account balance, would need a periodic snapshot fact table.
- The database backup (`.bak`) required by the brief is not in this repository.

## Repository structure

```
CanyonRanchDB_Updated.sql          # Physical schema (Milestone 2, revised) — 26 tables, constraints, indexes, views
CanyonRanchDBTeam.sql              # Earlier version of the physical schema, kept for reference
CanyonRanchSampleData.sql          # Fictional sample data — 48 guests, 99 stays, 711 appointments (2005–2006)
DSCI723_Group5_M2_Queries.sql      # Queries 1–6, including service.usp_BookServiceAppointment and its demonstration
CanyonRanchDW.sql                  # Data warehouse — CR_DW star schema, dim_Date, FKs, SCD Type 2 procedure, ETL and reconciliation
CanyonRanchDWQueries.sql           # Warehouse queries — ROLLUP, GROUPING SETS, 3-month rolling average, BI query
CorrectedCanyonERD.erdplus         # ER diagram (ERDPlus)
Group 5 Milestone 1, 2, 3 Submission.pdf   # Final report as submitted
```

## How to run

1. Open SQL Server Management Studio (SQL Server 2016 SP1 or later, for `CREATE OR ALTER`).
2. Run `CanyonRanchDB_Updated.sql`. It creates `CanyonRanchDB` with its schemas, tables, constraints, indexes, and views.
3. Run `CanyonRanchSampleData.sql`. It loads the sample data in dependency order and finishes with row counts.
4. Run `DSCI723_Group5_M2_Queries.sql`. The stored-procedure demonstration rolls back its successful booking, so the script can be run more than once.
5. Run `CanyonRanchDW.sql`. It creates `CanyonRanchDW`, builds the `CR_DW` star schema, populates `dim_Date`, loads the warehouse from `CanyonRanchDB`, checks it against the source, and runs the SCD Type 2 demonstration.
6. Run `CanyonRanchDWQueries.sql` for the warehouse analysis.

## Next steps

An operations dashboard on top of the warehouse: service utilization by hour and property, peak months, revenue by category, and repeat-guest spending, with recommendations for staffing and promotions.
