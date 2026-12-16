# MoldedBooks database schema

MoldedBooks tracks **ownership by edition** and **reading progress by work**. A reader who owns a paperback and a hardcover of the same novel has two collection entries and can track both with one reading record. A borrowed book can have a reading record without a collection entry.

## Entity relationships

A circle means zero is allowed, a bar means one, and a crow’s foot means many. A solid line means the foreign key is part of the child table’s primary key. A dashed line means it is outside that key.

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

## Catalog rules

A `work` represents a book, manga volume, comic issue, or collection. It can stand alone or belong to one series. Each `edition` points to one main work. For a trade paperback collecting six issues, `edition_contains` links the trade’s edition to the six individual works in reading order.

| Table | Columns unique together | Effect |
| --- | --- | --- |
| `series` | `title`, `run_label` | A comic relaunch can reuse a title with a different run label. |
| `work` | `series_id`, `work_kind`, `volume_no` | Issue 1 and collected volume 1 can coexist in the same series. |
| `edition_contains` | `edition_id`, `reading_order` | Each assigned reading position occurs once per edition. |

PostgreSQL permits multiple rows with missing numbers or reading positions under these constraints. Two foreign keys use text values. `edition.format` references `edition_format.name`, and `sessionsV1.username` references `users.username`. PostgreSQL stores the unquoted table name `sessionsV1` as `sessionsv1`.

## Ownership by work

The `user_work_ownership` view combines owned editions with their listed contents. Each pair of `user_id` and `work_id` appears once, even when multiple editions include the same work.

| Column | PostgreSQL type | Meaning |
| --- | --- | --- |
| `user_id` | `INTEGER` | Reader who owns an edition. |
| `work_id` | `INTEGER` | Main work or a work included in that edition. |
| `owned_directly` | `BOOLEAN` | An owned edition lists this work as its main work. |
| `in_collection` | `BOOLEAN` | An owned edition includes this work through `edition_contains`. |

For example, owning issue 1 separately and in a trade sets both flags to true for issue 1. The view includes digital editions. For a physical collection count, filter editions by format before combining both sources.

## Reading progress

`user_read` stores one current record per reader and work. The allowed statuses are `plan_to_read`, `reading`, `completed`, `on_hold`, and `dropped`. The optional score ranges from 1 to 10.

To show every volume or issue, start with `work` and left join the reader’s ownership and progress records. This keeps missing volumes visible and distinguishes an untracked work from one the reader plans to read.
