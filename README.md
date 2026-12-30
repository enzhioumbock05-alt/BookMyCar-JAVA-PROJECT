# BookMyCar

Institut Saint Jean Java Programming II project (2026/2027): a Java and MySQL car rental and fleet management system.

## Build

Requirements: JDK 17 and Maven 3.9 or later.

```text
mvn package
```

## Architecture

The application uses Java Swing for presentation and follows this request path:

```text
Swing UI -> Controller -> Service -> DAO -> JDBC -> MySQL
```

- `ui`: Swing windows, panels, forms, and presentation-only formatting.
- `controller`: handles UI events, translates inputs into service requests, and returns display-ready results.
- `service`: owns business rules, validation, authorization, and transaction boundaries.
- `dao`: persistence contracts and JDBC implementations; SQL stays out of Swing and service classes.
- `model`: domain entities, value types, enums, pricing abstractions, and domain exceptions.
- `util`: shared configuration and small infrastructure helpers used by the appropriate layer.

Dependencies point inward: UI code may call controllers, controllers may call services, and services may call DAO contracts. DAOs map between JDBC rows and model objects. Model classes do not depend on Swing or JDBC. The composition root will create implementations and connect the layers when the application wiring is added.

See [docs/architecture.md](docs/architecture.md) for the layer responsibilities, dependency rules, and design rationale.

The initial domain types include an abstract `Vehicle`, provisional `Car` and `Van` implementations, vehicle/lifecycle enums, a half-open `RentalPeriod`, and a pluggable pricing strategy. Confirm model names and fields with the team's UML and SQL before adding persistence mappings.

Database credentials belong in a local `config/db.properties` file, which is ignored by Git. Keep schema scripts and migrations under `database/`; coordinate their names and columns with the database owner before adding JDBC queries.
