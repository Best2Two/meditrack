PRAGMA foreign_keys = ON;

INSERT INTO departments VALUES
(1,'Cardiology',100),
(2,'Pediatrics',200),
(3,'Endocrinology',300),
(4,'Dermatology',400),
(5,'Orthopedics',500); -- no doctors, used to show zero revenue

INSERT INTO doctors VALUES
(1,'Dr Ahmed','Cardiology',1),
(2,'Dr Mona','Cardiology',1),
(3,'Dr Sara','Pediatrics',2),
(4,'Dr Omar','Pediatrics',2),
(5,'Dr Nour','Endocrinology',3),
(6,'Dr Hany','Endocrinology',3),
(7,'Dr Laila','Dermatology',4),
(8,'Dr Karim','Dermatology',4);

INSERT INTO medications VALUES
(1,'Paracetamol',20),(2,'Ibuprofen',30),(3,'Amoxicillin',50),
(4,'Metformin',80),(5,'Insulin',150),(6,'Atorvastatin',90),
(7,'Amlodipine',70),(8,'Omeprazole',40),(9,'Cetirizine',25),
(10,'Salbutamol',60),(11,'Aspirin',15),(12,'Clopidogrel',120),
(13,'Levothyroxine',55),(14,'Vitamin D',35),(15,'Iron',45);

-- 50 patients
WITH RECURSIVE cnt(n) AS (
  SELECT 1 UNION ALL SELECT n+1 FROM cnt WHERE n < 50
)
INSERT INTO patients(patient_id,national_id,first_name,last_name,dob,gender,phone,city,blood_type)
SELECT
  n,
  printf('299%011d', n),
  'Patient' || n,
  'Test' || n,
  date('now', '-' ||
    (CASE
      WHEN n <= 10 THEN 65 + (n % 10)
      WHEN n % 5 = 0 THEN 8 + (n % 10)
      ELSE 25 + (n % 30)
    END) || ' years'),
  CASE WHEN n % 2 = 0 THEN 'F' ELSE 'M' END,
  printf('010%08d', n),
  CASE n % 4
    WHEN 0 THEN 'Alexandria'
    WHEN 1 THEN 'Cairo'
    WHEN 2 THEN 'Alexandria'
    ELSE 'Giza'
  END,
  CASE n % 4
    WHEN 0 THEN 'A+'
    WHEN 1 THEN 'O+'
    WHEN 2 THEN 'B+'
    ELSE 'AB+'
  END
FROM cnt;

-- 150 appointments: 100 Completed, 20 Scheduled, 15 Cancelled, 15 No-Show
WITH RECURSIVE cnt(n) AS (
  SELECT 1 UNION ALL SELECT n+1 FROM cnt WHERE n < 150
)
INSERT INTO appointments(appt_id,patient_id,doctor_id,appt_datetime,status)
SELECT
  n,
  CASE WHEN n > 135 THEN 1 ELSE ((n-1) % 49) + 1 END,
  CASE WHEN n <= 100 THEN ((n-1) % 7) + 1 ELSE ((n-1) % 8) + 1 END,
  CASE
    WHEN n <= 100 THEN datetime('now', '-' || (101-n) || ' days', '09:00')
    WHEN n <= 120 THEN datetime('now', '+' || (n-100) || ' days', '10:00')
    ELSE datetime('now', '-' || (n-100) || ' days', '11:00')
  END,
  CASE
    WHEN n <= 100 THEN 'Completed'
    WHEN n <= 120 THEN 'Scheduled'
    WHEN n <= 135 THEN 'Cancelled'
    ELSE 'No-Show'
  END
FROM cnt;

-- 100 prescriptions, only for completed appointments
WITH completed AS (
  SELECT appt_id FROM appointments WHERE status = 'Completed'
)
INSERT INTO prescriptions(appt_id,med_id,dosage,quantity)
SELECT appt_id, ((appt_id-1) % 15) + 1, 'Take as directed', 1
FROM completed;

-- 100 bills, one per completed appointment
INSERT INTO bills(appt_id, amount, status)
SELECT a.appt_id, d.visit_fee,
       CASE WHEN a.appt_id <= 58 THEN 'Paid' ELSE 'Unpaid' END
FROM appointments a
JOIN doctors doc ON a.doctor_id = doc.doctor_id
JOIN departments d ON doc.dept_id = d.dept_id
WHERE a.status = 'Completed';

-- 60 payments: 58 paid bills; two paid bills are split into 2 payments
WITH paid AS (
  SELECT bill_id, appt_id, amount FROM bills WHERE status = 'Paid'
)
INSERT INTO payments(bill_id, amount, method, paid_at)
SELECT bill_id,
       CASE WHEN appt_id IN (1,2) THEN amount / 2.0 ELSE amount END,
       CASE appt_id % 3
         WHEN 0 THEN 'Cash'
         WHEN 1 THEN 'Card'
         ELSE 'Insurance'
       END,
       date('now')
FROM paid
UNION ALL
SELECT bill_id, amount / 2.0, 'Cash', date('now')
FROM paid
WHERE appt_id IN (1,2);
