-- =========================================================
-- Запрос 10 · СЛОЖНЫЙ
-- =========================================================
-- Формулировка:
--   Показать помесячную статистику продаж абонементов
--   за последние 6 месяцев (июль–декабрь 2026) и накопительную
--   выручку клуба по месяцам.
--
-- Таблицы: membership
-- Операции: CTE, date_trunc, GROUP BY, оконная SUM()
--           с явным указанием окна строк
-- Ожидаемый результат: 6 строк (июль, август, сентябрь,
--   октябрь, ноябрь, декабрь), накопительный итог растёт.
-- =========================================================

with monthly as (
    select date_trunc('month', m.starts_at)::date as month,
           count(*)            as memberships_sold,
           sum(m.price)        as revenue
    from membership as m
    where m.is_paid
      and m.starts_at >= (date_trunc('month', current_date) - interval '5 month')
    group by date_trunc('month', m.starts_at)
)
select month,
       memberships_sold,
       revenue,
       sum(revenue) over (order by month
                          rows between unbounded preceding and current row)
           as cumulative_revenue
from monthly
order by month;