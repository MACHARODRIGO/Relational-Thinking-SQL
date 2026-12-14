# Relational Thinking — Learning SQL by Building a Database

![Interactive SQL cheatsheet](images/cheatsheet-preview.png)

My hands-on path to SQL: a small relational database built from scratch in MySQL, a cheatsheet where every command is illustrated with a query against that database, and graded exercises written as real business requests.

- **Interactive cheatsheet (live):** https://rodrigomachadobirollo.social-networking.me/cheatsheets/sql-cheatsheet.html
- **Blog post (EN · ES · FR · PT):** https://rodrigomachadobirollo.social-networking.me/en/blog/learning-sql/

> **Language.** The SQL, the cheatsheet and the exercises are written in Spanish (table and column names included). This README is in English.
>
> **Fictitious data.** Every patient, doctor and record in the database is invented for practice. No real data is included.

## What's inside

| Part | What it covers |
|---|---|
| **Cheatsheet** ([Markdown](cheatsheet/cheatsheet_sql.md) · [interactive HTML](cheatsheet/cheatsheet_interactivo.html)) | DDL, DML, DQL, DCL and TCL; operators; constraints; joins (with `FULL OUTER JOIN` emulated in MySQL); aggregation; set operations; subqueries; date and text functions. Each row gives the syntax and an example against the practice database. The HTML version has search, copy buttons, notes that map commands to R/dplyr and pandas, and a print-to-PDF layout. |
| **Database** ([sql/01_init_db.sql](sql/01_init_db.sql)) | 5 related tables with primary keys, foreign keys, `CHECK`, `UNIQUE` and `DEFAULT` constraints, plus seed data. |
| **Exercises** ([statements](sql/02_ejercicios_enunciados.sql) · [solutions](sql/03_ejercicios_soluciones.sql)) | 8 exercises in three levels, each written as a request from a stakeholder. |

## The database

```
Medicos           Medicamentos        Pacientes
(medico_id PK)    (medicamento_id PK) (paciente_id PK)
      │                  │                  │
      └──────────────────┼──────────────────┘
                         │
                   Tratamientos
                   ├── medico_id      FK → Medicos
                   ├── medicamento_id FK → Medicamentos
                   └── paciente_id    FK → Pacientes
                         │
                  Eventos_Adversos
                  ├── tratamiento_id  FK → Tratamientos
                  └── paciente_id     FK → Pacientes
```

Seed data: 5 doctors, 8 medications, 12 patients, 15 treatments and 12 adverse events. The data are small on purpose, so you can check every result by hand.

## Exercises

| Level | Exercises | Concepts |
|---|---|---|
| Beginner | B1–B2 | `SELECT`, `WHERE`, `AND`/`OR`, `ORDER BY` |
| Intermediate | I1–I2 | `GROUP BY`, `HAVING`, `COUNT`, `INNER JOIN` across 3 tables |
| Advanced | A1–A4 | 4-table joins, `DATEDIFF`, subqueries with `NOT IN`, `UNION`, `YEAR()` |

## How to run it

1. Install **MySQL 8.0+** and **MySQL Workbench** (any MySQL 8 client works).
2. Open and run `sql/01_init_db.sql`. It drops and recreates the database, creates the tables and loads the data.
3. Open `sql/02_ejercicios_enunciados.sql`, write your queries under each statement and compare them with `sql/03_ejercicios_soluciones.sql`.
4. Keep `cheatsheet/cheatsheet_interactivo.html` open in a browser as you work. It is a single file with no dependencies.

## Repository structure

```
Relational-Thinking-SQL/
├── README.md
├── LICENSE
├── cheatsheet/
│   ├── cheatsheet_sql.md             # cheatsheet as a Markdown table
│   └── cheatsheet_interactivo.html   # searchable, copyable, printable version
├── sql/
│   ├── 01_init_db.sql                # schema + seed data (MySQL 8)
│   ├── 02_ejercicios_enunciados.sql  # exercises (statements only)
│   └── 03_ejercicios_soluciones.sql  # exercises with commented solutions
└── images/
    └── cheatsheet-preview.png
```

## Tools

MySQL 8 · MySQL Workbench · HTML/CSS/JavaScript (cheatsheet) · Claude Code as AI coding assistant.

## Author

**Rodrigo Machado Birollo**, biotechnologist and PhD in Biological Sciences.
[Portfolio](https://rodrigomachadobirollo.social-networking.me/en/) · [LinkedIn](https://www.linkedin.com/in/rodrigo-machado-birollo)

© 2026 Rodrigo Machado Birollo. All rights reserved. See [LICENSE](LICENSE).
