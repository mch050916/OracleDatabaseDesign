# Oracle Database Design

[![CI](https://github.com/mch050916/OracleDatabaseDesign/actions/workflows/ci.yml/badge.svg)](https://github.com/mch050916/OracleDatabaseDesign/actions/workflows/ci.yml)

A database for a cruise line, designed from a written case study and built in Oracle. It covers operators, ships, cabins, cruises and their itineraries, ports, passengers (including guardians for minors) and boarding manifests.

It started as a Monash University databases assignment, which went from the case study through an ER model and normalisation to a schema. That work is kept unchanged in [`original/`](original). I later reviewed the design, found several modelling errors, and wrote a revised schema with sample data, reports and constraint tests. Every push builds both schemas on a real Oracle Database 23 in GitHub Actions.

**Stack:** Oracle SQL and PL/SQL · Oracle SQL Developer Data Modeler · GitHub Actions

## Revised design

```mermaid
erDiagram
  OPERATOR ||--o{ SHIP : operates
  COUNTRY ||--o{ SHIP : "registers"
  SHIP ||--o{ CABIN : has
  SHIP ||--o{ CRUISE : sails
  CRUISE ||--|{ CRUISE_PORT : "itinerary"
  PORT ||--o{ CRUISE_PORT : "visited on"
  COUNTRY ||--o{ PORT : contains
  COUNTRY ||--o{ ADDRESS : in
  ADDRESS ||--o{ PASSENGER : "home of"
  PASSENGER |o--o{ PASSENGER : "guardian of"
  PASSENGER ||--o{ MANIFEST : "booked on"
  CRUISE ||--o{ MANIFEST : carries
  CABIN ||--o{ MANIFEST : "sleeps in"
```

| File | Does |
|---|---|
| [`schema.sql`](schema.sql) | Ten tables with primary, foreign, unique and check constraints, plus indexes on the foreign keys. |
| [`seed.sql`](seed.sql) | Two operators, three ships, three cruises with itineraries, and six passengers. Two are children, and one of them is booked on a cruise without their guardian so report 3 has something to flag. |
| [`tests.sql`](tests.sql) | 12 constraint tests. Each bad row must be rejected with the expected Oracle error, and each good row accepted. |
| [`queries.sql`](queries.sql) | Reports: itineraries, beds booked per cruise, minors whose guardian isn't on the same cruise, revenue per operator, and repeat passengers. |

## Design review: what changed and why

| Original | Problem | Revised |
|---|---|---|
| `PORT.cruise_id` | A port could belong to only one cruise. The normalisation step found the cruise–port many-to-many, but the logical model lost it. | `CRUISE_PORT` itinerary table: stop number, port, arrival and departure. |
| `SHIP.cruise_id` | A ship could sail only one cruise. | `CRUISE.ship_code`: a ship sails many cruises. |
| `MANIFEST` keyed on `passenger_id` | A passenger could only ever board once, with no record of which cruise or cabin. | Keyed on (cruise, passenger), with the cabin. A composite foreign key makes sure the cabin is on the ship sailing that cruise. |
| `PASSENGER.ship_code` | A passenger belonged to a ship forever. | Removed; the manifest links passengers to cruises. |
| `OPERATOR.operator_name NUMBER(10)` | A name stored as a number. | `VARCHAR2`, unique. |
| `OPERATOR.ship_code` | Pointed the operator–ship relationship the wrong way, alongside the correct `SHIP.operator_id`. | Removed. |
| `port_latitude NUMBER(30)` | Rounded coordinates to whole degrees. | `NUMBER(8,6)` with range checks. |
| `passenger_phone_no NUMBER(20)` | Dropped leading zeros and `+`. | `VARCHAR2(20)`. |
| Separate `DATE` columns for date and time | Oracle's `DATE` already holds both, so each pair could disagree. | One column each (`arrive_at`, `depart_at`, `boarded_at`). |
| Country as free text on ships and addresses | Spelling variants of the same country. | Foreign keys to `COUNTRY` (ISO codes). |
| Few checks | Negative tonnage, zero-bed cabins or a passenger as their own guardian were all accepted. | Check constraints, all covered by `tests.sql`. |

Two rules are left out of the schema on purpose: a cabin's bed limit, and that a minor's guardian is on the same cruise. Both need triggers. The second is reported by query 3 instead.

## Run it

The quickest way uses Docker:

```bash
docker run -d --name oracle -v "$PWD:/work" -w /work \
  -e ORACLE_PASSWORD=pw -e APP_USER=cruise -e APP_USER_PASSWORD=cruise gvenzl/oracle-free:23-slim-faststart
# wait for "DATABASE IS READY TO USE" in `docker logs oracle`, then:
docker exec oracle sqlplus -s cruise/cruise@localhost/FREEPDB1 @run_all.sql
```

With an existing Oracle 12c+ database, run `@run_all.sql` from this folder in SQL\*Plus or SQL Developer. It stops on the first error.

## The original assignment

[`original/`](original) holds the assignment as submitted. The only change is that the student ID has been removed.

- [`oo_conceptual.pdf`](original/oo_conceptual.pdf): ER diagram drawn from the case study
- [`oo_normalisation.pdf`](original/oo_normalisation.pdf): the case study's forms taken from UNF to 3NF
- [`logical-model.png`](original/logical-model.png): the logical model
- [`oo_assumption.pdf`](original/oo_assumption.pdf): design assumptions
- [`oo_schema.sql`](original/oo_schema.sql): the DDL generated from it, which CI still builds
- [`oo_model/`](original/oo_model): the SQL Developer Data Modeler project (open `oo_logical.dmd`)

![Original logical model](original/logical-model.png)
