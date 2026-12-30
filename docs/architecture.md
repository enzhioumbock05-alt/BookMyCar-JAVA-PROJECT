# BookMyCar layered architecture

## Request and persistence flow

```mermaid
flowchart LR
    User[Staff user] --> UI[Java Swing UI]
    UI --> Controller[Controller]
    Controller --> Service[Service]
    Service --> DAO[DAO contract]
    DAO --> JDBC[JDBC implementation]
    JDBC --> DB[(MySQL)]
    Model[Domain model] -. used by .-> Service
    Model -. mapped by .-> JDBC
```

The required execution path is **Presentation → Controller → Service → Data Access → JDBC → MySQL**. The Java Swing UI is the presentation layer.

## Responsibilities

| Package | Responsibility | Must not contain |
| --- | --- | --- |
| `ui` | Swing frames, panels, forms, navigation, and rendering | SQL, database connections, or business rules |
| `controller` | UI event coordination, input-to-request translation, and result-to-view coordination | JDBC calls or view layout code |
| `service` | Use cases, business validation, authorization, and transaction coordination | Swing widgets or SQL strings |
| `dao` | Persistence contracts and JDBC row mapping | Swing components or user interaction |
| `model` | Domain state, value types, enums, and domain behavior | Swing or database infrastructure |
| `util` | Reusable configuration and infrastructure helpers | End-to-end application workflows |

## Dependency rules

1. A Swing event invokes a controller. The UI does not reach directly into a DAO.
2. Controllers call service interfaces or application services and stay thin.
3. Services enforce the business rules and coordinate transactions through DAO contracts.
4. JDBC DAO implementations use parameterized SQL and map database rows to domain objects.
5. Domain model code stays independent of Swing and JDBC so it can be reused and reasoned about separately.
6. Application startup is the composition root: it creates concrete services and DAOs, then injects them into controllers and Swing screens. This wiring will be added with the runnable application work.

## Rationale

This structure keeps screen changes from changing SQL, keeps database changes from spreading into Swing event handlers, and gives each layer one clear responsibility. It also makes workflows such as reservation creation testable at the service boundary. JDBC transactions belong in service-coordinated use cases, with DAO operations using the same connection when an atomic workflow spans multiple writes.

The package structure is in place, while concrete JDBC classes and database mappings remain dependent on the agreed `database/` schema. Model names and fields must also be checked against the team's UML before persistence is implemented.
