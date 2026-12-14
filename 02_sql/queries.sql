PRAGMA foreign_keys = ON;

-- Q1 | Author: Student A
SELECT * FROM patients
WHERE city = 'Alexandria'
ORDER BY last_name, first_name;

-- Q2
SELECT blood_type, COUNT(*) AS patient_count
FROM patients
GROUP BY blood_type
ORDER BY patient_count DESC;

-- Q3
SELECT d.doctor_name, d.specialty, dep.name AS department
FROM doctors d
JOIN departments dep ON d.dept_id = dep.dept_id;

-- Q4
SELECT a.appt_datetime, p.first_name || ' ' || p.last_name AS patient,
       d.doctor_name, a.status
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
WHERE date(a.appt_datetime) BETWEEN date('now','-30 days') AND date('now')
ORDER BY a.appt_datetime;

-- Q5
SELECT d.doctor_name, COUNT(a.appt_id) AS completed_visits
FROM doctors d
LEFT JOIN appointments a
  ON d.doctor_id = a.doctor_id AND a.status = 'Completed'
GROUP BY d.doctor_id;

-- Q6: N = 37
SELECT dep.name, COUNT(a.appt_id) AS appt_count
FROM departments dep
LEFT JOIN doctors d ON dep.dept_id = d.dept_id
LEFT JOIN appointments a ON d.doctor_id = a.doctor_id
GROUP BY dep.dept_id
HAVING COUNT(a.appt_id) > 37;

-- Q7
SELECT p.*
FROM patients p
LEFT JOIN appointments a ON p.patient_id = a.patient_id
WHERE a.appt_id IS NULL;

-- Q8
SELECT dep.name,
       COALESCE(SUM(pay.amount), 0) AS revenue_collected
FROM departments dep
LEFT JOIN doctors d ON dep.dept_id = d.dept_id
LEFT JOIN appointments a ON d.doctor_id = a.doctor_id
LEFT JOIN bills b ON a.appt_id = b.appt_id
LEFT JOIN payments pay ON b.bill_id = pay.bill_id
GROUP BY dep.dept_id;

-- Q9
SELECT m.name, COUNT(*) AS times_prescribed
FROM prescriptions pr
JOIN medications m ON pr.med_id = m.med_id
GROUP BY m.med_id
ORDER BY times_prescribed DESC
LIMIT 3;

-- Q10
SELECT patient_id, first_name || ' ' || last_name AS patient,
       CAST((julianday('now') - julianday(dob)) / 365.25 AS INTEGER) AS age
FROM patients
WHERE CAST((julianday('now') - julianday(dob)) / 365.25 AS INTEGER) >= 60;

-- Q11
SELECT d.doctor_name, COUNT(a.appt_id) AS total_appointments
FROM doctors d
JOIN appointments a ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id
HAVING COUNT(a.appt_id) > (
  SELECT AVG(cnt) FROM (
    SELECT COUNT(*) AS cnt FROM appointments GROUP BY doctor_id
  )
);

-- Q12
SELECT p.patient_id, p.first_name || ' ' || p.last_name AS patient,
       COUNT(b.bill_id) AS unpaid_bills,
       SUM(b.amount) AS outstanding
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
JOIN bills b ON a.appt_id = b.appt_id
WHERE b.status = 'Unpaid'
GROUP BY p.patient_id;

-- Q13
SELECT p.patient_id, p.first_name || ' ' || p.last_name AS patient,
       SUM(CASE WHEN a.status = 'No-Show' THEN 1 ELSE 0 END) AS no_shows,
       ROUND(100.0 * SUM(CASE WHEN a.status = 'No-Show' THEN 1 ELSE 0 END) / COUNT(*), 1) AS no_show_pct
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
GROUP BY p.patient_id
HAVING no_shows >= 2;

-- Q14
WITH c AS (
  SELECT d.doctor_id, d.doctor_name, d.dept_id,
         COUNT(a.appt_id) AS completed_visits
  FROM doctors d
  LEFT JOIN appointments a
    ON d.doctor_id = a.doctor_id AND a.status = 'Completed'
  GROUP BY d.doctor_id
)
SELECT doctor_name, dept_id, completed_visits,
       RANK() OVER (PARTITION BY dept_id ORDER BY completed_visits DESC) AS rnk
FROM c;

-- Q15
CREATE VIEW IF NOT EXISTS v_patient_summary AS
SELECT p.patient_id,
       p.first_name || ' ' || p.last_name AS patient,
       (SELECT COUNT(*) FROM appointments a WHERE a.patient_id = p.patient_id) AS total_visits,
       (SELECT MAX(appt_datetime) FROM appointments a WHERE a.patient_id = p.patient_id) AS last_visit,
       COALESCE((SELECT SUM(b.amount)
                 FROM bills b JOIN appointments a ON b.appt_id = a.appt_id
                 WHERE a.patient_id = p.patient_id), 0) AS total_billed,
       COALESCE((SELECT SUM(pay.amount)
                 FROM payments pay
                 JOIN bills b ON pay.bill_id = b.bill_id
                 JOIN appointments a ON b.appt_id = a.appt_id
                 WHERE a.patient_id = p.patient_id), 0) AS total_paid
FROM patients p;

SELECT * FROM v_patient_summary LIMIT 10;
