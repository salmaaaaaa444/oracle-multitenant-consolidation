# oracle-multitenant-consolidation

Oracle 19c CDB/PDB database consolidation for a manufacturing company using Python, Data Pump, RMAN and Streamlit.

> Academic project — Database Administration, Project 18
> Team: Igueder Salma, Qassid Basma — Supervised by pr.Younes Khourdifi

---

## Overview

A manufacturing company runs three business applications — **Human Resources**, **Production** and **Inventory**. Their schemas originally lived together in one source PDB (`ORCLPDB`). This project moves each application into its own **Pluggable Database (PDB)** inside a single **Container Database (CDB)**, then proves that the migration is complete, secure and recoverable.

| Application | Schema | Source PDB | Target PDB | Service | Tables |
|---|---|---|---|---|---|
| Human Resources | `HR_APP` | `ORCLPDB` | `PDB_HR` | `pdb_hr` | `DEPARTMENTS`, `EMPLOYEES` |
| Production | `PROD_APP` | `ORCLPDB` | `PDB_PROD` | `pdb_prod` | `MACHINES`, `PRODUCTION_ORDERS` |
| Inventory | `STOCK_APP` | `ORCLPDB` | `PDB_STOCK` | `pdb_stock` | `SUPPLIERS`, `PRODUCTS` |

```
CDB ORCL (Oracle 19c, one shared instance, listener on port 1522)
├── CDB$ROOT
├── PDB$SEED
├── ORCLPDB     ← source: HR_APP, PROD_APP, STOCK_APP
├── PDB_HR      ← HR_APP
├── PDB_PROD    ← PROD_APP
└── PDB_STOCK   ← STOCK_APP
```

## Results

| Check | Result |
|---|---|
| Target PDBs created and open (READ WRITE) | 3 / 3 |
| Application connections to the right PDB | 3 / 3 |
| Rows migrated with identical counts | 9,155 / 9,155 |
| Tables with matching SHA-256 hash | 6 / 6 |
| Post-migration SQL checks (counts, aggregates, orphans, constraints, invalid objects) | 11 / 11 |
| Automated isolation tests | 9 / 9 PASS |
| RMAN full backup + `RESTORE DATABASE VALIDATE` | Successful |
| Streamlit dashboard pages | 5 |

## Technologies

- Oracle Database 19c Enterprise Edition (Multitenant), SQL*Plus
- Oracle Data Pump (`expdp` / `impdp`)
- Oracle Recovery Manager (RMAN)
- Python 3 — `oracledb`, `pandas`, `python-dotenv`, `hashlib`
- Streamlit and Plotly
- Visual Studio Code, Git and GitHub

## Repository structure

```
oracle-multitenant-consolidation/
├── sql/
│   ├── 01_inventory.sql        # version, CDB, PDBs, services, compatibility
│   ├── 02_source_users.sql     # application users in ORCLPDB
│   ├── 03_source_tables.sql    # tables, primary and foreign keys
│   ├── 04_generate_data.sql    # 9,155 synthetic rows
│   ├── 05_create_pdbs.sql      # PDB_HR, PDB_PROD, PDB_STOCK
│   ├── 06_target_users.sql     # users in the target PDBs
│   ├── 07_post_migration.sql   # counts, aggregates, orphans, constraints, objects
│   └── 08_security_tests.sql   # roles, local users, isolation tests
├── migration/
│   └── README.md               # Data Pump export and import commands
├── python/
│   ├── connection.py           # shared connection module (reads .env)
│   ├── test_connectivity.py    # checks each app reaches the right PDB
│   ├── validate_data.py        # row counts + SHA-256 comparison → CSV
│   └── test_isolation.py       # 9 cross-access tests
├── reports/
│   └── validation_report.csv   # output of validate_data.py
├── dashboard.py                # Streamlit monitoring dashboard
├── requirements.txt
├── .gitignore                  # excludes .env, dumps, backups, logs
└── README.md
```

## Prerequisites

- Oracle Database 19c running as a CDB named `ORCL`, with its listener on port **1522**
- SQL*Plus and RMAN (installed with Oracle)
- Python 3 (on Windows, use the `py` launcher)
- Git

