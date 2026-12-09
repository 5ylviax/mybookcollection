CREATE TABLE IF NOT EXISTS users (
    id       SERIAL,
    username TEXT NOT NULL,
    email    TEXT NOT NULL,
    CONSTRAINT pk_app_user  PRIMARY KEY (id),
    CONSTRAINT uq_user_name UNIQUE (username),
    CONSTRAINT uq_user_email UNIQUE (email)
);

CREATE TABLE IF NOT EXISTS sessionsV1 (
    id SERIAL PRIMARY KEY,
    username TEXT NOT NULL REFERENCES users(username),
    expires_at TIMESTAMPTZ NOT NULL
);

CREATE TABLE IF NOT EXISTS series (
    id    SERIAL,
    title TEXT NOT NULL,
    CONSTRAINT pk_series PRIMARY KEY (id),
    CONSTRAINT uq_series_title UNIQUE (title)
);

CREATE TABLE IF NOT EXISTS person (
    id SERIAL,
    first_name TEXT NOT NULL,
    last_name       TEXT,
    normalized_name TEXT NOT NULL,
    CONSTRAINT pk_person PRIMARY KEY (id),
    CONSTRAINT uq_person_name UNIQUE (normalized_name)
);

CREATE TABLE IF NOT EXISTS publication_type (
    name TEXT,
    CONSTRAINT pk_publication_type PRIMARY KEY (name)
);
INSERT INTO publication_type (name) VALUES
 ('novel'),('issue'),('trade_paperback'),('omnibus'),('tankobon'),('graphic_novel'), ('hardcover'), ('paperback'), ('compendium'), ('deluxe'), ('compact'), ('ebook')
ON CONFLICT DO NOTHING;

CREATE TABLE IF NOT EXISTS work (
    id SERIAL,
    title TEXT NOT NULL,
    original_language TEXT NOT NULL,
    series_id INTEGER,
    volume_no SMALLINT,
    CONSTRAINT pk_work PRIMARY KEY (id),
    CONSTRAINT fk_work_series FOREIGN KEY (series_id) REFERENCES series(id),
    CONSTRAINT uq_work_volume UNIQUE (series_id, volume_no)
);

CREATE TABLE IF NOT EXISTS work_person (
    work_id   INTEGER NOT NULL,
    person_id INTEGER NOT NULL,
    role      TEXT NOT NULL DEFAULT 'author',
    CONSTRAINT pk_work_person   PRIMARY KEY (work_id, person_id, role),
    CONSTRAINT fk_wp_work       FOREIGN KEY (work_id)   REFERENCES work(id) ON DELETE CASCADE,
    CONSTRAINT fk_wp_person     FOREIGN KEY (person_id) REFERENCES person(id),
    CONSTRAINT ck_wp_role       CHECK (role IN ('author','co-author','artist','translator','writer', 'colorist', 'letterer'))
);

CREATE TABLE IF NOT EXISTS subject (
    id   SERIAL,
    name TEXT NOT NULL,
    CONSTRAINT pk_subject      PRIMARY KEY (id),
    CONSTRAINT uq_subject_name UNIQUE (name)
);

CREATE TABLE IF NOT EXISTS work_subject (
    work_id    INTEGER NOT NULL,
    subject_id INTEGER NOT NULL,
    CONSTRAINT pk_work_subject PRIMARY KEY (work_id, subject_id),
    CONSTRAINT fk_ws_work    FOREIGN KEY (work_id)    REFERENCES work(id) ON DELETE CASCADE,
    CONSTRAINT fk_ws_subject FOREIGN KEY (subject_id) REFERENCES subject(id)
);

CREATE TABLE IF NOT EXISTS user_read (
    user_id     INTEGER  NOT NULL,
    work_id     INTEGER  NOT NULL,
    status      TEXT     NOT NULL DEFAULT 'plan_to_read',
    score       SMALLINT,
    start_date  DATE,
    finish_date DATE,
    CONSTRAINT pk_user_read  PRIMARY KEY (user_id, work_id),
    CONSTRAINT fk_ur_user    FOREIGN KEY (user_id) REFERENCES app_user(id) ON DELETE CASCADE,
    CONSTRAINT fk_ur_work    FOREIGN KEY (work_id) REFERENCES work(id)     ON DELETE CASCADE,
    CONSTRAINT ck_ur_status  CHECK (status IN ('plan_to_read','reading','completed','on_hold','dropped')),
    CONSTRAINT ck_ur_score   CHECK (score BETWEEN 1 AND 10),
    CONSTRAINT ck_ur_dates   CHECK (finish_date >= start_date)
);

CREATE TABLE IF NOT EXISTS edition (
    id               SERIAL,
    work_id          INTEGER NOT NULL,
    publication_type TEXT    NOT NULL,
    isbn             VARCHAR(13),
    page_count       SMALLINT,
    publication_date DATE,
    publisher TEXT,
    owned BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT pk_edition        PRIMARY KEY (id),
    CONSTRAINT fk_edition_work   FOREIGN KEY (work_id) REFERENCES work(id) ON DELETE CASCADE,
    CONSTRAINT fk_edition_pubtype FOREIGN KEY (publication_type) REFERENCES publication_type(name),
    CONSTRAINT uq_edition_isbn   UNIQUE (isbn),
    CONSTRAINT ck_edition_isbn   CHECK (isbn ~ '^[0-9]{13}$'),
    CONSTRAINT ck_edition_pages  CHECK (page_count > 0)
);

CREATE TABLE IF NOT EXISTS edition_contains (
    edition_id INTEGER NOT NULL,  -- the trade / omnibus
    work_id    INTEGER NOT NULL,  -- the issue inside it
    CONSTRAINT pk_edition_contains PRIMARY KEY (edition_id, work_id),
    CONSTRAINT fk_ec_edition FOREIGN KEY (edition_id) REFERENCES edition(id) ON DELETE CASCADE,
    CONSTRAINT fk_ec_work    FOREIGN KEY (work_id)    REFERENCES work(id)
);

CREATE TABLE IF NOT EXISTS user_owned (
    user_id     INTEGER NOT NULL,
    edition_id  INTEGER NOT NULL,
    acquired_at DATE,
    CONSTRAINT pk_user_owned PRIMARY KEY (user_id, edition_id),
    CONSTRAINT fk_uo_user    FOREIGN KEY (user_id)    REFERENCES app_user(id) ON DELETE CASCADE,
    CONSTRAINT fk_uo_edition FOREIGN KEY (edition_id) REFERENCES edition(id)  ON DELETE CASCADE
);