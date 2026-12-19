-- =========================================================
-- Запрос 08 · СЛОЖНЫЙ
-- =========================================================
-- Формулировка:
--   Построить рейтинг активных тренеров по количеству
--   проведённых групповых занятий внутри каждой специализации.
--   Тренеры с одинаковым результатом получают одинаковое место.
--
-- Таблицы: trainer, group_class
-- Операции: CTE, LEFT JOIN, GROUP BY, оконная RANK()
--           с PARTITION BY
-- Ожидаемый результат: 12 строк (все активные тренеры).
--   В yoga: Ivanova — 2 занятия (место 1), Petrova — 1 (место 2).
--   В crossfit: Popov и Volkov — по 1 занятию (оба место 1).
-- =========================================================

with trainer_load as (
    select t.trainer_id,
           t.last_name,
           t.specialization,
           count(gc.class_id) as classes_count
    from trainer as t
    left join group_class as gc using (trainer_id)
    where t.is_active
    group by t.trainer_id, t.last_name, t.specialization
)
select specialization,
       last_name,
       classes_count,
       rank() over (partition by specialization
                    order by classes_count desc) as place_in_spec
from trainer_load
order by specialization, place_in_spec, last_name;