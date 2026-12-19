-- =========================================================
-- Запрос 07 · СРЕДНИЙ
-- =========================================================
-- Формулировка:
--   Найти клиентов, у которых на 15 декабря 2026 года есть
--   активный оплаченный абонемент, но они ни разу не записались
--   ни на одно групповое занятие.
--
-- Таблицы: client, membership, class_booking
-- Операции: JOIN, LEFT JOIN, IS NULL, GROUP BY
-- Ожидаемый результат: 3 строки — клиенты 11 (Morozova),
--   13 (Romanova), 14 (Egorov).
-- =========================================================

select c.client_id,
       c.last_name,
       c.first_name,
       c.phone
from client as c
join membership as m using (client_id)
left join class_booking as cb using (client_id)
where m.starts_at <= date '2026-12-15'
  and m.ends_at   >= date '2026-12-15'
  and m.is_paid
  and cb.booking_id is null
group by c.client_id, c.last_name, c.first_name, c.phone
order by c.last_name, c.client_id;