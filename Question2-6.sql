--Question 2
CREATE TABLE Advisor (
    Advisor_ID INT IDENTITY(1,1) UNIQUE NOT NULL, 
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50) NOT NULL,
    Registration_Number CHAR(7) NOT NULL UNIQUE,
	PRIMARY KEY(Advisor_ID)
);

CREATE TABLE Client (
    Client_ID INT IDENTITY(1,1) UNIQUE NOT NULL,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50) NOT NULL,
    Contact_Number VARCHAR(15) NOT NULL,
	PRIMARY KEY(Client_ID)
);

CREATE TABLE Consultation (
    Consultation_ID INT IDENTITY(1,1) UNIQUE NOT NULL, 
    Advisor_ID INT ,
    Client_ID INT ,
    Consultation_Date DATE NOT NULL,
    Consultation_Time TIME NOT NULL,
	PRIMARY KEY(Consultation_ID),
	FOREIGN KEY(Advisor_ID) REFERENCES Advisor(Advisor_ID),
	FOREIGN KEY(Client_ID) REFERENCES Client(Client_ID)
);

CREATE TABLE Invoice (
    Invoice_ID INT IDENTITY(1,1) UNIQUE NOT NULL,
    Consultation_ID INT ,
    Amount DECIMAL(10,2) NOT NULL,
    Invoice_Status VARCHAR(10) CHECK (Invoice_Status IN ('Paid', 'Unpaid')),
	PRIMARY KEY(Invoice_ID),
	FOREIGN KEY(Consultation_ID) REFERENCES Consultation(Consultation_ID)
);


--Question 3

INSERT INTO Advisor (First_Name, Last_Name, Registration_Number) VALUES
('Tim', 'Jones', '1234567'),
('Alex', 'Dube', '2345678'),
('Ryan', 'Phillips', '3456789'),
('Lisa', 'Mokoena', '4567890'),
('David', 'Smith', '5678901');

INSERT INTO Client (First_Name, Last_Name, Contact_Number) VALUES
('Frank', 'Nkosi', '0823456789'),
('Thabo', 'Malope', '0765678901'),
('Ronald', 'Brown', '0712345678'),
('Sipho', 'Dlamini', '0834567890'),
('John', 'Adams', '0798765432');

INSERT INTO Consultation (Advisor_ID, Client_ID, Consultation_Date, Consultation_Time) VALUES
(1, 1, '2025-02-12', '10:00:00'),
(2, 2, '2025-05-15', '13:00:00'),
(3, 3, '2025-05-15', '15:00:00'),
(4, 4, '2025-05-16', '09:00:00'),
(5, 5, '2025-05-16', '11:00:00'),
(1, 2, '2025-01-17', '14:00:00'),
(2, 3, '2025-05-18', '10:30:00'),
(3, 4, '2025-05-18', '11:30:00'),
(4, 5, '2025-05-19', '12:00:00'),
(5, 1, '2025-05-20', '14:30:00'),
(1, 3, '2025-05-21', '15:30:00'),
(2, 4, '2024-10-22', '09:00:00'),
(3, 5, '2025-05-23', '10:30:00'),
(4, 1, '2025-01-24', '11:00:00'),
(5, 2, '2025-05-25', '12:00:00');

INSERT INTO Invoice (Consultation_ID, Amount, Invoice_Status) VALUES
(1, 2000.00, 'Unpaid'),
(2, 450.00, 'Unpaid'),
(3, 1000.00, 'Unpaid'),
(4, 750.00, 'Paid'),
(5, 650.00, 'Paid'),
(6, 1200.00, 'Unpaid'),
(7, 500.00, 'Unpaid'),
(8, 300.00, 'Paid'),
(9, 980.00, 'Unpaid'),
(10, 2100.00, 'Paid');



--question 4
SELECT TOP 1 A.First_Name, A.Last_Name, COUNT(C.Consultation_ID) AS Consultation_Count
FROM Advisor A
JOIN Consultation C ON A.Advisor_ID = C.Advisor_ID
GROUP BY A.First_Name, A.Last_Name
ORDER BY Consultation_Count DESC;



--Question 5
SELECT 
    FORMAT(C.Consultation_Date, 'dddd') AS Day,
    A.First_Name + ' ' + A.Last_Name AS Advisor,
    CL.First_Name + ' ' + CL.Last_Name AS Client,
    FORMAT(C.Consultation_Time, 'hh:mm:ss tt') AS Time 
FROM Consultation C
JOIN Advisor A ON C.Advisor_ID = A.Advisor_ID
JOIN Client CL ON C.Client_ID = CL.Client_ID
WHERE C.Consultation_Date BETWEEN GETDATE() AND DATEADD(DAY, 7, GETDATE())
ORDER BY C.Consultation_Date;



--Question 6
SELECT 
    CL.First_Name + ' ' + CL.Last_Name AS Client,
    SUM(I.Amount) AS Unpaid,
    SUM(I.Amount * DATEDIFF(DAY, DATEADD(WEEK, 4, C.Consultation_Date), GETDATE()) * 0.005) AS Interest,
    SUM(I.Amount + (I.Amount * DATEDIFF(DAY, DATEADD(WEEK, 4, C.Consultation_Date), GETDATE()) * 0.005)) AS Amount_Due
FROM Invoice I
JOIN Consultation C ON I.Consultation_ID = C.Consultation_ID
JOIN Client CL ON C.Client_ID = CL.Client_ID
WHERE I.Invoice_Status = 'Unpaid' 
AND DATEADD(WEEK, 4, C.Consultation_Date) <= GETDATE() 
GROUP BY CL.First_Name, CL.Last_Name
ORDER BY Amount_Due DESC;

