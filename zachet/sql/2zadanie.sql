-- Вариант 15 (Такси). Задание 2: схема БД (>= 10 таблиц, PK/FK/индексы)
-- Автор: Филиппов Марк Ярославович, группа РПО-5, SQL Server

IF DB_ID(N'Taxi15_Z2_Filippov_Mark') IS NULL
    CREATE DATABASE Taxi15_Z2_Filippov_Mark;
GO
USE Taxi15_Z2_Filippov_Mark;
GO

-- 1. Клиенты
CREATE TABLE dbo.clients (
    client_id      int           NOT NULL,
    full_name      nvarchar(150) NOT NULL,
    phone          nvarchar(30)  NOT NULL,
    email          nvarchar(150) NULL,
    loyalty_points int           NOT NULL DEFAULT 0,
    created_at     datetime2     NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_clients PRIMARY KEY (client_id),
    CONSTRAINT UQ_clients_phone UNIQUE (phone),
    CONSTRAINT CK_clients_points CHECK (loyalty_points >= 0)
);

-- 2. Адреса и районы
CREATE TABLE dbo.addresses (
    address_id int           NOT NULL,
    district   nvarchar(100) NOT NULL,
    street     nvarchar(150) NOT NULL,
    house      nvarchar(30)  NOT NULL,
    CONSTRAINT PK_addresses PRIMARY KEY (address_id)
);
CREATE INDEX IX_addresses_district ON dbo.addresses(district);

-- 3. Зоны тарифов
CREATE TABLE dbo.tariff_zones (
    zone_id    int           NOT NULL,
    zone_name  nvarchar(100) NOT NULL,
    district   nvarchar(100) NOT NULL,
    night_coef decimal(5,2)  NOT NULL DEFAULT 1.00,
    CONSTRAINT PK_tariff_zones PRIMARY KEY (zone_id),
    CONSTRAINT CK_tariff_zones_night CHECK (night_coef > 0)
);

-- 4. Тарифы
CREATE TABLE dbo.tariffs (
    tariff_id    int           NOT NULL,
    name         nvarchar(100) NOT NULL,
    base_price   decimal(10,2) NOT NULL,
    price_per_km decimal(10,2) NOT NULL,
    CONSTRAINT PK_tariffs PRIMARY KEY (tariff_id),
    CONSTRAINT CK_tariffs_base CHECK (base_price >= 0),
    CONSTRAINT CK_tariffs_km   CHECK (price_per_km >= 0)
);

-- 5. Водители
CREATE TABLE dbo.drivers (
    driver_id int           NOT NULL,
    full_name nvarchar(150) NOT NULL,
    phone     nvarchar(30)  NOT NULL,
    hire_date date          NOT NULL,
    CONSTRAINT PK_drivers PRIMARY KEY (driver_id),
    CONSTRAINT UQ_drivers_phone UNIQUE (phone)
);

-- 6. Машины
CREATE TABLE dbo.cars (
    car_id       int           NOT NULL,
    model        nvarchar(100) NOT NULL,
    plate_number nvarchar(20)  NOT NULL,
    CONSTRAINT PK_cars PRIMARY KEY (car_id),
    CONSTRAINT UQ_cars_plate UNIQUE (plate_number)
);

-- 7. Закрепление машины за водителем
CREATE TABLE dbo.driver_car_assignments (
    assignment_id int       NOT NULL,
    driver_id     int       NOT NULL,
    car_id        int       NOT NULL,
    assigned_from datetime2 NOT NULL,
    assigned_to   datetime2 NULL,
    CONSTRAINT PK_driver_car_assignments PRIMARY KEY (assignment_id),
    CONSTRAINT FK_dca_driver FOREIGN KEY (driver_id) REFERENCES dbo.drivers(driver_id),
    CONSTRAINT FK_dca_car    FOREIGN KEY (car_id)    REFERENCES dbo.cars(car_id)
);
CREATE INDEX IX_dca_driver ON dbo.driver_car_assignments(driver_id);

-- 8. Смены водителей
CREATE TABLE dbo.driver_shifts (
    shift_id    int       NOT NULL,
    driver_id   int       NOT NULL,
    shift_start datetime2 NOT NULL,
    shift_end   datetime2 NULL,
    CONSTRAINT PK_driver_shifts PRIMARY KEY (shift_id),
    CONSTRAINT FK_shifts_driver FOREIGN KEY (driver_id) REFERENCES dbo.drivers(driver_id)
);
CREATE INDEX IX_shifts_driver ON dbo.driver_shifts(driver_id);

-- 9. Справочник расстояний между адресами
CREATE TABLE dbo.route_distances (
    pickup_address_id  int          NOT NULL,
    dropoff_address_id int          NOT NULL,
    distance_km        decimal(8,2) NOT NULL,
    CONSTRAINT PK_route_distances PRIMARY KEY (pickup_address_id, dropoff_address_id),
    CONSTRAINT FK_route_pickup  FOREIGN KEY (pickup_address_id)  REFERENCES dbo.addresses(address_id),
    CONSTRAINT FK_route_dropoff FOREIGN KEY (dropoff_address_id) REFERENCES dbo.addresses(address_id),
    CONSTRAINT CK_route_distance CHECK (distance_km > 0)
);

