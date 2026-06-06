/* =====================================================================
   Домашнее задание: Агрегатные функции и группировка (БД «Hospital»)

   9 запросов с COUNT, SUM, AVG, MIN, GROUP BY и HAVING.

   Скрипт самодостаточный: создаёт схему БД «Hospital», наполняет
   данными и выполняет 9 запросов.

   Схема (5 таблиц):
     Departments         — отделения        (Building — номер корпуса)
     Doctors             — врачи             (ставка Salary, надбавка Premium)
     Wards               — палаты            (Places — мест; FK -> Departments)
     Examinations        — обследования
     DoctorsExaminations — кто/где проводит  (FK -> Doctors, Examinations, Wards)

   ВАЖНО: врач связан с отделением КОСВЕННО:
          Doctors -> DoctorsExaminations -> Wards -> Departments

   СУБД: Microsoft SQL Server (T-SQL)
   ===================================================================== */

-- 1. СОЗДАНИЕ БД И ТАБЛИЦ -----------------------------------------------

DROP DATABASE IF EXISTS HospitalDB;
GO
CREATE DATABASE HospitalDB;
GO
USE HospitalDB;
GO

CREATE TABLE Departments (
    Id       INT IDENTITY(1,1) PRIMARY KEY,
    Building INT          NOT NULL,           -- номер корпуса
    Name     NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Doctors (
    Id      INT IDENTITY(1,1) PRIMARY KEY,
    Name    NVARCHAR(50) NOT NULL,
    Surname NVARCHAR(50) NOT NULL,
    Salary  MONEY        NOT NULL CHECK (Salary > 0),   -- ставка
    Premium MONEY        NOT NULL DEFAULT 0 CHECK (Premium >= 0)  -- надбавка
);

CREATE TABLE Wards (
    Id           INT IDENTITY(1,1) PRIMARY KEY,
    Name         NVARCHAR(50) NOT NULL UNIQUE,
    Places       INT          NOT NULL CHECK (Places >= 1),  -- вместимость
    DepartmentId INT          NOT NULL REFERENCES Departments(Id)
);

CREATE TABLE Examinations (
    Id   INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE DoctorsExaminations (
    Id            INT IDENTITY(1,1) PRIMARY KEY,
    DoctorId      INT  NOT NULL REFERENCES Doctors(Id),
    ExaminationId INT  NOT NULL REFERENCES Examinations(Id),
    WardId        INT  NOT NULL REFERENCES Wards(Id),
    StartTime     TIME NOT NULL,
    EndTime       TIME NOT NULL
);
GO

-- 2. ЗАПОЛНЕНИЕ ДАННЫМИ -------------------------------------------------

INSERT INTO Departments (Building, Name) VALUES
    (1, N'Cardiology'),
    (1, N'Neurology'),
    (2, N'Surgery'),
    (3, N'Pediatrics'),
    (6, N'Oncology'),
    (7, N'Therapy'),
    (8, N'Traumatology');

INSERT INTO Doctors (Name, Surname, Salary, Premium) VALUES
    (N'Ivan',   N'Petrov',     2000, 500),
    (N'Anna',   N'Sidorova',   1800, 400),
    (N'Sergey', N'Ivanov',     2200, 600),
    (N'Maria',  N'Kuznetsova', 1900, 450),
    (N'Dmitry', N'Smirnov',    2100, 550),
    (N'Olga',   N'Popova',     1700, 300),
    (N'Pavel',  N'Volkov',     2000, 500),
    (N'Elena',  N'Morozova',   1600, 350);

-- Палаты. Суммы мест по корпусам подобраны для запроса 9:
--   корпус 1 = 110, корпус 6 = 75, корпус 7 = 110, корпус 8 = 9
INSERT INTO Wards (Name, Places, DepartmentId) VALUES
    (N'C1', 20, (SELECT Id FROM Departments WHERE Name=N'Cardiology')),
    (N'C2', 30, (SELECT Id FROM Departments WHERE Name=N'Cardiology')),
    (N'C3', 15, (SELECT Id FROM Departments WHERE Name=N'Cardiology')),
    (N'N1', 25, (SELECT Id FROM Departments WHERE Name=N'Neurology')),
    (N'N2', 20, (SELECT Id FROM Departments WHERE Name=N'Neurology')),
    (N'S1', 12, (SELECT Id FROM Departments WHERE Name=N'Surgery')),
    (N'S2',  8, (SELECT Id FROM Departments WHERE Name=N'Surgery')),
    (N'P1', 10, (SELECT Id FROM Departments WHERE Name=N'Pediatrics')),
    (N'P2',  5, (SELECT Id FROM Departments WHERE Name=N'Pediatrics')),
    (N'O1', 40, (SELECT Id FROM Departments WHERE Name=N'Oncology')),
    (N'O2', 35, (SELECT Id FROM Departments WHERE Name=N'Oncology')),
    (N'T1', 50, (SELECT Id FROM Departments WHERE Name=N'Therapy')),
    (N'T2', 60, (SELECT Id FROM Departments WHERE Name=N'Therapy')),
    (N'TR1', 9, (SELECT Id FROM Departments WHERE Name=N'Traumatology'));

INSERT INTO Examinations (Name) VALUES
    (N'Blood Test'),
    (N'X-Ray'),
    (N'MRI'),
    (N'Ultrasound'),
    (N'ECG');

-- Кто, какое обследование и в какой палате проводит.
-- В Cardiology обследования проводят 5 разных врачей (для запроса 5).
INSERT INTO DoctorsExaminations (DoctorId, ExaminationId, WardId, StartTime, EndTime) VALUES
    ((SELECT Id FROM Doctors WHERE Surname=N'Petrov'),     (SELECT Id FROM Examinations WHERE Name=N'Blood Test'), (SELECT Id FROM Wards WHERE Name=N'C1'),  '09:00', '10:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Sidorova'),   (SELECT Id FROM Examinations WHERE Name=N'X-Ray'),      (SELECT Id FROM Wards WHERE Name=N'C1'),  '10:00', '11:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Ivanov'),     (SELECT Id FROM Examinations WHERE Name=N'MRI'),        (SELECT Id FROM Wards WHERE Name=N'C2'),  '11:00', '12:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Kuznetsova'), (SELECT Id FROM Examinations WHERE Name=N'Blood Test'), (SELECT Id FROM Wards WHERE Name=N'C2'),  '12:00', '13:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Smirnov'),    (SELECT Id FROM Examinations WHERE Name=N'X-Ray'),      (SELECT Id FROM Wards WHERE Name=N'C3'),  '13:00', '14:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Popova'),     (SELECT Id FROM Examinations WHERE Name=N'Ultrasound'), (SELECT Id FROM Wards WHERE Name=N'N1'),  '09:00', '10:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Volkov'),     (SELECT Id FROM Examinations WHERE Name=N'ECG'),        (SELECT Id FROM Wards WHERE Name=N'O1'),  '10:00', '11:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Morozova'),   (SELECT Id FROM Examinations WHERE Name=N'Blood Test'), (SELECT Id FROM Wards WHERE Name=N'T1'),  '11:00', '12:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Petrov'),     (SELECT Id FROM Examinations WHERE Name=N'X-Ray'),      (SELECT Id FROM Wards WHERE Name=N'S1'),  '14:00', '15:00'),
    ((SELECT Id FROM Doctors WHERE Surname=N'Sidorova'),   (SELECT Id FROM Examinations WHERE Name=N'MRI'),        (SELECT Id FROM Wards WHERE Name=N'P1'),  '15:00', '16:00');
