Вариант 15 — Такси (SQL Server)

Автор: Филиппов Марк Ярославович  
Группа: РПО-5  
СУБД: Microsoft SQL Server (SQL Server Management Studio / SQL Express 17.0)  
Вариант: 15 — «Такси»

 Обоснование выбора СУБД
SQL Server выбран, так как в учебном курсе и на парах используется именно он (T-SQL, SSMS). В проекте задействованы:
- явные именованные ограничения (`PK_`, `FK_`, `CK_`, `UQ_`);
- триггеры `AFTER INSERT, UPDATE` с `inserted`/`deleted`;
- filtered index (`WHERE ride_status = 'COMPLETED'`);
- представления с маскированием (`**** **** **** 1234`).

 Структура репозитория

- `README.md` — описание проекта и структура
- `docs/assumptions.md` — допущения разработчика
- `docs/normalization.md` — нормализация 1НФ → 2НФ → 3НФ → BCNF
- `docs/migration_diff.md` — diff «было → стало» (Задание 4)
- `docs/erd.puml` — ERD в PlantUML
- `sql/variant15_zadanie1.sql` — нормализованная схема (BCNF)
- `sql/variant15_zadanie2.sql` — схема из 15 таблиц с PK/FK/индексами
- `sql/variant15_zadanie3.sql` — триггер, VIEW с маскировкой, отчёт
- `sql/variant15_zadanie4.sql` — миграция под пиковую нагрузку
- `sql/variant15_test_data.sql` — тестовые данные и проверка

 Быстрый запуск
1. Открыть SSMS, подключиться к `(local)\SQLEXPRESS`.
2. Выполнить `sql/variant15_zadanie1.sql` (база `Taxi15_Filippov_Mark`).
3. Выполнить `sql/variant15_zadanie2.sql` (база `Taxi15_Z2_Filippov_Mark`).
4. Выполнить `sql/variant15_zadanie3.sql`.
5. Выполнить `sql/variant15_test_data.sql`.
6. Выполнить `sql/variant15_zadanie4.sql` и тест миграции.

 Реализованные механики (все 3 из 3)
1. Триггер: `trg_calc_ride_price` — расчёт цены по тарифу + ночной коэффициент, аудит в `price_audit`.
2. Приватность / VIEW с маскированием:** `v_dispatcher_payments` — диспетчер видит `**** **** **** 1234`.
3. Отчёт: `v_revenue_by_driver_zone` — выручка по водителям и зонам; `v_avg_pickup_time_by_district` — среднее время подачи по районам.

 Результаты проверки
- Ночная поездка (23:15, Центральный, коэф 1.5): `price = 618.75`.
- Дневная поездка (14:30): `price = 430.00`.
- Аудит: `new_price` = 618.75 / 430.00, `night_coef` = 1.50 / 1.00.
- Маска карты: `**** **** **** 1234`.
- Среднее время подачи: Северный — 8.00 мин, Центральный — 10.00 мин.
