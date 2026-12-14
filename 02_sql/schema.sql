PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS bills;
DROP TABLE IF EXISTS prescriptions;
DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS medications;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS doctors;
DROP TABLE IF EXISTS departments;
DROP TABLE IF EXISTS audit_log;

CREATE TABLE departments (
  dept_id INTEGER PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  visit_fee REAL NOT NULL CHECK (visit_fee >= 0)
);

CREATE TABLE doctors (
  doctor_id INTEGER PRIMARY KEY,
  doctor_name TEXT NOT NULL,
  specialty TEXT,
  dept_id INTEGER NOT NULL REFERENCES departments(dept_id)
);

CREATE TABLE patients (
  patient_id INTEGER PRIMARY KEY,
  national_id TEXT NOT NULL UNIQUE CHECK (length(national_id) = 14),
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  dob TEXT NOT NULL,
  gender TEXT CHECK (gender IN ('M','F')),
  phone TEXT,
  city TEXT,
  blood_type TEXT
);

CREATE TABLE appointments (
  appt_id INTEGER PRIMARY KEY,
  patient_id INTEGER NOT NULL REFERENCES patients(patient_id),
  doctor_id INTEGER NOT NULL REFERENCES doctors(doctor_id),
  appt_datetime TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'Scheduled'
    CHECK (status IN ('Scheduled','Completed','Cancelled','No-Show')),
  UNIQUE (doctor_id, appt_datetime)
);

CREATE TABLE medications (
  med_id INTEGER PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  price REAL NOT NULL CHECK (price >= 0)
);

CREATE TABLE prescriptions (
  rx_id INTEGER PRIMARY KEY,
  appt_id INTEGER NOT NULL REFERENCES appointments(appt_id),
  med_id INTEGER NOT NULL REFERENCES medications(med_id),
  dosage TEXT,
  quantity INTEGER NOT NULL CHECK (quantity > 0)
);

CREATE TABLE bills (
  bill_id INTEGER PRIMARY KEY,
  appt_id INTEGER NOT NULL UNIQUE REFERENCES appointments(appt_id),
  amount REAL NOT NULL CHECK (amount >= 0),
  status TEXT NOT NULL DEFAULT 'Unpaid'
    CHECK (status IN ('Paid','Partial','Unpaid'))
);

CREATE TABLE payments (
  payment_id INTEGER PRIMARY KEY,
  bill_id INTEGER NOT NULL REFERENCES bills(bill_id),
  amount REAL NOT NULL CHECK (amount > 0),
  method TEXT NOT NULL CHECK (method IN ('Cash','Card','Insurance')),
  paid_at TEXT NOT NULL DEFAULT (date('now'))
);

CREATE TABLE audit_log (
  log_id INTEGER PRIMARY KEY,
  table_name TEXT,
  record_id INTEGER,
  action TEXT,
  old_values TEXT,
  new_values TEXT,
  changed_at TEXT DEFAULT CURRENT_TIMESTAMP
);

-- Audit triggers
CREATE TRIGGER trg_patients_update
AFTER UPDATE ON patients
BEGIN
  INSERT INTO audit_log(table_name, record_id, action, old_values, new_values)
  VALUES (
    'patients',
    OLD.patient_id,
    'UPDATE',
    json_object('first_name',OLD.first_name,'last_name',OLD.last_name,'phone',OLD.phone,'city',OLD.city),
    json_object('first_name',NEW.first_name,'last_name',NEW.last_name,'phone',NEW.phone,'city',NEW.city)
  );
END;

CREATE TRIGGER trg_patients_delete
AFTER DELETE ON patients
BEGIN
  INSERT INTO audit_log(table_name, record_id, action, old_values, new_values)
  VALUES (
    'patients',
    OLD.patient_id,
    'DELETE',
    json_object('first_name',OLD.first_name,'last_name',OLD.last_name,'phone',OLD.phone,'city',OLD.city),
    NULL
  );
END;
