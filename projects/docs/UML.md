# FRED Energy Database — Current Relational UML

Updated November 29, 2026. This diagram reflects the five base tables in [schema.sql](../sql/schema.sql), replacing the original two-table prototype. The SQL view is derived from the base tables and is not a sixth stored relation.

```plantuml
@startuml
title FRED Energy Database — Five-Table Research Schema
top to bottom direction
hide circle

entity "category" as category {
    * category_id : INTEGER <<PK>>
    --
    * category_code : TEXT <<UK>>
    * category_name : TEXT <<UK>>
    description : TEXT
}

entity "metric" as metric {
    * metric_id : INTEGER <<PK>>
    --
    * metric_code : TEXT <<UK>>
    * metric_name : TEXT
    * category_id : INTEGER <<FK>>
    description : TEXT
}

entity "source" as source {
    * source_id : INTEGER <<PK>>
    --
    * source_name : TEXT <<UK>>
    description : TEXT
}

entity "series" as series {
    * series_id : VARCHAR(50) <<PK>>
    --
    * title : TEXT
    frequency : VARCHAR(50)
    units : VARCHAR(100)
    seasonal_adjustment : VARCHAR(100)
    observation_start : DATE
    observation_end : DATE
    last_updated : TIMESTAMPTZ
    popularity : INTEGER
    notes : TEXT
    metric_id : INTEGER <<FK>>
    source_id : INTEGER <<FK>>
}

entity "observations" as observations {
    * series_id : VARCHAR(50) <<PK, FK>>
    * date : DATE <<PK>>
    --
    value : DOUBLE PRECISION
    realtime_start : DATE
    realtime_end : DATE
}

category ||--o{ metric : classifies
metric |o--o{ series : describes
source |o--o{ series : provides
series ||--o{ observations : contains

@enduml
```

## Constraints and cardinality

- PK = primary key; FK = foreign key; UK = unique key. Asterisks indicate required attributes.
- Category to metric: each metric references exactly one category; a category may classify zero or more metrics.
- Metric/source to series: each series references zero or one metric and zero or one source because both foreign keys are nullable for migration compatibility. Ingestion populates both links for configured series. A metric or source may be associated with many series.
- Series to observations: each observation references exactly one series; a series may have zero or more observations. The composite primary key prevents duplicate series/date pairs; deleting a series cascades to its observations.
- The three integer surrogate primary keys use PostgreSQL identity columns; series IDs are external identifiers, and missing numerical values are stored as SQL NULL.

See [DesignDoc.md](DesignDoc.md) for the Mermaid ERD, functional dependencies and 3NF justification. See [ImplementationStatus.md](ImplementationStatus.md) for the current application status.
