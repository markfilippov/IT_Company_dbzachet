-- Вариант 15 (Такси). Задание 1: нормализованная схема (BCNF)
-- Автор: Филиппов Марк Ярославович, группа РПО-5, SQL Server

IF DB_ID(N'Taxi15_Filippov_Mark') IS NULL
    CREATE DATABASE Taxi15_Filippov_Mark;
GO
USE Taxi15_Filippov_Mark;
GO

CREATE TABLE dbo.clients (
    client_id   int           NOT NULL,
    full_name   nvarchar(150) NOT NULL,
    phone       nvarchar(30)  NOT NULL,
    CONSTRAINT PK_clients PRIMARY KEY (client_id),
    CONSTRAINT UQ_clients_phone UNIQUE (phone)
);

CREATE TABLE dbo.addresses (
    address_id int           NOT NULL,
    district   nvarchar(100) NOT NULL,
    street     nvarchar(150) NOT NULL,
    house      nvarchar(30)  NOT NULL,
    CONSTRAINT PK_addresses PRIMARY KEY (address_id)
);

CREATE TABLE dbo.drivers (
    driver_id int           NOT NULL,
    full_name nvarchar(150) NOT NULL,
    phone     nvarchar(30)  NOT NULL,
    CONSTRAINT PK_drivers PRIMARY KEY (driver_id),
    CONSTRAINT UQ_drivers_phone UNIQUE (phone)
);

CREATE TABLE dbo.cars (
    car_id       int           NOT NULL,
    model        nvarchar(100) NOT NULL,
    plate_number nvarchar(20)  NOT NULL,
    CONSTRAINT PK_cars PRIMARY KEY (car_id),
    CONSTRAINT UQ_cars_plate UNIQUE (plate_number)
);

CREATE TABLE dbo.tariffs (
    tariff_id    int           NOT NULL,
    name         nvarchar(100) NOT NULL,
    base_price   decimal(10,2) NOT NULL,
    price_per_km decimal(10,2) NOT NULL,
    CONSTRAINT PK_tariffs PRIMARY KEY (tariff_id),
    CONSTRAINT CK_tariffs_base CHECK (base_price >= 0),
    CONSTRAINT CK_tariffs_km   CHECK (price_per_km >= 0)
);

CREATE TABLE dbo.route_distances (
    pickup_address_id  int          NOT NULL,
    dropoff_address_id int          NOT NULL,
    distance_km        decimal(8,2) NOT NULL,
    CONSTRAINT PK_route_distances PRIMARY KEY (pickup_address_id, dropoff_address_id),
    CONSTRAINT FK_route_pickup  FOREIGN KEY (pickup_address_id)  REFERENCES dbo.addresses (address_id),
    CONSTRAINT FK_route_dropoff FOREIGN KEY (dropoff_address_id) REFERENCES dbo.addresses (address_id),
    CONSTRAINT CK_route_distance CHECK (distance_km > 0)
);

CREATE TABLE dbo.rides (
    ride_id            int           NOT NULL,
    client_id          int           NOT NULL,
    driver_id          int           NOT NULL,
    car_id             int           NOT NULL,
    tariff_id          int           NOT NULL,
    pickup_address_id  int           NOT NULL,
    dropoff_address_id int           NOT NULL,
    distance_km        decimal(8,2)  NOT NULL,
    price              decimal(10,2) NOT NULL,
    ride_date          datetime2     NOT NULL,
    CONSTRAINT PK_rides PRIMARY KEY (ride_id),
    CONSTRAINT FK_rides_client  FOREIGN KEY (client_id)          REFERENCES dbo.clients (client_id),
    CONSTRAINT FK_rides_driver  FOREIGN KEY (driver_id)          REFERENCES dbo.drivers (driver_id),
    CONSTRAINT FK_rides_car     FOREIGN KEY (car_id)             REFERENCES dbo.cars (car_id),
    CONSTRAINT FK_rides_tariff  FOREIGN KEY (tariff_id)          REFERENCES dbo.tariffs (tariff_id),
    CONSTRAINT FK_rides_pickup  FOREIGN KEY (pickup_address_id)  REFERENCES dbo.addresses (address_id),
    CONSTRAINT FK_rides_dropoff FOREIGN KEY (dropoff_address_id) REFERENCES dbo.addresses (address_id),
    CONSTRAINT CK_rides_distance CHECK (distance_km > 0),
    CONSTRAINT CK_rides_price    CHECK (price >= 0)
);
GO