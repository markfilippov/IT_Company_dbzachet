Вариант 15 — Такси (SQL Server)

Автор: Филиппов Марк Ярославович  
Группа: РПО-5  
СУБД: Microsoft SQL Server (SQL Server Management Studio / SQL Express 17.0)  
Вариант: 15 — «Такси»

 Обоснование выбора СУБД
SQL Server выбран, так как я работал только на нем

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

 Результаты проверки
- Ночная поездка (23:15, Центральный, коэф 1.5): `price = 618.75`.
- Дневная поездка (14:30): `price = 430.00`.
- Аудит: `new_price` = 618.75 / 430.00, `night_coef` = 1.50 / 1.00.
- Маска карты: `**** **** **** 1234`.
- Среднее время подачи: Северный — 8.00 мин, Центральный — 10.00 мин.
