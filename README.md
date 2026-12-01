# Canyon Ranch: Relational Database and Data Warehouse Design

End-to-end database project for **Canyon Ranch**, a luxury wellness resort with five properties and 500+ spa, health, and hospitality services. I designed and built the physical SQL Server database and the data warehouse for this team project, turning disconnected lodging, guest, and paper-based activity systems into one integrated database for daily operations and management reporting.

**Course:** DSCI 723 — Data Management and Warehousing, University of South Dakota, Spring 2026
**Tools:** Microsoft SQL Server · SSMS · T-SQL · ERDPlus
**Team:** Group 5 — Sanjay Kumar Singh, Abigail Torome, Swetha Lnu, Isaac Wainaina, Sharon Wamalwa · Supervised by Dr. Bartlomiej Hanus

> All data is fictional sample data for an academic case study.

## At a glance

| | |
|---|---|
| Relational database | 26 tables, 8 schemas, normalized to 3NF |
| Physical implementation | SQL Server, with PK/FK constraints, CHECK/DEFAULT constraints, and documented ON DELETE / ON UPDATE rules |
| Indexes | 3 non-clustered indexes on the most-queried columns |
| Views | 2 — one operational, one analytical |
| Data warehouse | Star schema: 1 fact table, 6 dimension tables, SCD Type 2 on Guest |
| Analytical queries | ROLLUP, GROUPING SETS, 3-month rolling average, and a custom business-intelligence query |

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

- Primary keys, foreign keys, and CHECK / DEFAULT constraints on every table.
- A documented **ON DELETE / ON UPDATE** rule for every foreign key. For example, deleting a guest with stay history is blocked to protect billing records, while phone numbers are removed with the guest.
- **3 non-clustered indexes** on the most common lookups: appointments by date, stays by guest, and charges by stay.
- Sample data for every core table (minimum 15 rows per core table), loaded in dependency order with referential integrity verified.

### 4. Analytical SQL

- **Query 1 — Multi-table JOIN (6 tables):** full appointment schedule — guest, property, service, and staff.
- **Query 2 — Aggregate + GROUP BY / HAVING:** which services bring in the most revenue.
- **Query 3 — CTE + RANK:** ranking guests by total spending.
- **Query 4 — Window functions (RANK, LAG):** which repeat guests spent 20% more on a later visit.
- **Query 5 — Correlated subquery:** which guest booked the most appointments with each staff member.
- **Query 6 — Stored procedure `usp_BookServiceAppointment`:** books an appointment only after checking that the stay exists, belongs to the guest, falls within the stay dates, and does not double-book the staff member.

### 5. Views

- **`booking.vw_GuestStayDetail` (operational):** one screen per guest — stay dates, property, every appointment, medical-alert flags, and service preferences — so coordinators do not have to write joins.
- **`service.vw_ServiceUtilizationByHour` (analytical):** appointment counts by service category, property, and hour of day, to plan staff schedules and spot quiet periods for promotions.

### 6. Data warehouse (Milestone 3)

A **star schema** in the `CR_DW` schema:

- **Fact table:** `fact_ServiceAppointment` — grain is **one row per service appointment**, with revenue and duration as measures.
- **Dimensions:** `dim_Date`, `dim_Guest`, `dim_Service`, `dim_Property`, `dim_Staff`, `dim_Package` — integer surrogate keys, with original business keys kept for traceability.
- **Slowly Changing Dimension Type 2 on Guest** (`StartDate`, `EndDate`, `IsCurrent`), so changes to address, contact details, and loyalty tier keep their history.
- **`dim_Date` populated for every calendar date from 1 Jan 2000 to 31 Dec 2010** using a recursive CTE.

Warehouse queries:

- **ROLLUP:** revenue by service category, property, and year.
- **GROUPING SETS:** appointment counts at four levels (grand total, by category, by property, by property + category).
- **3-month rolling average:** appointments per property per month, flagging months more than 15% above the rolling average as seasonal peaks — August 2026 at Tucson was the peak in the sample data.
- **Custom BI query:** revenue per guest by visit-frequency tier, to support loyalty decisions.

### 7. Data privacy and ethics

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

## Repository structure

```
CanyonRanchDB_Updated.sql          # Corrected physical schema (Milestone 2, revised) — 26 tables, indexes, views
CanyonRanchDBTeam.sql             # Earlier version of the physical schema
CanyonRanchSampleData.sql         # Fictional sample data — 18 guests, 18 stays, 30 appointments, 15+ rows per core table
DSCI723_Group5_M2_Queries.sql     # Advanced queries 1–6, including usp_BookServiceAppointment
CanyonRanchDW.sql                 # Data warehouse — CR_DW star schema, dim_Date, FKs, and ETL load
CanyonRanchDWQueries.sql          # Warehouse queries — ROLLUP, GROUPING SETS, 3-month rolling average, BI query
CorrectedCanyonERD.erdplus        # Corrected ER diagram (ERDPlus)
Group 5 Milestone 1, 2, 3 Submission.pdf   # Full final report
```

## How to run

1. Open SQL Server Management Studio (SSMS).
2. Run `CanyonRanchDB_Updated.sql` — the corrected design. It creates the database, schemas, tables, indexes, and views.
3. Run `CanyonRanchSampleData.sql` on `CanyonRanchDB`. It loads the fictional sample data in dependency order.
4. Run the queries in `DSCI723_Group5_M2_Queries.sql`.
5. Run `CanyonRanchDW.sql` to create the `CanyonRanchDW` database, build the `CR_DW` star schema, populate `dim_Date`, and load the fact and dimension tables from `CanyonRanchDB`.
6. Run `CanyonRanchDWQueries.sql` on `CanyonRanchDW` for the warehouse analysis.

## Notes and next steps

- `dim_Date` is populated 1 Jan 2000 – 31 Dec 2026. The report states 2000–2010, but its own peak-month query finds August 2026 as the peak, and the sample data is dated June–August 2026 — a 2000–2010 date dimension cannot join to 2026 fact rows, so the range was extended. The script header documents this.
- The report says every core table has at least 15 rows. That holds in the new sample-data script except for Property: the case has only 5 properties. That is documented in the script header.
- The database backup (`.bak`) referenced in the report is not in this repository.
- The natural next step for this project is an operations dashboard on top of the warehouse: service utilization by hour and property, peak months, revenue by category, and repeat-guest spending, with recommendations for staffing and promotions.
