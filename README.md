# Biblioteca Digital de Astronomía

University project for GRD 2026 (Gestión de Recursos Digitales), Universidad de Granada.

## The project

We built a free digital library of astronomy resources with Omeka S. It brings together
three NASA sources in one place:

| Resource | Source |
|---|---|
| Images | [APOD (Astronomy Picture of the Day)](https://apod.nasa.gov/apod/archivepix.html) |
| Articles | [NASA Science](https://science.nasa.gov) |
| Videos | [NASA on YouTube](https://www.youtube.com/@NASA) |

Each resource is described with Dublin Core metadata, has a link to its original page,
and gets subjects from the [Unified Astronomy Thesaurus (UAT)](https://astrothesaurus.org).

The library is filled automatically by a Python program (an ETL), so nobody has to add
the resources by hand.

## Diagram

```mermaid
flowchart LR
    A["APOD"] --> E
    N["NASA Science"] --> E
    Y["YouTube"] --> E
    E["Extract"] --> R[("data/raw")]
    R --> T1["Transform 1<br/>filter and clean"] --> I[("data/intermediate")]
    I --> T2["Transform 2<br/>common format and UAT"] --> F[("data/final")]
    F --> L["Load"] --> O[("Omeka S")]
```

## How the ETL works

1. Extract: we download the data from each API and save it as it is in `data/raw/`.
2. Transform 1: we keep only the resources we want (for example only the images for
   APOD) and clean the text. The result goes in `data/intermediate/`.
3. Transform 2: we put every source in the same format (title, description, date,
   creator, rights, source and media) and add UAT subjects by looking for UAT terms in
   the title and the description. The result goes in `data/final/`.
4. Load: we send the final files to Omeka S with its REST API, only for the resources
   that are not there yet. Images are stored in Omeka and videos stay on YouTube.
   At the end, the list of UAT subjects of the Search page is updated with every
   subject used in Omeka.

Each source keeps the same file name at every step, for example `data/raw/youtube.json`,
then `data/intermediate/youtube.json`, then `data/final/youtube.json`. Since all sources
end in the same format, one Load works for all of them.

```
src/
├── main.py         # runs the whole ETL, all file paths are here
├── utils.py        # read and write JSON files
├── extract/        # one file per source
├── transform/      # one file per source, plus uat.py to find the UAT subjects
└── load/omeka.py   # sends the items to Omeka S
data/
├── raw/
├── intermediate/
├── final/
└── uat/UAT_list.json   # the UAT thesaurus
omeka/
├── Dockerfile      # Omeka S 4.2.1 with the Faceted Browse module and the Foundation theme
├── database.ini    # how Omeka connects to the database
├── db/init.sql     # export of our Omeka configuration (site, templates, home page...)
└── assets/         # banner of the home page
docker-compose.yml  # starts Omeka and its MariaDB database
```

## Tools

- Python 3.14, with [uv](https://docs.astral.sh/uv/) to manage the project
- requests for the API calls, beautifulsoup4 to clean the HTML, python-dotenv for the API keys
- Omeka S 4.2.1 and MariaDB, running with Docker
- Ruff and mypy to check the code

## What you need

- [uv](https://docs.astral.sh/uv/getting-started/installation/)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- A YouTube Data API v3 key. It is optional: without it, the program uses the videos
  already saved in `data/raw/youtube.json`

## How to run it

1. Start Omeka:

   ```bash
   docker compose up -d --build
   ```

   The first time, the database is filled with `omeka/db/init.sql`, so the site, the
   resource templates and the home page are already set up. Omeka is then at
   `http://localhost:8080` and the admin page at `http://localhost:8080/admin`.

2. In the Omeka admin page, create an API key for your user (User, then API keys).

3. Install the Python dependencies:

   ```bash
   uv sync
   ```

4. Copy `EXAMPLE.env` to `.env` and add your keys:

   ```
   YT_API_KEY=...
   OMEKA_API_URL=http://localhost:8080/api
   OMEKA_API_ID=...
   OMEKA_API_KEY=...
   ```

   Do not commit the `.env` file. It is already in `.gitignore`.

5. Run the ETL from the project root:

   ```bash
   uv run src/main.py
   ```

The Load step only adds the resources that are not in Omeka yet (it checks the
identifier). It never deletes anything: to remove a resource, delete it by hand in the
Omeka admin page.

## Omeka configuration

The Omeka configuration lives in the database, not in the code. After changing
something in the Omeka admin page (site, templates, pages, theme), export the database
again so the team gets the change:

```bash
docker compose exec db mariadb-dump --no-tablespaces -u omeka -pomeka omeka > omeka/db/init.sql
```

Run this command in Git Bash, not in PowerShell, so the file keeps the right encoding.
Export it when Omeka has no items yet (for example after `docker compose down -v` and
a new start): the item files are not shared, so an export with items would give broken
images to the rest of the team.

`init.sql` is only read when the database is created. To start again from it, delete
the Docker volumes (this also deletes the items):

```bash
docker compose down -v
docker compose up -d --build
```

## Check the code

Before each commit:

```bash
uv run ruff format .
uv run ruff check .
uv run mypy src
```
