-- Run on an EMPTY test database after schema.sql. The last insert MUST fail.
INSERT INTO doctors (name,specialty,duration_min,fee_pkr) VALUES ('Test','Test',30,0);
INSERT INTO patients (full_name,phone) VALUES ('Test','000');
INSERT INTO appointments (reference,patient_id,doctor_id,concern,starts_at,ends_at,blocks_until)
 VALUES ('A',1,1,'t','2027-01-01 10:00+05','2027-01-01 10:30+05','2027-01-01 10:30+05');
INSERT INTO appointments (reference,patient_id,doctor_id,concern,starts_at,ends_at,blocks_until)
 VALUES ('B',1,1,'t','2027-01-01 10:15+05','2027-01-01 10:45+05','2027-01-01 10:45+05');
