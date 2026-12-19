-- =========================================================
-- Тема: Информационная система фитнес-клуба
-- PostgreSQL 17, кодировка UTF-8
-- =========================================================

create extension if not exists btree_gist;

-- 1. Клиент (главная)
create table client (
    client_id    bigint generated always as identity primary key,
    last_name    text        not null,
    first_name   text        not null,
    phone        text        not null,
    email        text,
    birth_date   date,
    city         text        not null,
    joined_at    date        not null default current_date,
    constraint uq_client_phone unique (phone),
    constraint uq_client_email unique (email),
    constraint ck_client_email  check (email is null or email ~ '^[^@]+@[^@]+\.[^@]+$'),
    constraint ck_client_phone  check (phone ~ '^\+?[0-9\s\-]{7,20}$'),
    constraint ck_client_birth  check (birth_date is null or birth_date <= current_date)
);

-- 2. Тренер (главная)
create table trainer (
    trainer_id      bigint generated always as identity primary key,
    last_name       text        not null,
    first_name      text        not null,
    specialization  text        not null,
    hire_date       date        not null default current_date,
    is_active       boolean     not null default true,
    hourly_rate     numeric(12, 2) not null,
    constraint ck_trainer_rate    check (hourly_rate >= 0),
    constraint ck_trainer_spec    check (specialization in
        ('yoga', 'pilates', 'crossfit', 'zumba', 'stretching', 'boxing', 'spinning'))
);

-- 3. Абонемент клиента (m:1 → client)
create table membership (
    membership_id   bigint generated always as identity primary key,
    client_id       bigint      not null,
    plan_type       text        not null,
    starts_at       date        not null,
    ends_at         date        not null,
    price           numeric(12, 2) not null,
    is_paid         boolean     not null default false,
    constraint ck_membership_plan   check (plan_type in ('month', 'quarter', 'year', 'visit_10')),
    constraint ck_membership_period check (ends_at > starts_at),
    constraint ck_membership_price  check (price >= 0),
    constraint fk_membership_client
        foreign key (client_id) references client (client_id)
        on delete restrict on update cascade
);

-- 4. Групповое занятие (m:1 → trainer)
create table group_class (
    class_id        bigint generated always as identity primary key,
    trainer_id      bigint      not null,
    title           text        not null,
    category        text        not null,
    starts_at       timestamptz not null,
    ends_at         timestamptz not null,
    room            text        not null,
    capacity        smallint    not null,
    constraint ck_class_time   check (ends_at > starts_at),
    constraint ck_class_cap    check (capacity > 0),
    constraint ck_class_cat    check (category in
        ('yoga', 'pilates', 'crossfit', 'zumba', 'stretching', 'boxing', 'spinning')),
    constraint fk_class_trainer
        foreign key (trainer_id) references trainer (trainer_id)
        on delete restrict on update cascade
);

-- 5. Запись клиента на занятие (связка m:n)
--    + EXCLUDE запрещает одному клиенту быть на двух занятиях одновременно
create table class_booking (
    booking_id      bigint generated always as identity primary key,
    client_id       bigint      not null,
    class_id        bigint      not null,
    booked_at       timestamptz not null default now(),
    status          text        not null default 'confirmed',
    period          tstzrange   not null,   -- заполняется триггером или при INSERT
    constraint ck_booking_status check (status in ('confirmed', 'cancelled', 'attended')),
    constraint ck_booking_period check (not isempty(period)
                                        and lower_inc(period)
                                        and not upper_inc(period)),
    constraint fk_booking_client
        foreign key (client_id) references client (client_id)
        on delete restrict on update cascade,
    constraint fk_booking_class
        foreign key (class_id) references group_class (class_id)
        on delete restrict on update cascade,
    -- Запрет пересечений: один клиент — одно занятие в момент времени
    constraint ex_booking_no_overlap
        exclude using gist (client_id with =, period with &&)
);

-- =========================================================
-- Индексы (на каждый FK + под типовые запросы)
-- =========================================================
create index ix_membership_client_id   on membership (client_id);
create index ix_group_class_trainer_id on group_class (trainer_id);
create index ix_group_class_starts_at  on group_class (starts_at);
create index ix_class_booking_client   on class_booking (client_id);
create index ix_class_booking_class    on class_booking (class_id);
create index ix_client_city            on client (city);
create index ix_trainer_spec_active    on trainer (specialization) where is_active;