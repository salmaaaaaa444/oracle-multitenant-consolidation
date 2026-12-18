# Migration and Data Validation

## Source Environment

- Database: Oracle Database 19c
- CDB: ORCL
- Source PDB: ORCLPDB
- Listener port: 1522

## Target Environment

- PDB_HR — Human Resources
- PDB_PROD — Production Management
- PDB_STOCK — Inventory Management

## Migration Status

Oracle Data Pump export and import operations were not performed on the local environment.

## Data Validation

Python scripts were used to verify data consistency between the source and target databases through:

- Database connectivity tests
- Source and target row count comparisons
- SHA-256 hash comparisons
- Data integrity verification

## Future Improvement

Oracle Data Pump can be implemented to automate schema migration and improve the reproducibility of the consolidation process.