GO

/* =====================================================================
   3. ЗАПРОСЫ (агрегатные функции и группировка)
   ===================================================================== */

-- 1. Количество палат, вместимость которых больше 10
SELECT COUNT(*) AS WardsOver10
FROM Wards
WHERE Places > 10;

-- 2. Названия корпусов и количество палат в каждом из них
--    (корпус идентифицируется номером Building)
SELECT d.Building, COUNT(w.Id) AS WardsCount
FROM Departments d
JOIN Wards w ON w.DepartmentId = d.Id
GROUP BY d.Building;

-- 3. Названия отделений и количество палат в каждом из них
SELECT d.Name AS Department, COUNT(w.Id) AS WardsCount
FROM Departments d
LEFT JOIN Wards w ON w.DepartmentId = d.Id
GROUP BY d.Id, d.Name;

-- 4. Названия отделений и суммарную надбавку врачей в каждом из них
--    Врач связан с отделением через DoctorsExaminations -> Wards.
--    Каждого врача учитываем один раз на отделение (DISTINCT).
SELECT d.Name AS Department, SUM(dr.Premium) AS TotalPremium
FROM Departments d
JOIN (
        SELECT DISTINCT de.DoctorId, w.DepartmentId
        FROM DoctorsExaminations de
        JOIN Wards w ON w.Id = de.WardId
     ) x ON x.DepartmentId = d.Id
JOIN Doctors dr ON dr.Id = x.DoctorId
GROUP BY d.Id, d.Name;

-- 5. Названия отделений, в которых проводят обследования 5 и более врачей
SELECT d.Name AS Department
FROM Departments d
JOIN Wards w               ON w.DepartmentId = d.Id
JOIN DoctorsExaminations de ON de.WardId = w.Id
GROUP BY d.Id, d.Name
HAVING COUNT(DISTINCT de.DoctorId) >= 5;

-- 6. Количество врачей и их суммарная зарплата (ставка + надбавка)
SELECT COUNT(*) AS DoctorsCount,
       SUM(Salary + Premium) AS TotalSalary
FROM Doctors;

-- 7. Средняя зарплата (ставка + надбавка) врачей
SELECT AVG(Salary + Premium) AS AvgSalary
FROM Doctors;

-- 8. Названия палат с минимальной вместительностью
SELECT Name, Places
FROM Wards
WHERE Places = (SELECT MIN(Places) FROM Wards);

-- 9. В каких из корпусов 1, 6, 7 и 8 суммарное количество мест в палатах превышает 100
SELECT d.Building, SUM(w.Places) AS TotalPlaces
FROM Departments d
JOIN Wards w ON w.DepartmentId = d.Id
WHERE d.Building IN (1, 6, 7, 8)
GROUP BY d.Building
HAVING SUM(w.Places) > 100;
GO
