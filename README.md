# My book collection

A personal book collection management system designed to track the books I own (novels, comics and manga), prevent duplicate entries, and organize multiple authors and editions under a single book record.

## Features

- **One book, many editions:** a single book record can have hardcover, paperback, omnibus, tankōbon, ebook and other editions
- **Series** with volume numbers
- **Multiple contributors per book**, each with a role (author, co-author, writer, artist, translator, colorist, letterer)
- **Comics support:** link a trade paperback or omnibus to the individual issues it collects
- **Manga support:** track tankōbon volumes in a series, credit the writer and artist separately (plus the translator for English releases), and record the original language
- **Duplicate prevention:** ISBN-13s must be unique and valid, and author names are normalized
- **Reading tracker:** status (plan to read, reading, completed, on hold, dropped), a 1–10 score, and start/finish dates
- **Subjects and genres**

## Planned

- Dark mode
- News about upcoming comic releases
- Mark when a series is completed

## Tech stack

| Layer    | Tool                        |
|----------|-----------------------------|
| Backend  | Go                          |
| API      | REST (`net/http`)           |
| Database | PostgreSQL                  |