## Setup

```powershell
git clone https://github.com/salmaaaaaa444/oracle-multitenant-consolidation.git
cd oracle-multitenant-consolidation
py -m pip install -r requirements.txt
```

Create a `.env` file at the project root (it is ignored by Git — **never commit it**):

```ini
SOURCE_DSN=localhost:1522/orclpdb
HR_TARGET_DSN=localhost:1522/pdb_hr
PROD_TARGET_DSN=localhost:1522/pdb_prod
STOCK_TARGET_DSN=localhost:1522/pdb_stock

HR_USER=hr_app
HR_SOURCE_PASSWORD=<your password>
HR_TARGET_PASSWORD=<your password>
PROD_USER=prod_app
PROD_SOURCE_PASSWORD=<your password>
PROD_TARGET_PASSWORD=<your password>
STOCK_USER=stock_app
STOCK_SOURCE_PASSWORD=<your password>
STOCK_TARGET_PASSWORD=<your password>
```

## Running the project

### 1. Prepare the source and create the PDBs (SQL*Plus, as SYSDBA)

Run the scripts in `sql/` in order, from `01` to `06`. Passwords in the scripts are placeholders: replace them with your own before running.

### 2. Migrate with Data Pump

```powershell
expdp hr_app@localhost:1522/orclpdb SCHEMAS=HR_APP DIRECTORY=MIGRATION_DIR DUMPFILE=hr.dmp LOGFILE=hr_export.log
impdp hr_app@localhost:1522/pdb_hr  SCHEMAS=HR_APP DIRECTORY=MIGRATION_DIR DUMPFILE=hr.dmp LOGFILE=hr_import.log
```

Repeat for `PROD_APP` → `pdb_prod` and `STOCK_APP` → `pdb_stock`. The full command list is in `migration/README.md`.

### 3. Validate the migration

```powershell
py python/test_connectivity.py   # 3 lines "CONNECTED TO PDB_..."
py python/validate_data.py       # 6 tables PASS, writes reports/validation_report.csv
py python/test_isolation.py      # 9 tests PASS
```

Then run `sql/07_post_migration.sql` and `sql/08_security_tests.sql` in SQL*Plus.

### 4. Back up with RMAN

After switching the database to ARCHIVELOG mode (`ALTER DATABASE ARCHIVELOG` from `MOUNT`):

```
rman target /
CONFIGURE CONTROLFILE AUTOBACKUP ON;
CONFIGURE RETENTION POLICY TO REDUNDANCY 2;
CONFIGURE CHANNEL DEVICE TYPE DISK FORMAT 'C:\oracle\backup\%U.bkp';
BACKUP AS COMPRESSED BACKUPSET DATABASE PLUS ARCHIVELOG TAG 'CONSOLIDATION_FULL_BACKUP';
LIST BACKUP SUMMARY;
RESTORE DATABASE VALIDATE;
```

### 5. Start the dashboard

```powershell
py -m streamlit run dashboard.py
```

Open http://localhost:8501. Pages: overview, Human Resources, Production, Inventory and migration validation (with CSV download).

## How the validation works

- **Row counts:** source and target counts must be equal for every table.
- **SHA-256:** each table is read `ORDER BY` its primary key, every row is serialized to JSON and fed into a SHA-256 hash. Equal counts and equal hashes mean identical content.
- **Isolation:** each application account tries to read one table of each application — its own access must be granted, the two others denied (`ORA-00942`).

## Security notes

- Each PDB has local users only (`COMMON = NO`): a reader and a manager, with privileges given through roles (least privilege, column-level `UPDATE`).
- Credentials are stored in `.env`, which is excluded from Git.
- The dashboard is for local demonstration and has no authentication.

## Limitations

- All PDBs share one instance (single point of failure) and its CPU and memory.
- Synthetic data only (9,155 rows); no performance benchmark.
- Backups are validated with `RESTORE DATABASE VALIDATE`, not with a full restore drill.

## Authors

- [Student 1] — Oracle environment, PDBs, Data Pump migration, RMAN
- [Student 2] — Python validation, isolation tests, Streamlit dashboard
