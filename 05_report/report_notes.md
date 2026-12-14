# MediTrack — Healthcare Database Course Report Notes

## 1. Entity-Relationship Design & Normalization (3NF)
- **Entities**: `DEPARTMENTS`, `DOCTORS`, `PATIENTS`, `APPOINTMENTS`, `MEDICATIONS`, `PRESCRIPTIONS`, `BILLS`, `PAYMENTS`, and `AUDIT_LOG`.
- **3NF Example**: Storing `visit_fee` inside `appointments` would violate Third Normal Form (3NF) because `visit_fee` functionally depends on `dept_id` (via `doctors`), not on `appt_id` (a transitive dependency). Keeping `visit_fee` exclusively in `departments` eliminates update anomalies.

## 2. SQL vs. NoSQL Justification
- **Relational Database (SQLite / SQL)**: Used for `patients`, `doctors`, `departments`, `appointments`, `medications`, `prescriptions`, `bills`, and `payments` where strict schema enforcement, foreign key integrity, ACID transactions (booking & billing), and structured financial aggregations are mandatory.
- **Document Store (MongoDB)**: Used for `medical_records` (clinical visit details) to support flexible schemas, embedded arrays (`diagnoses`, `lab_results`), nested objects (`vitals`), and specialty-specific subdocuments (`ecg` for Cardiology, `growth` for Pediatrics).

## 3. Data Modeling Trade-off: Why Embed Clinical Details per Visit?
- Clinical details (`vitals`, `diagnoses`, `lab_results`) are always queried together with the specific visit and vary across medical specialties.
- Visits are stored as **separate documents** rather than embedding all visits inside a single `patient` document because a patient can accumulate dozens or hundreds of visits over time, which would risk unbounded document growth and exceed MongoDB's 16 MB BSON document limit.

## 4. Security & GDPR Compliance Mapping

| GDPR Principle | Implementation | Location |
|---|---|---|
| **Data Minimisation** | Role-specific views expose only the exact columns required for each staff role | `02_sql/security.sql`, `03_mongodb/security.js` |
| **Purpose Limitation** | Separated access paths for Reception (`v_reception`), Doctors (`v_doctor`), Accounting (`v_accounting`), and Researchers (`v_research_patients`, `v_research_records`) | `02_sql/security.sql`, `02_sql/grants.sql`, `03_mongodb/security.js` |
| **Accountability** | Automatic `audit_log` triggers recording before/after JSON snapshots on `patients` `UPDATE` and `DELETE` | `02_sql/schema.sql` |
| **Pseudonymisation** | `v_research_patients` replaces direct identifiers with a random hex pseudonym and generalizes DOB into age bands (`0-17`, `18-39`, `40-59`, `60+`) | `02_sql/security.sql` |

## 5. Hybrid Integration & Cross-Database Consistency
- **Consistency Risk**: Because SQLite and MongoDB operate independently without a distributed two-phase commit (2PC), a scheduled appointment could be committed in SQL while its corresponding MongoDB clinical record fails to write or becomes stale.
- **Detection & Prevention**:
  1. Write to SQL first and commit the transaction before writing to MongoDB.
  2. Enforce idempotency using `appointment_id` as a unique key in MongoDB.
  3. Run a nightly reconciliation job comparing `appt_id` / `patient_id` records across both databases to flag missing or orphaned entries.

## 6. Key Lessons Learned
- Atomic transactions (`BEGIN` / `COMMIT` / `ROLLBACK`) prevent partial states such as an appointment without a bill or double-booked doctor slots.
- SQLite requires `PRAGMA foreign_keys = ON;` per connection to enforce referential integrity.
- Querying arrays of embedded objects in MongoDB requires `$elemMatch` so multiple conditions apply to the same array element.
