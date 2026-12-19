```mermaid
erDiagram
    client {
        bigint client_id PK
        text last_name
        text first_name
        text phone UQ
        text email UQ
        date birth_date
        text city
        date joined_at
    }
    trainer {
        bigint trainer_id PK
        text last_name
        text first_name
        text specialization
        date hire_date
        boolean is_active
        numeric hourly_rate
    }
    membership {
        bigint membership_id PK
        bigint client_id FK
        text plan_type
        date starts_at
        date ends_at
        numeric price
        boolean is_paid
    }
    group_class {
        bigint class_id PK
        bigint trainer_id FK
        text title
        text category
        timestamptz starts_at
        timestamptz ends_at
        text room
        smallint capacity
    }
    class_booking {
        bigint booking_id PK
        bigint client_id FK
        bigint class_id FK
        timestamptz booked_at
        text status
        tstzrange period
    }
    client ||--o{ membership : "имеет абонементы"
    client ||--o{ class_booking : "записан на занятия"
    trainer ||--o{ group_class : "ведёт занятия"
    group_class ||--o{ class_booking : "включает записи"
```