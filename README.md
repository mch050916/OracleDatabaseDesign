# Oracle Database Design

A database for a cruise line, designed from a written case study and built in Oracle. It covers operators, ships, cabins, cruises, ports, passengers (including guardians for minors) and boarding manifests across nine tables.

Started as a Monash University databases assignment. The work runs from reading the case study through to a schema that creates cleanly in Oracle.

**Stack:** Oracle Database 12c · Oracle SQL Developer Data Modeler · SQL

![Logical model: nine tables with keys and relationships](docs/logical-model.png)

## What it does

- **Conceptual model.** An ER diagram drawn from the case study text, with entities, relationships and cardinalities ([oo_conceptual.pdf](oo_conceptual.pdf)).
- **Normalisation.** The case study's paper forms taken from unnormalised form to 3NF, with every step shown ([oo_normalisation.pdf](oo_normalisation.pdf)).
- **Logical model.** The conceptual model and normalised relations merged into one design with surrogate keys, foreign keys and a recursive guardian relationship ([oo_logical.pdf](oo_logical.pdf)).
- **Assumptions.** Each design decision the case study left open, and why it went the way it did ([oo_assumption.pdf](oo_assumption.pdf)).
- **Schema.** Generated DDL with column comments, primary, foreign and unique keys, and check constraints ([oo_schema.sql](oo_schema.sql)).

## Run it

You need an Oracle database (12c or later) and SQL\*Plus or SQL Developer.

```sql
@oo_schema.sql
```

The script drops and recreates every table, then spools its output to `oo_schema_output.txt`. The committed copy of that file shows a clean run.

To open the model itself, unzip `oo_model.zip` (or use the `oo_model/` folder) and open `oo_logical.dmd` in SQL Developer Data Modeler.

## Layout

```
oo_conceptual.pdf       ER diagram from the case study
oo_normalisation.pdf    UNF → 1NF → 2NF → 3NF for each form
oo_logical.pdf          logical model
oo_assumption.pdf       design assumptions
oo_schema.sql           Oracle DDL generated from the logical model
oo_schema_output.txt    output of a run of oo_schema.sql
oo_model/, oo_model.zip SQL Developer Data Modeler project
```

## Tables

| Table | Holds |
|---|---|
| `OPERATOR` | cruise operators and their CEO |
| `SHIP` | ships, tonnage, guest capacity, registration country |
| `CABIN` | cabins per ship, with class and sleeping capacity |
| `CRUISE` | cruises, departure dates and times, cost per person |
| `PORT`, `COUNTRY` | ports visited, with coordinates, and their countries |
| `PASSENGER` | passengers, with an optional guardian (another passenger) |
| `ADDRESS` | passenger addresses, shared where people live together |
| `MANIFEST` | when each passenger boarded |
