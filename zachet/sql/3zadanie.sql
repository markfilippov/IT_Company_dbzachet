-- Вариант 15 (Такси). Задание 3: триггер, VIEW с маскировкой, отчёт
-- Автор: Филиппов Марк Ярославович, группа РПО-5, SQL Server

USE Taxi15_Z2_Filippov_Mark;
GO

IF OBJECT_ID(N'dbo.price_audit', N'U') IS NOT NULL
    DROP TABLE dbo.price_audit;
GO

CREATE TABLE dbo.price_audit (
    audit_id      int           NOT NULL IDENTITY(1,1),
    ride_id       int           NOT NULL,
    old_price     decimal(10,2) NULL,
    new_price     decimal(10,2) NOT NULL,
    night_coef    decimal(5,2)  NOT NULL,
    calculated_at datetime2     NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_price_audit PRIMARY KEY (audit_id),
    CONSTRAINT FK_price_audit_ride FOREIGN KEY (ride_id) REFERENCES dbo.rides(ride_id)
);
GO

CREATE OR ALTER TRIGGER dbo.trg_calc_ride_price
ON dbo.rides
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF TRIGGER_NESTLEVEL() > 1
        RETURN;

    DECLARE @calc TABLE (
        ride_id    int           NOT NULL PRIMARY KEY,
        calc_price decimal(10,2) NOT NULL,
        used_coef  decimal(5,2)  NOT NULL
    );

    INSERT INTO @calc (ride_id, calc_price, used_coef)
    SELECT
        i.ride_id,
        CAST(
            (t.base_price + i.distance_km * t.price_per_km)
            * CASE
                WHEN DATEPART(HOUR, i.ride_date) >= 22
                  OR DATEPART(HOUR, i.ride_date) < 6
                THEN ISNULL(tz.night_coef, 1.00)
                ELSE 1.00
              END
            AS decimal(10,2)
        ),
        CASE
            WHEN DATEPART(HOUR, i.ride_date) >= 22
              OR DATEPART(HOUR, i.ride_date) < 6
            THEN ISNULL(tz.night_coef, 1.00)
            ELSE 1.00
        END
    FROM inserted i
    INNER JOIN dbo.tariffs t ON t.tariff_id = i.tariff_id
    LEFT JOIN dbo.addresses a ON a.address_id = i.pickup_address_id
    LEFT JOIN dbo.tariff_zones tz ON tz.district = a.district
    WHERE i.ride_status = N'COMPLETED';

    UPDATE r
    SET r.price = c.calc_price
    FROM dbo.rides r
    INNER JOIN @calc c ON c.ride_id = r.ride_id;

    INSERT INTO dbo.price_audit (ride_id, old_price, new_price, night_coef)
    SELECT
        c.ride_id,
        d.price,
        c.calc_price,
        c.used_coef
    FROM @calc c
    LEFT JOIN deleted d ON d.ride_id = c.ride_id
    WHERE d.price IS NULL OR d.price <> c.calc_price;

    SET NOCOUNT OFF;
END;
GO

CREATE OR ALTER VIEW dbo.v_dispatcher_payments AS
SELECT
    p.payment_id,
    p.ride_id,
    p.method,
    CASE
        WHEN p.card_number IS NULL THEN NULL
        WHEN LEN(p.card_number) >= 4
        THEN N'**** **** **** ' + RIGHT(p.card_number, 4)
        ELSE N'****'
    END AS masked_card,
    p.amount,
    p.paid_at,
    p.status
FROM dbo.payments p;
GO

CREATE OR ALTER VIEW dbo.v_revenue_by_driver_zone AS
SELECT
    d.driver_id,
    d.full_name AS driver_name,
    a.district AS pickup_zone,
    COUNT(r.ride_id) AS rides_count,
    SUM(r.price) AS total_revenue,
    CAST(AVG(r.price) AS decimal(10,2)) AS avg_ride_price
FROM dbo.rides r
INNER JOIN dbo.drivers d ON d.driver_id = r.driver_id
INNER JOIN dbo.addresses a ON a.address_id = r.pickup_address_id
WHERE r.ride_status = N'COMPLETED'
GROUP BY d.driver_id, d.full_name, a.district;
GO

CREATE OR ALTER VIEW dbo.v_rides_full AS
SELECT
    r.ride_id,
    c.full_name AS client_name,
    d.full_name AS driver_name,
    car.model AS car_model,
    car.plate_number,
    t.name AS tariff_name,
    pa.district AS pickup_district,
    pa.street + N', ' + pa.house AS pickup_address,
    da.district AS dropoff_district,
    da.street + N', ' + da.house AS dropoff_address,
    r.distance_km,
    r.price,
    r.ride_date,
    r.ride_status
FROM dbo.rides r
INNER JOIN dbo.clients c ON c.client_id = r.client_id
INNER JOIN dbo.drivers d ON d.driver_id = r.driver_id
INNER JOIN dbo.cars car ON car.car_id = r.car_id
INNER JOIN dbo.tariffs t ON t.tariff_id = r.tariff_id
INNER JOIN dbo.addresses pa ON pa.address_id = r.pickup_address_id
INNER JOIN dbo.addresses da ON da.address_id = r.dropoff_address_id;
GO