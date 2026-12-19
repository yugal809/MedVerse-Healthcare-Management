-- MedVerse Healthcare Management System
-- MySQL 8.0 | Database schema and fictional sample data
CREATE DATABASE IF NOT EXISTS medverse_db;
USE medverse_db;

CREATE TABLE PATIENT (
  Patient_ID INT PRIMARY KEY,
  First_Name VARCHAR(50) NOT NULL,
  Last_Name VARCHAR(50) NOT NULL,
  Date_of_Birth DATE NOT NULL,
  Gender VARCHAR(20),
  Email VARCHAR(254) UNIQUE,
  Phone VARCHAR(20) NOT NULL,
  Address VARCHAR(255),
  Blood_Group VARCHAR(5),
  CHECK (Date_of_Birth <= CURRENT_DATE)
) ;

CREATE TABLE DOCTOR (
  Doctor_ID INT PRIMARY KEY,
  First_Name VARCHAR(50) NOT NULL,
  Last_Name VARCHAR(50) NOT NULL,
  Specialization VARCHAR(100) NOT NULL,
  Qualification VARCHAR(150),
  Experience INT CHECK (Experience >= 0),
  Phone VARCHAR(20),
  Email VARCHAR(254) UNIQUE,
  Consultation_Fee DECIMAL(12,2) NOT NULL CHECK (Consultation_Fee >= 0)
) ;

CREATE TABLE APPOINTMENT (
  Appointment_ID INT PRIMARY KEY AUTO_INCREMENT,
  Patient_ID INT NOT NULL,
  Doctor_ID INT NOT NULL,
  Appointment_Date DATE NOT NULL,
  Appointment_Time TIME NOT NULL,
  Appointment_Status VARCHAR(20) NOT NULL
    CHECK (Appointment_Status IN ('Scheduled','Completed','Cancelled','No-Show')),
  Reason VARCHAR(255),
  Booking_Date DATE NOT NULL,
  FOREIGN KEY (Patient_ID) REFERENCES PATIENT(Patient_ID),
  FOREIGN KEY (Doctor_ID) REFERENCES DOCTOR(Doctor_ID)
) ;

CREATE TABLE CONSULTATION (
  Consultation_ID INT PRIMARY KEY,
  Appointment_ID INT NOT NULL UNIQUE,
  Consultation_Date DATE NOT NULL,
  Symptoms TEXT,
  Diagnosis TEXT,
  Doctor_Notes TEXT,
  Follow_Up_Date DATE,
  FOREIGN KEY (Appointment_ID) REFERENCES APPOINTMENT(Appointment_ID)
) ;

CREATE TABLE MEDICAL_RECORD (
  Record_ID INT PRIMARY KEY,
  Patient_ID INT NOT NULL,
  Record_Date DATE NOT NULL,
  Medical_Condition VARCHAR(255),
  Allergies TEXT,
  Previous_Illness TEXT,
  Treatment_Notes TEXT,
  FOREIGN KEY (Patient_ID) REFERENCES PATIENT(Patient_ID)
) ;

CREATE TABLE PRESCRIPTION (
  Prescription_ID INT PRIMARY KEY,
  Doctor_ID INT NOT NULL,
  Patient_ID INT NOT NULL,
  Prescription_Date DATE NOT NULL,
  Instructions TEXT,
  Duration VARCHAR(50),
  Notes TEXT,
  FOREIGN KEY (Doctor_ID) REFERENCES DOCTOR(Doctor_ID),
  FOREIGN KEY (Patient_ID) REFERENCES PATIENT(Patient_ID)
) ;

CREATE TABLE MEDICINE (
  Medicine_ID INT PRIMARY KEY,
  Medicine_Name VARCHAR(150) NOT NULL,
  Manufacturer VARCHAR(120),
  Dosage_Form VARCHAR(50),
  Strength VARCHAR(50),
  Unit_Price DECIMAL(12,2) NOT NULL CHECK (Unit_Price >= 0),
  Stock_Quantity INT NOT NULL CHECK (Stock_Quantity >= 0)
) ;

CREATE TABLE PRESCRIPTION_MEDICINE (
  Prescription_ID INT NOT NULL,
  Medicine_ID INT NOT NULL,
  Dosage VARCHAR(50),
  Frequency VARCHAR(100),
  Duration VARCHAR(50),
  Quantity INT NOT NULL CHECK (Quantity > 0),
  Instructions TEXT,
  PRIMARY KEY (Prescription_ID, Medicine_ID),
  FOREIGN KEY (Prescription_ID) REFERENCES PRESCRIPTION(Prescription_ID),
  FOREIGN KEY (Medicine_ID) REFERENCES MEDICINE(Medicine_ID)
) ;

CREATE TABLE DIAGNOSTIC_TEST (
  Test_ID INT PRIMARY KEY,
  Test_Name VARCHAR(150) NOT NULL,
  Test_Type VARCHAR(100),
  Test_Cost DECIMAL(12,2) NOT NULL CHECK (Test_Cost >= 0),
  Description TEXT
) ;

CREATE TABLE PATIENT_DIAGNOSTIC_TEST (
  Patient_ID INT NOT NULL,
  Test_ID INT NOT NULL,
  Test_Date DATE NOT NULL,
  Ordered_By INT,
  Test_Status VARCHAR(20) NOT NULL,
  Result_Status VARCHAR(30),
  PRIMARY KEY (Patient_ID, Test_ID),
  FOREIGN KEY (Patient_ID) REFERENCES PATIENT(Patient_ID),
  FOREIGN KEY (Test_ID) REFERENCES DIAGNOSTIC_TEST(Test_ID)
) ;

