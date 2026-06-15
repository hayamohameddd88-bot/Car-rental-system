-- =====================================================================
-- RentCar database schema (Microsoft SQL Server)
-- Run this once. Creates RentCarDB and only the tables/columns the
-- frontend actually uses.
-- =====================================================================

IF DB_ID('RentCarDB') IS NULL
    CREATE DATABASE RentCarDB;
GO

USE RentCarDB;
GO

-- ---------------------------------------------------------------------
-- Customer  (register.html / login)
-- ---------------------------------------------------------------------
IF OBJECT_ID('dbo.Customer', 'U') IS NULL
CREATE TABLE Customer (
    CustomerID    INT IDENTITY(1,1) PRIMARY KEY,
    Name          NVARCHAR(255)  NOT NULL,
    Email         NVARCHAR(255)  NOT NULL UNIQUE,
    PhoneNumber   NVARCHAR(50)   NULL,
    PasswordHash  NVARCHAR(255)  NOT NULL,
    Role          NVARCHAR(50)   NOT NULL DEFAULT 'customer',
    CreatedAt     DATETIME2      NOT NULL DEFAULT GETDATE()
);
GO

-- ---------------------------------------------------------------------
-- Dealership  (carpage.html GET /api/dealerships)
-- ---------------------------------------------------------------------
IF OBJECT_ID('dbo.Dealership', 'U') IS NULL
CREATE TABLE Dealership (
    DealershipID  INT IDENTITY(1000,1) PRIMARY KEY,
    Name          NVARCHAR(255) NOT NULL,
    Location      NVARCHAR(255) NOT NULL,
    Phone         NVARCHAR(50)  NULL
);
GO

-- ---------------------------------------------------------------------
-- Car  (carpage.html GET /api/cars, booking.html GET /api/cars/:id)
-- ---------------------------------------------------------------------
IF OBJECT_ID('dbo.Car', 'U') IS NULL
CREATE TABLE Car (
    CarID          INT IDENTITY(2000,1) PRIMARY KEY,
    DealershipID   INT NOT NULL,
    Brand          NVARCHAR(100) NOT NULL,
    Model          NVARCHAR(100) NOT NULL,
    Year           INT NOT NULL,
    PricePerDay    DECIMAL(10,2) NOT NULL,
    PricePerMonth  DECIMAL(10,2) NULL,
    Status         NVARCHAR(50)  NOT NULL DEFAULT 'Available',
    ImageURL       NVARCHAR(500) NULL,
    CONSTRAINT FK_Car_Dealership FOREIGN KEY (DealershipID)
        REFERENCES Dealership(DealershipID)
);
GO

-- ---------------------------------------------------------------------
-- Driver  (one row per booking, from booking.html driver fields)
-- ---------------------------------------------------------------------
IF OBJECT_ID('dbo.Driver', 'U') IS NULL
CREATE TABLE Driver (
    DriverID       INT IDENTITY(1,1) PRIMARY KEY,
    FirstName      NVARCHAR(100) NOT NULL,
    LastName       NVARCHAR(100) NOT NULL,
    LicenseNumber  NVARCHAR(100) NOT NULL
);
GO

-- ---------------------------------------------------------------------
-- Delivery  (only when booking.html selects "Home Delivery")
-- ---------------------------------------------------------------------
IF OBJECT_ID('dbo.Delivery', 'U') IS NULL
CREATE TABLE Delivery (
    DeliveryID    INT IDENTITY(1,1) PRIMARY KEY,
    Address       NVARCHAR(500) NOT NULL,
    DeliveryDate  DATE          NOT NULL,
    Status        NVARCHAR(50)  NOT NULL DEFAULT 'pending'
);
GO

-- ---------------------------------------------------------------------
-- Rental  (the booking record created by POST /api/bookings)
-- ---------------------------------------------------------------------
IF OBJECT_ID('dbo.Rental', 'U') IS NULL
CREATE TABLE Rental (
    RentalID          INT IDENTITY(1,1) PRIMARY KEY,
    CarID             INT NOT NULL,
    CustomerID        INT NOT NULL,
    DriverID          INT NOT NULL,
    DeliveryID        INT NULL,
    StartDate         DATE NOT NULL,
    EndDate           DATE NOT NULL,
    TotalPrice        DECIMAL(10,2) NOT NULL,
    Status            NVARCHAR(50) NOT NULL DEFAULT 'confirmed',
    BookingReference  NVARCHAR(50) NOT NULL UNIQUE,
    CreatedAt         DATETIME2    NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Rental_Car      FOREIGN KEY (CarID)      REFERENCES Car(CarID),
    CONSTRAINT FK_Rental_Customer FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    CONSTRAINT FK_Rental_Driver   FOREIGN KEY (DriverID)   REFERENCES Driver(DriverID),
    CONSTRAINT FK_Rental_Delivery FOREIGN KEY (DeliveryID) REFERENCES Delivery(DeliveryID)
);
GO

-- ---------------------------------------------------------------------
-- Payment  (1 row created per booking)
-- ---------------------------------------------------------------------
IF OBJECT_ID('dbo.Payment', 'U') IS NULL
CREATE TABLE Payment (
    PaymentID      INT IDENTITY(1,1) PRIMARY KEY,
    RentalID       INT NOT NULL,
    Amount         DECIMAL(10,2) NOT NULL,
    PaymentMethod  NVARCHAR(50)  NOT NULL,
    Status         NVARCHAR(50)  NOT NULL DEFAULT 'pending',
    PaymentDate    DATETIME2     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Payment_Rental FOREIGN KEY (RentalID)
        REFERENCES Rental(RentalID) ON DELETE CASCADE
);
GO

PRINT 'RentCar schema created successfully.';
