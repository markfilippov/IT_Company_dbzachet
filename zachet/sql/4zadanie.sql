-- Вариант 15 (Такси). Задание 4: миграция под пиковую нагрузку
-- Автор: Филиппов Марк Ярославович, группа РПО-5, SQL Server

USE Taxi15_Z2_Filippov_Mark;
GO

IF COL_LENGTH(N'dbo.rides', N'dispatched_at') IS NULL
    ALTER TABLE dbo.rides ADD dispatched_at datetime2 NULL;

IF COL_LENGTH(N'dbo.rides', N'arrived_at') IS NULL
    ALTER TABLE dbo.rides ADD arrived_at datetime2 NULL;

IF COL_LENGTH(N'dbo.rides', N'completed_at') IS NULL
    ALTER TABLE dbo.rides ADD completed_at datetime2 NULL;

IF COL_LENGTH(N'dbo.rides', N'updated_at') IS NULL
    ALTER TABLE dbo.rides ADD updated_at datetime2 NOT NULL
        CONSTRAINT DF_rides_updated_at DEFAULT SYSDATETIME();
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_rides_pickup_dispatched'
      AND object_id = OBJECT_ID(N'dbo.rides')
)
    CREATE INDEX IX_rides_pickup_dispatched
        ON dbo.rides(pickup_address_id, dispatched_at);

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_rides_completed'
      AND object_id = OBJECT_ID(N'dbo.rides')
)
    CREATE INDEX IX_rides_completed
        ON dbo.rides(ride_id, driver_id, pickup_address_id)
        WHERE ride_status = N'COMPLETED';

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_payments_status_paid_at'
      AND object_id = OBJECT_ID(N'dbo.payments')
)
    CREATE INDEX IX_payments_status_paid_at
        ON dbo.payments(status, paid_at DESC);

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_rides_ride_date'
      AND object_id = OBJECT_ID(N'dbo.rides')
)
    CREATE INDEX IX_rides_ride_date
        ON dbo.rides(ride_date DESC);
GO

CREATE OR ALTER VIEW dbo.v_avg_pickup_time_by_district AS
SELECT
    a.district,
    COUNT(r.ride_id) AS rides_count,
    CAST(
        AVG(DATEDIFF(SECOND, r.dispatched_at, r.arrived_at)) / 60.0
        AS decimal(10,2)
    ) AS avg_pickup_minutes
FROM dbo.rides r
INNER JOIN dbo.addresses a ON a.address_id = r.pickup_address_id
WHERE r.dispatched_at IS NOT NULL
  AND r.arrived_at IS NOT NULL
GROUP BY a.district;
GO