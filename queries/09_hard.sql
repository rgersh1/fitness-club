-- =========================================================
-- Запрос 09 · СЛОЖНЫЙ
-- =========================================================
-- Формулировка:
--   Найти клиентов, которые записывались на групповые занятия
--   в ноябре 2026 года (не отменяя запись), но ни разу
--   не записывались в декабре 2026 года.
--
-- Таблицы: class_booking, client
-- Операции: CTE, NOT IN (или EXCEPT), фильтрация по статусу
-- Ожидаемый результат: 5 строк — клиенты 1, 2, 3, 5, 6.
--   Клиент 4 не попадает, так как его запись в ноябре отменена.
--   Клиенты 7-10 не попадают, так как записывались в декабре.
-- =========================================================

with nov_clients as (
    select distinct client_id
    from class_booking
    where booked_at >= timestamptz '2026-11-01'
      and booked_at <  timestamptz '2026-12-01'
      and status <> 'cancelled'
),
dec_clients as (
    select distinct client_id
    from class_booking
    where booked_at >= timestamptz '2026-12-01'
      and booked_at <  timestamptz '2027-01-01'
      and status <> 'cancelled'
)
select c.client_id,
       c.last_name,
       c.first_name,
       c.phone
from nov_clients as n
join client as c using (client_id)
where n.client_id not in (select client_id from dec_clients)
order by c.last_name, c.client_id;