-- Вариант 15 (Такси). Тестовые данные для проверки Задания 3 и 4
-- Автор: Филиппов Марк Ярославович, группа РПО-5, SQL Server

USE Taxi15_Z2_Filippov_Mark;
GO

DELETE FROM dbo.price_audit;
DELETE FROM dbo.payments;
DELETE FROM dbo.reviews;
DELETE FROM dbo.complaints;
DELETE FROM dbo.bonuses_tips;
DELETE FROM dbo.fines;
DELETE FROM dbo.rides;
DELETE FROM dbo.driver_car_assignments;
DELETE FROM dbo.driver_shifts;
DELETE FROM dbo.route_distances;
DELETE FROM dbo.tariff_zones;
DELETE FROM dbo.addresses;
DELETE FROM dbo.tariffs;
DELETE FROM dbo.cars;
DELETE FROM dbo.drivers;
DELETE FROM dbo.clients;
GO

INSERT INTO dbo.clients (client_id, full_name, phone, email, loyalty_points)
VALUES (1, N'Иванов Иван', N'+79001112233', N'ivanov@mail.ru', 0),
       (2, N'Смирнова Анна', N'+79004445566', NULL, 0);

INSERT INTO dbo.drivers (driver_id, full_name, phone, hire_date)
VALUES (1, N'Петров Пётр', N'+79002223344', '2024-01-15'),
       (2, N'Сидоров Олег', N'+79003334455', '2024-06-01');

INSERT INTO dbo.cars (car_id, model, plate_number)
VALUES (1, N'Kia Rio', N'А123ВС'),
       (2, N'Hyundai Solaris', N'В456ДЕ');

INSERT INTO dbo.tariffs (tariff_id, name, base_price, price_per_km)
VALUES (1, N'Эконом', 100.00, 25.00),
       (2, N'Комфорт', 150.00, 35.00);

INSERT INTO dbo.addresses (address_id, district, street, house)
VALUES (1, N'Центральный', N'ул. Ленина', N'10'),
       (2, N'Северный', N'ул. Мира', N'5'),
       (3, N'Центральный', N'ул. Гагарина', N'7');

INSERT INTO dbo.tariff_zones (zone_id, zone_name, district, night_coef)
VALUES (1, N'Центр', N'Центральный', 1.50),
       (2, N'Север', N'Северный', 1.30);
GO

INSERT INTO dbo.rides (
    ride_id, client_id, driver_id, car_id, tariff_id,
    pickup_address_id, dropoff_address_id,
    distance_km, price, ride_date, ride_status
)
VALUES
    (1, 1, 1, 1, 1, 1, 2, 12.50, 0, '2026-03-10 23:15', N'COMPLETED'),
    (2, 2, 2, 2, 2, 2, 3,  8.00, 0, '2026-03-11 14:30', N'COMPLETED');
GO

INSERT INTO dbo.payments (payment_id, ride_id, method, card_number, amount, status)
VALUES
    (1, 1, N'CARD', N'4276123456781234', 100.00, N'PAID'),
    (2, 2, N'CASH', NULL, 100.00, N'PAID');
GO

-- Проверка Задания 3
SELECT * FROM dbo.v_rides_full;
SELECT * FROM dbo.price_audit;
SELECT * FROM dbo.v_dispatcher_payments;
SELECT * FROM dbo.v_revenue_by_driver_zone;
GO

-- Проверка Задания 4 (заполняем времена подачи)
UPDATE dbo.rides
SET dispatched_at = DATEADD(MINUTE, -15, ride_date),
    arrived_at    = DATEADD(MINUTE, -5, ride_date),
    completed_at  = ride_date
WHERE ride_id = 1;

UPDATE dbo.rides
SET dispatched_at = DATEADD(MINUTE, -10, ride_date),
    arrived_at    = DATEADD(MINUTE, -2, ride_date),
    completed_at  = ride_date
WHERE ride_id = 2;

SELECT * FROM dbo.v_avg_pickup_time_by_district;
GO