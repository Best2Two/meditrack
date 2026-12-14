# MediTrack — Clinic & Healthcare Database Project

A clean, modular implementation of a hybrid relational (SQLite) and document-oriented (MongoDB) healthcare management system.

## Project Structure

```text
meditrack_project/
├── README.md
├── 01_design/
│   ├── erd.mmd               # Mermaid ERD source
│   └── erd.png               # Entity-Relationship Diagram
├── 02_sql/
│   ├── schema.sql            # Tables, constraints, and audit triggers
│   ├── data.sql              # Seed data (departments, doctors, 50 patients, 150 appointments, bills, payments)
│   ├── queries.sql           # 15 analytical & operational SQL queries + summary view
│   ├── transactions.sql      # Atomic booking, unique-slot rollback, and bill payment transactions
│   ├── security.sql          # Role-based SQLite views & pseudonymized research view
│   └── grants.sql            # MySQL/PostgreSQL RBAC roles and user grants
├── 03_mongodb/
│   ├── insert_data.js        # Seeds 100 clinical visit documents with specialty-specific fields
│   ├── queries.js            # Clinical queries ($elemMatch, regex, array updates, compound index)
│   ├── aggregations.js       # Multi-stage aggregation pipelines (BP averages, top diagnoses, abnormal labs)
│   └── security.js           # Read-only clinical role and anonymized researcher view
├── 04_hybrid/
│   ├── integration.py        # Cross-database Python script combining SQLite schedules & MongoDB HbA1c labs
│   └── requirements.txt      # Python dependencies
└── 05_report/
    └── report_notes.md       # Architecture rationale, 3NF proof, GDPR mapping, and lessons learned
```

## Execution Order

### 1. Relational Database (SQLite)
Run the SQL scripts in exact dependency order:
```bash
sqlite3 meditrack.db < 02_sql/schema.sql
sqlite3 meditrack.db < 02_sql/data.sql
sqlite3 meditrack.db < 02_sql/queries.sql
sqlite3 meditrack.db < 02_sql/transactions.sql
sqlite3 meditrack.db < 02_sql/security.sql
```
*(Note: `02_sql/grants.sql` demonstrates standard MySQL/PostgreSQL `CREATE ROLE` / `GRANT` syntax.)*

### 2. Document Database (MongoDB)
Ensure `mongod` is running locally on `localhost:27017`, then run:
```bash
mongosh 03_mongodb/insert_data.js
mongosh 03_mongodb/queries.js
mongosh 03_mongodb/aggregations.js
mongosh 03_mongodb/security.js
```

### 3. Hybrid Python Integration
Install `pymongo` and run the cross-database high-risk patient alert script:
```bash
pip install -r 04_hybrid/requirements.txt
python 04_hybrid/integration.py
```
