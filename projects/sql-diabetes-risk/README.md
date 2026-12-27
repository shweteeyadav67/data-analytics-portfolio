# Diabetes Risk SQL Analysis

**Shweta Yadav | SkillVersed PGDA0526 | SQL Server**

## Business objective

Practice demographic, metabolic, lifestyle and risk-priority analysis with structured T-SQL queries.

## Key findings

- 50,000 synthetic practice records, 40 fields, no missing cells.
- Risk categories: 20,548 low, 23,474 moderate, 5,978 high.
- 75 indexed SQL questions across five analytical perspectives.

## Visual evidence

![Diabetes Risk SQL Analysis preview](images/preview.webp)

## Project files and methods

[SQL analysis](analysis.sql) · [75-query index](QUERY_INDEX_75.csv) · [data dictionary](DATA_DICTIONARY.csv) · [source notes](SOURCE_AND_IMPORT_NOTES.txt).

Use a disposable SQL Server database. The supplied 50,000-row working dataset is deterministic synthetic educational data, not the original Kaggle file or real patients. The public edition contains SQL queries, aggregate findings, a visual preview and schema documentation; individual-level records are not included. Reported findings describe the original 50,000-row synthetic working file. The [schema](00_create_schema.sql) drops/recreates project-specific objects; do not run it in a shared database. To run the queries, import an appropriately authorised dataset matching the documented schema into the project database. SQL Server execution is not independently verified. Not clinical guidance.

## Portfolio context

Study/practice project organised with AI assistance. This is not proof of an official exam pass or an employment engagement.
