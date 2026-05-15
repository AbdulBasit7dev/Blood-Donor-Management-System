Create database BloodBankDB
--User Table
CREATE TABLE Users (
    UserID INT PRIMARY KEY IDENTITY,
    Username NVARCHAR(50) UNIQUE NOT NULL,
    Password NVARCHAR(50) NOT NULL
);
INSERT INTO Users (Username, Password) VALUES ('admin','123')
select * from Users
--Donor Table
CREATE TABLE Donors (
    DonorID INT PRIMARY KEY IDENTITY,
    Name NVARCHAR(100) NOT NULL,
    Age INT CHECK (Age >= 18),
    BloodGroup NVARCHAR(5) NOT NULL,
    Units INT DEFAULT 0 CHECK (Units >= 0)
);
drop table Donors
select * from Donors
--Donation Table
CREATE TABLE Donations (
    DonationID INT PRIMARY KEY IDENTITY,
    DonorID INT,
	Name varchar(30),
    BloodGroup NVARCHAR(5),
    Units INT CHECK (Units > 0),
    DonationDate DATE DEFAULT GETDATE(),
    FOREIGN KEY (DonorID) REFERENCES Donors(DonorID)
);
drop table Donations
select * from Donations
--Blood Inventory Table
CREATE TABLE BloodInventory (
    BloodGroup NVARCHAR(5) PRIMARY KEY,
    UnitsAvailable INT DEFAULT 0 CHECK (UnitsAvailable >= 0)
);
select * from BloodInventory
--Blood Request Table
CREATE TABLE Requests (
    RequestID INT PRIMARY KEY IDENTITY,
    PatientName NVARCHAR(100) NOT NULL,
    BloodGroup NVARCHAR(5) NOT NULL,
    UnitsRequested INT CHECK (UnitsRequested > 0),
    Status NVARCHAR(20) DEFAULT 'Pending'
        CHECK (Status IN ('Pending','Approved','Rejected'))
);
select * from Requests
--             STORED PROCEDURES
--Add Donor
CREATE PROCEDURE AddDonor
    @Name NVARCHAR(100),
    @Age INT,
    @Gender NVARCHAR(10),
    @BloodGroup NVARCHAR(5),
    @Contact NVARCHAR(15)
AS
BEGIN
    INSERT INTO Donors (Name, Age, Gender, BloodGroup, Contact)
    VALUES (@Name, @Age, @Gender, @BloodGroup, @Contact);
END;
--Update Donor
CREATE PROCEDURE UpdateDonor
    @DonorID INT,
    @Name NVARCHAR(100),
    @Age INT
AS
BEGIN
    UPDATE Donors
    SET Name = @Name, Age = @Age
    WHERE DonorID = @DonorID;
END;
--Delete Donor
CREATE PROCEDURE DeleteDonor
    @DonorID INT
AS
BEGIN
    DELETE FROM Donors WHERE DonorID = @DonorID;
END;


--Approve Request
CREATE PROCEDURE Assign
    @RequestID INT

AS
BEGIN
    DECLARE @BloodGroup NVARCHAR(5), @Units INT;
    SELECT @BloodGroup = BloodGroup, @Units = UnitsRequested
    FROM Requests WHERE RequestID = @RequestID;

    IF (SELECT UnitsAvailable FROM BloodInventory WHERE BloodGroup = @BloodGroup) >= @Units
    BEGIN
        UPDATE BloodInventory
        SET UnitsAvailable = UnitsAvailable - @Units
        WHERE BloodGroup = @BloodGroup;

        UPDATE Requests
        SET Status = 'Approved'
        WHERE RequestID = @RequestID;
    END
    ELSE
    BEGIN
        UPDATE Requests
        SET Status = 'Rejected'
        WHERE RequestID = @RequestID;
    END
END;
execute Assign @RequestID=

--            FUNCTIONS
--Get Total Donors
CREATE FUNCTION GetTotalDonors()
RETURNS INT
AS
BEGIN
    DECLARE @Total INT;
    SELECT @Total = COUNT(*) FROM Donors;
    RETURN @Total;
END;


--Get Available Units by Blood Group
CREATE FUNCTION GetAvailableUnits(@BloodGroup NVARCHAR(5))
RETURNS INT
AS
BEGIN
    DECLARE @Units INT;
    SELECT @Units = UnitsAvailable
    FROM BloodInventory
    WHERE BloodGroup = @BloodGroup;
    RETURN @Units;
END;
--          TRIGGERS
--Update Inventory After Donation
CREATE TRIGGER trg_UpdateInventory
ON Donations
AFTER INSERT
AS
BEGIN
    UPDATE BloodInventory
    SET UnitsAvailable = UnitsAvailable + i.Units
    FROM BloodInventory b
    INNER JOIN inserted i ON b.BloodGroup = i.BloodGroup;
END;

/*alter TRIGGER autoassign ON Requests AFTER INSERT
AS
BEGIN
declare @newvalue varchar(20)=(Select bloodGroup from inserted)
declare @availableUnits int =(Select UnitsAvailable from BloodInventory where BloodGroup=@newvalue)
declare @ReuquestedUnits int =(select UnitsRequested from inserted)
declare @status varchar (30)
if(@ReuquestedUnits<@availableUnits)
update Requests set Status ='Approved' where 
else 
update Requests set Status ='Rejected'
End

insert into Requests (PatientName,BloodGroup,UnitsRequested)values ('Mobeen','A+',20)
insert into Requests (PatientName,BloodGroup,UnitsRequested)values ('Mudasir','O+',20)
Select UnitsAvailable from BloodInventory where BloodGroup='A+'
*/