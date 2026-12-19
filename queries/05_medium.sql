-- =========================================================
-- Запрос 05 · СРЕДНИЙ
-- =========================================================
-- Формулировка:
--   Для каждого группового занятия показать количество
--   подтверждённых и посещённых записей (без отменённых),
--   вместимость зала и фамилию тренера. Занятия без записей
--   тоже должны попасть в результат (с нулём).
--
-- Таблицы: group_class, trainer, class_booking
-- Операции: JOIN, LEFT JOIN, GROUP BY, COUNT
-- Ожидаемый результат: 10 строк (все занятия).
--   Занятие 3 (PilatesBasic) — 0 записей (единственная отменена).
--   Занятие 10 (CrossfitStrength) — 0 записей.
-- =========================================================

select gc.class_id,
       gc.title,
       gc.starts_at,
       t.last_name                  as trainer,
       count(cb.booking_id)         as booked_count,
       gc.capacity
from group_class as gc
join trainer as t using (trainer_id)
left join class_booking as cb
       on cb.class_id = gc.class_id
      and cb.status <> 'cancelled'
group by gc.class_id, gc.title, gc.starts_at, t.last_name, gc.capacity
order by gc.starts_at, gc.class_id;