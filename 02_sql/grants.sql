-- MySQL / PostgreSQL style RBAC grants
CREATE DATABASE IF NOT EXISTS meditrack;
USE meditrack;

CREATE ROLE 'reception';
CREATE ROLE 'doctor';
CREATE ROLE 'accounting';
CREATE ROLE 'researcher';

GRANT SELECT ON meditrack.v_reception TO 'reception';
GRANT SELECT ON meditrack.v_doctor TO 'doctor';
GRANT SELECT ON meditrack.v_accounting TO 'accounting';
GRANT SELECT ON meditrack.v_research_patients TO 'researcher';

CREATE USER 'reception_user'@'%' IDENTIFIED BY 'pass123';
GRANT 'reception' TO 'reception_user'@'%';

CREATE USER 'doctor_user'@'%' IDENTIFIED BY 'pass123';
GRANT 'doctor' TO 'doctor_user'@'%';

CREATE USER 'accounting_user'@'%' IDENTIFIED BY 'pass123';
GRANT 'accounting' TO 'accounting_user'@'%';

CREATE USER 'researcher_user'@'%' IDENTIFIED BY 'pass123';
GRANT 'researcher' TO 'researcher_user'@'%';
