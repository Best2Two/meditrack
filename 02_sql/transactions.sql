PRAGMA foreign_keys = ON;

-- T1: book appointment + create unpaid bill
BEGIN;
INSERT INTO appointments(appt_id, patient_id, doctor_id, appt_datetime, status)
VALUES (151, 1, 1, date('now','+7 days'), 'Scheduled');

INSERT INTO bills(appt_id, amount, status)
SELECT 151, dep.visit_fee, 'Unpaid'
FROM doctors d
JOIN departments dep ON d.dept_id = dep.dept_id
WHERE d.doctor_id = 1;
COMMIT;

-- T1 duplicate: same doctor and same time -> UNIQUE violation -> rollback
BEGIN;
INSERT INTO appointments(appt_id, patient_id, doctor_id, appt_datetime, status)
VALUES (152, 2, 1, date('now','+7 days'), 'Scheduled');
-- The next line should not run if the unique constraint fails.
INSERT INTO bills(appt_id, amount, status)
SELECT 152, dep.visit_fee, 'Unpaid'
FROM doctors d
JOIN departments dep ON d.dept_id = dep.dept_id
WHERE d.doctor_id = 1;
ROLLBACK;

-- T2: pay a bill atomically
BEGIN;
INSERT INTO payments(bill_id, amount, method, paid_at)
SELECT bill_id, amount, 'Cash', date('now')
FROM bills
WHERE appt_id = 59;

UPDATE bills SET status = 'Paid' WHERE appt_id = 59;
COMMIT;