CREATE TABLE TEST_REPORT (
  Report_ID INT PRIMARY KEY,
  Patient_ID INT NOT NULL,
  Test_ID INT NOT NULL,
  Test_Date DATE NOT NULL,
  Result TEXT,
  Report_Status VARCHAR(20) NOT NULL
    CHECK (Report_Status IN ('Pending','Completed','Reviewed')),
  Remarks TEXT,
  Report_Date DATE,
  FOREIGN KEY (Patient_ID) REFERENCES PATIENT(Patient_ID),
  FOREIGN KEY (Test_ID) REFERENCES DIAGNOSTIC_TEST(Test_ID),
  CHECK (Report_Date IS NULL OR Report_Date >= Test_Date)
) ;

CREATE TABLE PAYMENT (
  Payment_ID INT PRIMARY KEY,
  Patient_ID INT NOT NULL,
  Payment_Date DATE NOT NULL,
  Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
  Payment_Method VARCHAR(50),
  Payment_Status VARCHAR(20) NOT NULL
    CHECK (Payment_Status IN ('Pending','Paid','Failed','Refunded')),
  Transaction_Reference VARCHAR(100) UNIQUE,
  FOREIGN KEY (Patient_ID) REFERENCES PATIENT(Patient_ID)
) ;

-- Fictional demonstration records
INSERT INTO PATIENT VALUES
(1,'Aarav','Sharma','2002-05-12','Male','aarav@example.com','9876500001','Rajpura','O+'),
(2,'Meera','Kaur','1999-09-21','Female','meera@example.com','9876500002','Patiala','B+');

INSERT INTO DOCTOR VALUES
(11,'Neha','Gupta','Cardiology','MD',9,'9876511001','neha@medverse.example',700.00),
(12,'Rohan','Mehta','General Medicine','MBBS',6,'9876511002','rohan@medverse.example',500.00);

INSERT INTO APPOINTMENT
(Appointment_ID,Patient_ID,Doctor_ID,Appointment_Date,Appointment_Time,Appointment_Status,Reason,Booking_Date)
VALUES
(101,1,11,'2026-11-10','10:00:00','Completed','Chest discomfort','2026-11-08'),
(102,2,12,'2026-11-11','11:30:00','Scheduled','Routine checkup','2026-11-09');

INSERT INTO CONSULTATION VALUES
(201,101,'2026-11-10','Mild pain','Acidity','Follow diet','2026-11-20');

INSERT INTO MEDICAL_RECORD VALUES
(301,1,'2026-11-10','Acidity','None','None','Diet advice'),
(302,2,'2026-11-01','Routine check','Dust','None','Observation');

INSERT INTO PRESCRIPTION VALUES
(401,11,1,'2026-11-10','After meals','5 days','Review'),
(402,12,2,'2026-11-11','With water','3 days','Routine');

INSERT INTO MEDICINE VALUES
(501,'Antacid','HealthLabs','Tablet','20 mg',30.00,100),
(502,'Vitamin C','WellCare','Tablet','500 mg',15.00,200);

INSERT INTO PRESCRIPTION_MEDICINE VALUES
(401,501,'1 tablet','Twice daily','5 days',10,'After food'),
(402,502,'1 tablet','Daily','3 days',3,'With water');

INSERT INTO DIAGNOSTIC_TEST VALUES
(601,'ECG','Cardiac',450.00,'Heart rhythm'),
(602,'CBC','Blood',300.00,'Blood count');

INSERT INTO PATIENT_DIAGNOSTIC_TEST VALUES
(1,601,'2026-11-10',11,'Completed','Available'),
(2,602,'2026-11-11',12,'Scheduled','Pending');

INSERT INTO TEST_REPORT VALUES
(701,1,601,'2026-11-10','Normal','Completed','No abnormality','2026-11-10'),
(702,2,602,'2026-11-11',NULL,'Pending',NULL,NULL);

INSERT INTO PAYMENT VALUES
(801,1,'2026-11-10',700.00,'UPI','Paid','MV-801'),
(802,2,'2026-11-11',500.00,'Card','Pending','MV-802');

-- Basic verification queries
SELECT * FROM PATIENT;
SELECT a.Appointment_ID,
       CONCAT(p.First_Name,' ',p.Last_Name) AS Patient,
       CONCAT(d.First_Name,' ',d.Last_Name) AS Doctor,
       a.Appointment_Date,a.Appointment_Time,a.Appointment_Status
FROM APPOINTMENT a
JOIN PATIENT p ON p.Patient_ID=a.Patient_ID
JOIN DOCTOR d ON d.Doctor_ID=a.Doctor_ID;

SELECT pm.Prescription_ID,m.Medicine_Name,pm.Dosage,pm.Quantity
FROM PRESCRIPTION_MEDICINE pm
JOIN MEDICINE m ON m.Medicine_ID=pm.Medicine_ID;

SELECT p.First_Name,t.Test_Name,r.Report_Status,r.Result
FROM TEST_REPORT r
JOIN PATIENT p ON p.Patient_ID=r.Patient_ID
JOIN DIAGNOSTIC_TEST t ON t.Test_ID=r.Test_ID;
