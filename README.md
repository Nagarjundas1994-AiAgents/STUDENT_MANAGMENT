# Student Management — Full-Stack SAP CAP + Fiori Elements (UI5)

A complete, **end-to-end** Student Management application:

- **Backend:** SAP Cloud Application Programming Model (CAP), Node.js, OData V4
- **Database:** local **SQLite** (`db.sqlite`) — no cloud account needed
- **Frontend:** **Fiori Elements** (SAPUI5) — List Report + Object Page, generated from annotations
- **Features:** full **CRUD** with draft handling, an **Object Page** with a child
  *Enrollments* table, value helps, filtering, and a custom `Graduate` action.

Verified running: List Report shows all 8 seeded students; the Object Page shows a
student's details plus their enrolled courses.

---

## Project structure

```
STUDENT_MANAGMENT/
├── package.json                 # deps + CDS config (SQLite as the db)
├── db/
│   ├── schema.cds               # domain model (Students, Departments, Courses, Enrollments, code lists)
│   └── data/                    # seed data (CSV) loaded into SQLite on deploy
│       ├── sap.capire.student-Students.csv
│       ├── sap.capire.student-Departments.csv
│       ├── sap.capire.student-Courses.csv
│       ├── sap.capire.student-Enrollments.csv
│       ├── sap.capire.student-Genders.csv
│       └── sap.capire.student-StudentStatus.csv
├── srv/
│   ├── student-service.cds      # OData V4 service (@odata.draft.enabled) at /student
│   └── student-service.js       # custom logic: auto student-no, email validation, graduate action
├── app/
│   └── students/
│       ├── annotations.cds      # all Fiori Elements UI annotations (LineItem, Facets, value helps…)
│       └── webapp/
│           ├── index.html       # FIORI LAUNCHPAD (sandbox) — the app's entry point; hosts the Students tile
│           ├── Component.js      # extends sap.fe.core.AppComponent (the Fiori Elements app itself)
│           ├── manifest.json     # FE ListReport + ObjectPage routing + launchpad inbound (Students-manage)
│           └── i18n/i18n.properties
└── db.sqlite                    # the local database (created by `npm run deploy`)
```

## Navigation flow

```
http://localhost:4004/                 → CAP welcome page (Service Endpoints + $metadata + Web Applications)
        │  click the "students" web application
        ▼
/students/webapp/index.html            → Fiori Launchpad (only the "Student Management" tile)
        │  click the tile
        ▼
Students List Report  ───drill-in──▶  Student Object Page (details + Enrollments), all inside the launchpad shell
```

---

## Data model

| Entity | Purpose | Key relationships |
|---|---|---|
| **Students** | main entity (draft-enabled) | `department` → Departments, `gender` → Genders, `status` → StudentStatus, `enrollments` (composition) |
| **Enrollments** | a student's course enrollment (child of Student) | `course` → Courses |
| **Departments** | degree-granting department | value help for `Students.department` |
| **Courses** | course catalogue | value help for `Enrollments.course` |
| **Genders / StudentStatus** | code lists | value help + readable text |

---

## Run it locally

```bash
cd STUDENT_MANAGMENT
npm install                      # install CAP + SQLite driver
npm run deploy                   # create db.sqlite and load the seed data
npm start                        # start the server  ->  http://localhost:4004
```

Then open:

- **Start here:** http://localhost:4004/  → CAP welcome page with the service endpoints, `$metadata`, and the **Web Applications** section. Click the **students** app there to open the **Fiori Launchpad**, then click the **Student Management** tile to launch the app.
- **Launchpad directly:** http://localhost:4004/students/webapp/index.html
- **Service root:** http://localhost:4004/student
- **Metadata:** http://localhost:4004/student/$metadata
- **Sample data:** http://localhost:4004/student/Students?$expand=department,status

> Tip: during development use `npm run watch` (alias for `cds watch`) — it auto-deploys
> to an in-memory SQLite and reloads on file changes.

---

## What you can do in the UI

1. **List Report** — filter students by Last Name / Department / Status, sort, group.
2. **Create** — `+ Create` opens a draft; fill in the fields (value helps for Department,
   Gender, Status) and **Save**. A Student No. (`S####`) is generated automatically.
3. **Edit / Delete** — open a student (Object Page) → **Edit**, change fields, **Save**;
   or select rows in the list and **Delete**.
4. **Object Page** — header (Student No., Status, GPA) + General Information +
   an **Enrollments** table where you can add/remove course enrollments inline.
5. **Graduate** — the custom action sets a student's status to *Graduated*.

---

## How it works (CAP concepts shown here)

- **Domain-first:** one CDS model (`db/schema.cds`) drives the database tables, the OData
  service, and (via annotations) the entire Fiori UI.
- **Draft handling:** `@odata.draft.enabled` on `Students` gives Fiori Elements full,
  safe edit-with-draft CRUD for free.
- **Custom logic:** `srv/student-service.js` adds `before` handlers (auto number + email
  validation) and an `on` handler for the bound `graduate` action.
- **Annotations as UI:** `app/students/annotations.cds` defines the List Report columns,
  filter bar, Object Page facets, and value-help dialogs — no hand-written XML views.

---

## Notes

- The UI5 runtime is loaded from the public SAPUI5 CDN (`https://ui5.sap.com/1.120.0/…`)
  in `students/webapp/index.html`, so an internet connection is needed the first time you
  open the UI. The CAP backend and database are fully local.
- **Why UI5 1.120.0?** The Fiori Launchpad **sandbox** is pinned to 1.120.0 because its home
  page uses the classic group layout — so the launchpad shows **only the Student Management
  tile**. Newer sandbox builds (1.121+) force "spaces" mode and inject ~20 SAP demo tiles
  that can't be cleanly removed via config.
- `db.sqlite` and `node_modules/` are git-ignored; run `npm install` + `npm run deploy`
  after cloning.