-- 10. Поездки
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
    ride_status        nvarchar(20)  NOT NULL DEFAULT N'COMPLETED',
    CONSTRAINT PK_rides PRIMARY KEY (ride_id),
    CONSTRAINT FK_rides_client  FOREIGN KEY (client_id)          REFERENCES dbo.clients(client_id),
    CONSTRAINT FK_rides_driver  FOREIGN KEY (driver_id)          REFERENCES dbo.drivers(driver_id),
    CONSTRAINT FK_rides_car     FOREIGN KEY (car_id)             REFERENCES dbo.cars(car_id),
    CONSTRAINT FK_rides_tariff  FOREIGN KEY (tariff_id)          REFERENCES dbo.tariffs(tariff_id),
    CONSTRAINT FK_rides_pickup  FOREIGN KEY (pickup_address_id)  REFERENCES dbo.addresses(address_id),
    CONSTRAINT FK_rides_dropoff FOREIGN KEY (dropoff_address_id) REFERENCES dbo.addresses(address_id),
    CONSTRAINT CK_rides_distance CHECK (distance_km > 0),
    CONSTRAINT CK_rides_price    CHECK (price >= 0)
);
CREATE INDEX IX_rides_client ON dbo.rides(client_id);
CREATE INDEX IX_rides_driver ON dbo.rides(driver_id);
CREATE INDEX IX_rides_date   ON dbo.rides(ride_date);

-- 11. Платёжные операции
CREATE TABLE dbo.payments (
    payment_id  int           NOT NULL,
    ride_id     int           NOT NULL,
    method      nvarchar(30)  NOT NULL,
    card_number nvarchar(30)  NULL,
    amount      decimal(10,2) NOT NULL,
    paid_at     datetime2     NOT NULL DEFAULT SYSDATETIME(),
    status      nvarchar(20)  NOT NULL DEFAULT N'PAID',
    CONSTRAINT PK_payments PRIMARY KEY (payment_id),
    CONSTRAINT FK_payments_ride FOREIGN KEY (ride_id) REFERENCES dbo.rides(ride_id),
    CONSTRAINT CK_payments_amount CHECK (amount >= 0)
);
CREATE INDEX IX_payments_ride ON dbo.payments(ride_id);
CREATE INDEX IX_payments_status ON dbo.payments(status, paid_at);

-- 12. Отзывы
CREATE TABLE dbo.reviews (
    review_id  int           NOT NULL,
    ride_id    int           NOT NULL,
    client_id  int           NOT NULL,
    rating     smallint      NOT NULL,
    comment    nvarchar(500) NULL,
    created_at datetime2     NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_reviews PRIMARY KEY (review_id),
    CONSTRAINT UQ_reviews_ride UNIQUE (ride_id),
    CONSTRAINT FK_reviews_ride FOREIGN KEY (ride_id) REFERENCES dbo.rides(ride_id),
    CONSTRAINT FK_reviews_client FOREIGN KEY (client_id) REFERENCES dbo.clients(client_id),
    CONSTRAINT CK_reviews_rating CHECK (rating BETWEEN 1 AND 5)
);
CREATE INDEX IX_reviews_client ON dbo.reviews(client_id);

-- 13. Жалобы
CREATE TABLE dbo.complaints (
    complaint_id int           NOT NULL,
    ride_id      int           NOT NULL,
    client_id    int           NOT NULL,
    reason       nvarchar(500) NOT NULL,
    status       nvarchar(20)  NOT NULL DEFAULT N'OPEN',
    created_at   datetime2     NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_complaints PRIMARY KEY (complaint_id),
    CONSTRAINT FK_complaints_ride FOREIGN KEY (ride_id) REFERENCES dbo.rides(ride_id),
    CONSTRAINT FK_complaints_client FOREIGN KEY (client_id) REFERENCES dbo.clients(client_id)
);
CREATE INDEX IX_complaints_ride ON dbo.complaints(ride_id);

-- 14. Бонусы / чаевые
CREATE TABLE dbo.bonuses_tips (
    bonus_id   int           NOT NULL,
    ride_id    int           NOT NULL,
    client_id  int           NOT NULL,
    driver_id  int           NOT NULL,
    bonus_type nvarchar(20)  NOT NULL,
    amount     decimal(10,2) NOT NULL,
    created_at datetime2     NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_bonuses_tips PRIMARY KEY (bonus_id),
    CONSTRAINT FK_bt_ride   FOREIGN KEY (ride_id)   REFERENCES dbo.rides(ride_id),
    CONSTRAINT FK_bt_client FOREIGN KEY (client_id) REFERENCES dbo.clients(client_id),
    CONSTRAINT FK_bt_driver FOREIGN KEY (driver_id) REFERENCES dbo.drivers(driver_id),
    CONSTRAINT CK_bt_amount CHECK (amount >= 0)
);
CREATE INDEX IX_bt_driver ON dbo.bonuses_tips(driver_id);

-- 15. Штрафы
CREATE TABLE dbo.fines (
    fine_id   int           NOT NULL,
    driver_id int           NOT NULL,
    ride_id   int           NULL,
    reason    nvarchar(500) NOT NULL,
    amount    decimal(10,2) NOT NULL,
    fined_at  datetime2     NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_fines PRIMARY KEY (fine_id),
    CONSTRAINT FK_fines_driver FOREIGN KEY (driver_id) REFERENCES dbo.drivers(driver_id),
    CONSTRAINT FK_fines_ride   FOREIGN KEY (ride_id)   REFERENCES dbo.rides(ride_id),
    CONSTRAINT CK_fines_amount CHECK (amount >= 0)
);
CREATE INDEX IX_fines_driver ON dbo.fines(driver_id);
GO