BEGIN; 

CREATE TABLE IF NOT EXISTS users (
    id       SERIAL,
    username TEXT NOT NULL,
    email    TEXT NOT NULL,
    CONSTRAINT pk_user      PRIMARY KEY (id),
    CONSTRAINT uq_user_name UNIQUE (username),
    CONSTRAINT uq_user_email UNIQUE (email)
);

CREATE TABLE IF NOT EXISTS sessionsV1 (
    id SERIAL PRIMARY KEY,
    username TEXT NOT NULL REFERENCES users(username),
    expires_at TIMESTAMPTZ NOT NULL
);

CREATE TABLE IF NOT EXISTS series (
    id        SERIAL,
    title     TEXT NOT NULL,
    run_label TEXT NOT NULL DEFAULT '',
    CONSTRAINT pk_series     PRIMARY KEY (id),
    CONSTRAINT uq_series_run UNIQUE (title, run_label)
);

CREATE TABLE IF NOT EXISTS person (
    id SERIAL,
    first_name TEXT NOT NULL,
    last_name       TEXT,
    normalized_name TEXT NOT NULL,
    CONSTRAINT pk_person PRIMARY KEY (id),
    CONSTRAINT uq_person_name UNIQUE (normalized_name)
);

CREATE TABLE IF NOT EXISTS subject (
    id   SERIAL,
    name TEXT NOT NULL,
    CONSTRAINT pk_subject      PRIMARY KEY (id),
    CONSTRAINT uq_subject_name UNIQUE (name)
);

CREATE TABLE IF NOT EXISTS edition_format (
    name TEXT PRIMARY KEY
);

INSERT INTO edition_format (name) VALUES
    ('paperback'),
    ('trade_paperback'),
    ('hardcover'),
    ('single_issue'),
    ('ebook'),
    ('audiobook'),
    ('other')
ON CONFLICT (name) DO NOTHING;

CREATE TABLE IF NOT EXISTS work (
    id SERIAL,
    title TEXT NOT NULL,
    original_language TEXT NOT NULL,
    series_id INTEGER,
    volume_no SMALLINT,
    work_kind TEXT NOT NULL,
    CONSTRAINT pk_work PRIMARY KEY (id),
    CONSTRAINT fk_work_series FOREIGN KEY (series_id) REFERENCES series(id),
    CONSTRAINT uq_work_volume UNIQUE (series_id, work_kind, volume_no),
    CONSTRAINT ck_work_kind CHECK (work_kind IN (
        'book', 'manga_volume', 'comic_issue', 'collection', 'unclassified'
    ))
);

CREATE TABLE IF NOT EXISTS work_person (
    work_id   INTEGER NOT NULL,
    person_id INTEGER NOT NULL,
    role      TEXT NOT NULL DEFAULT 'author',
    CONSTRAINT pk_work_person PRIMARY KEY (work_id, person_id, role),
    CONSTRAINT fk_wp_work     FOREIGN KEY (work_id) REFERENCES work(id) ON DELETE CASCADE,
    CONSTRAINT fk_wp_person   FOREIGN KEY (person_id) REFERENCES person(id),
    CONSTRAINT ck_wp_role     CHECK (role IN (
        'author', 'co-author', 'artist', 'translator', 'writer', 'colorist', 'letterer'
    ))
);

CREATE TABLE IF NOT EXISTS work_subject (
    work_id    INTEGER NOT NULL,
    subject_id INTEGER NOT NULL,
    CONSTRAINT pk_work_subject PRIMARY KEY (work_id, subject_id),
    CONSTRAINT fk_ws_work      FOREIGN KEY (work_id) REFERENCES work(id) ON DELETE CASCADE,
    CONSTRAINT fk_ws_subject   FOREIGN KEY (subject_id) REFERENCES subject(id)
);

CREATE TABLE IF NOT EXISTS edition (
    id               SERIAL,
    work_id          INTEGER NOT NULL,
    format           TEXT NOT NULL,
    isbn             VARCHAR(13),
    page_count       SMALLINT,
    publication_date DATE,
    publisher        TEXT,
    CONSTRAINT pk_edition      PRIMARY KEY (id),
    CONSTRAINT fk_edition_work FOREIGN KEY (work_id) REFERENCES work(id) ON DELETE CASCADE,
    CONSTRAINT fk_edition_format FOREIGN KEY (format) REFERENCES edition_format(name),
    CONSTRAINT uq_edition_isbn UNIQUE (isbn),
    CONSTRAINT ck_edition_isbn CHECK (isbn ~ '^[0-9]{13}$'),
    CONSTRAINT ck_edition_pages CHECK (page_count > 0)
);

CREATE TABLE IF NOT EXISTS edition_contains (
    edition_id    INTEGER NOT NULL,
    work_id       INTEGER NOT NULL,
    reading_order INTEGER,
    CONSTRAINT pk_edition_contains PRIMARY KEY (edition_id, work_id),
    CONSTRAINT fk_ec_edition FOREIGN KEY (edition_id) REFERENCES edition(id) ON DELETE CASCADE,
    CONSTRAINT fk_ec_work    FOREIGN KEY (work_id) REFERENCES work(id),
    CONSTRAINT uq_contents_order UNIQUE (edition_id, reading_order),
    CONSTRAINT ck_contents_order CHECK (reading_order > 0)
);

CREATE TABLE IF NOT EXISTS user_owned (
    user_id     INTEGER NOT NULL,
    edition_id  INTEGER NOT NULL,
    acquired_at DATE,
    CONSTRAINT pk_user_owned PRIMARY KEY (user_id, edition_id),
    CONSTRAINT fk_uo_user    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_uo_edition FOREIGN KEY (edition_id) REFERENCES edition(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS user_read (
    user_id     INTEGER NOT NULL,
    work_id     INTEGER NOT NULL,
    status      TEXT NOT NULL DEFAULT 'plan_to_read',
    score       SMALLINT,
    start_date  DATE,
    finish_date DATE,
    CONSTRAINT pk_user_read PRIMARY KEY (user_id, work_id),
    CONSTRAINT fk_ur_user   FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_ur_work   FOREIGN KEY (work_id) REFERENCES work(id) ON DELETE CASCADE,
    CONSTRAINT ck_ur_status CHECK (status IN (
        'plan_to_read', 'reading', 'completed', 'on_hold', 'dropped'
    )),
    CONSTRAINT ck_ur_score CHECK (score BETWEEN 1 AND 10),
    CONSTRAINT ck_ur_dates CHECK (finish_date >= start_date)
);


CREATE INDEX IF NOT EXISTS idx_edition_work  ON edition (work_id);
CREATE INDEX IF NOT EXISTS idx_contents_work ON edition_contains (work_id, edition_id);
CREATE INDEX IF NOT EXISTS idx_owned_edition ON user_owned (edition_id);

CREATE OR REPLACE VIEW user_work_ownership AS
SELECT user_id, work_id,
       BOOL_OR(is_direct)     AS owned_directly,
       BOOL_OR(NOT is_direct) AS in_collection
FROM (
    SELECT o.user_id, e.work_id, TRUE AS is_direct
    FROM user_owned AS o
    JOIN edition AS e ON e.id = o.edition_id
    UNION ALL
    SELECT o.user_id, c.work_id, FALSE
    FROM user_owned AS o
    JOIN edition_contains AS c ON c.edition_id = o.edition_id
) AS sources
GROUP BY user_id, work_id;

COMMIT;