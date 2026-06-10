/* =====================================================================
   Домашнее задание: Проектирование БД «Hospital» средствами DDL

   Создаётся схема из 5 таблиц. Все связи и ограничения реализованы
   прямо в скрипте (PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK, DEFAULT,
   NOT NULL). Ограничения вынесены в именованные CONSTRAINT, чтобы было
   видно, что и где проверяется.

   Схема:
     Departments         — отделения
     Doctors             — врачи
     Wards               — палаты            (FK -> Departments)
     Examinations        — обследования
     DoctorsExaminations — кто/где/когда     (FK -> Doctors, Examinations, Wards)

   СУБД: Microsoft SQL Server (T-SQL)
   ===================================================================== */

DROP DATABASE IF EXISTS HospitalDB;
GO
CREATE DATABASE HospitalDB;
GO
USE HospitalDB;
GO

-- Отделения ------------------------------------------------------------
CREATE TABLE Departments (
    Id       INT           IDENTITY(1,1) NOT NULL,
    Building  INT          NOT NULL,                 -- номер корпуса (1..5)
    Name     NVARCHAR(100) NOT NULL,                 -- название отделения

    CONSTRAINT PK_Departments        PRIMARY KEY (Id),
    CONSTRAINT UQ_Departments_Name   UNIQUE (Name),
    CONSTRAINT CK_Departments_Build  CHECK (Building BETWEEN 1 AND 5),
    CONSTRAINT CK_Departments_Name   CHECK (LEN(Name) > 0)   -- не пустое
);
GO

-- Врачи ----------------------------------------------------------------
CREATE TABLE Doctors (
    Id       INT            IDENTITY(1,1) NOT NULL,
    Name     NVARCHAR(MAX)  NOT NULL,                -- имя
    Surname  NVARCHAR(MAX)  NOT NULL,                -- фамилия
    Salary   MONEY          NOT NULL,                -- ставка ( > 0 )
    Premium  MONEY          NOT NULL CONSTRAINT DF_Doctors_Premium DEFAULT 0,  -- надбавка ( >= 0 )

    CONSTRAINT PK_Doctors           PRIMARY KEY (Id),
    CONSTRAINT CK_Doctors_Name      CHECK (LEN(Name) > 0),
    CONSTRAINT CK_Doctors_Surname   CHECK (LEN(Surname) > 0),
    CONSTRAINT CK_Doctors_Salary    CHECK (Salary > 0),
    CONSTRAINT CK_Doctors_Premium   CHECK (Premium >= 0)
);
GO

-- Палаты ---------------------------------------------------------------
CREATE TABLE Wards (
    Id            INT          IDENTITY(1,1) NOT NULL,
    Name          NVARCHAR(20) NOT NULL,             -- номер/имя палаты
    Places        INT          NOT NULL,             -- мест ( >= 1 )
    DepartmentId  INT          NOT NULL,             -- к какому отделению

    CONSTRAINT PK_Wards            PRIMARY KEY (Id),
    CONSTRAINT UQ_Wards_Name       UNIQUE (Name),
    CONSTRAINT CK_Wards_Name       CHECK (LEN(Name) > 0),
    CONSTRAINT CK_Wards_Places     CHECK (Places >= 1),
    CONSTRAINT FK_Wards_Department FOREIGN KEY (DepartmentId)
        REFERENCES Departments(Id)
);
GO

-- Обследования ---------------------------------------------------------
CREATE TABLE Examinations (
    Id    INT           IDENTITY(1,1) NOT NULL,
    Name  NVARCHAR(100) NOT NULL,                    -- название обследования

    CONSTRAINT PK_Examinations       PRIMARY KEY (Id),
    CONSTRAINT UQ_Examinations_Name  UNIQUE (Name),
    CONSTRAINT CK_Examinations_Name  CHECK (LEN(Name) > 0)
);
GO

-- Врачи и обследования (связующая таблица) -----------------------------
CREATE TABLE DoctorsExaminations (
    Id             INT  IDENTITY(1,1) NOT NULL,
    DoctorId       INT  NOT NULL,
    ExaminationId  INT  NOT NULL,
    WardId         INT  NOT NULL,
    StartTime      TIME NOT NULL,                    -- начало (08:00..18:00)
    EndTime        TIME NOT NULL,                    -- конец  ( > StartTime )

    CONSTRAINT PK_DoctorsExaminations PRIMARY KEY (Id),

    CONSTRAINT FK_DocExam_Doctor      FOREIGN KEY (DoctorId)
        REFERENCES Doctors(Id),
    CONSTRAINT FK_DocExam_Examination FOREIGN KEY (ExaminationId)
        REFERENCES Examinations(Id),
    CONSTRAINT FK_DocExam_Ward        FOREIGN KEY (WardId)
        REFERENCES Wards(Id),

    CONSTRAINT CK_DocExam_StartRange  CHECK (StartTime BETWEEN '08:00' AND '18:00'),
    CONSTRAINT CK_DocExam_EndAfter    CHECK (EndTime > StartTime)
);
GO
