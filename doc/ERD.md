# mybookcollection database schema

Mybookcollection tracks **ownership by edition** and **reading progress by work**. A reader who owns a paperback and a hardcover of the same novel has two collection entries and can track both with one reading record. A borrowed book can have a reading record without a collection entry.

```mermaid
erDiagram
    person ||--o{ work_person : "has credits"
    work_person }o--|| work : "refers to"
    subject ||--o{ work_subject : "assigned via"
    work_subject }o--|| work : classifies
    series |o..o{ work : groups
    work ||..o{ edition : "published as"
    edition_format ||..o{ edition : classifies
    work ||--o{ edition_contains : "appears in"
    edition_contains }o--|| edition : "part of"
    edition ||--o{ user_owned : "recorded in"
    user_owned }o--|| users : "owned by"
    work ||--o{ user_read : "tracked in"
    user_read }o--|| users : "updated by"
    users ||..o{ sessionsV1 : starts

    person {
        SERIAL id PK
        TEXT first_name
        TEXT last_name
        TEXT normalized_name UK
    }

    work_person {
        INTEGER work_id PK, FK
        INTEGER person_id PK, FK
        TEXT role PK
    }

    series {
        SERIAL id PK
        TEXT title
        TEXT run_label
    }

    subject {
        SERIAL id PK
        TEXT name UK
    }

    work_subject {
        INTEGER work_id PK, FK
        INTEGER subject_id PK, FK
    }

    work {
        SERIAL id PK
        TEXT title
        TEXT original_language
        INTEGER series_id FK
        SMALLINT volume_no
        TEXT work_kind
    }

    edition_format {
        TEXT name PK
    }

    edition {
        SERIAL id PK
        INTEGER work_id FK
        TEXT format FK
        VARCHAR(13) isbn UK
        SMALLINT page_count
        DATE publication_date
        TEXT publisher
    }

    edition_contains {
        INTEGER edition_id PK, FK
        INTEGER work_id PK, FK
        INTEGER reading_order
    }

    user_read {
        INTEGER user_id PK, FK
        INTEGER work_id PK, FK
        TEXT status
        SMALLINT score
        DATE start_date
        DATE finish_date
    }

    user_owned {
        INTEGER user_id PK, FK
        INTEGER edition_id PK, FK
        DATE acquired_at
    }

    users {
        SERIAL id PK
        TEXT username UK
        TEXT email UK
    }

    sessionsV1 {
        SERIAL id PK
        TEXT username FK
        TIMESTAMPTZ expires_at
    }
```

