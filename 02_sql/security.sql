PRAGMA foreign_keys = ON;

-- Reception: schedule + patient phone, no money/clinical details
CREATE VIEW IF NOT EXISTS v_reception AS
SELECT a.appt_id,
       p.first_name || ' ' || p.last_name AS patient,
       p.phone,
       d.doctor_name,
       a.appt_datetime,
       a.status
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id;

-- Doctor: patient/appointment details, no payments
CREATE VIEW IF NOT EXISTS v_doctor AS
SELECT a.appt_id, p.patient_id,
       p.first_name || ' ' || p.last_name AS patient,
       p.dob, p.gender, p.phone,
       d.doctor_name, a.appt_datetime, a.status
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id;

-- Accounting: bills and payments only
CREATE VIEW IF NOT EXISTS v_accounting AS
SELECT b.bill_id, a.appt_id,
       p.first_name || ' ' || p.last_name AS patient,
       b.amount AS bill_amount,
       b.status AS bill_status,
       pay.payment_id,
       pay.amount AS paid_amount,
       pay.method
FROM bills b
JOIN appointments a ON b.appt_id = a.appt_id
JOIN patients p ON a.patient_id = p.patient_id
LEFT JOIN payments pay ON b.bill_id = pay.bill_id;

-- Researcher: anonymized, pseudonymous ID, age band only
CREATE VIEW IF NOT EXISTS v_research_patients AS
SELECT 'P' || lower(hex(randomblob(6))) AS pseudonym,
       CASE
         WHEN age < 18 THEN '0-17'
         WHEN age < 40 THEN '18-39'
         WHEN age < 60 THEN '40-59'
         ELSE '60+'
       END AS age_band,
       gender, city, blood_type
FROM (
  SELECT gender, city, blood_type,
         CAST((julianday('now') - julianday(dob)) / 365.25 AS INTEGER) AS age
  FROM patients
);
