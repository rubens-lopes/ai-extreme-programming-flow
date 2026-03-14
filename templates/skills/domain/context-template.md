---
name: {context}
description: {Context} bounded context — aggregates, invariants, and API contracts
---

## Aggregates
- {AggregateRoot} (root): {fields}

## Invariants
- {List business rules that the domain enforces}

## Domain Events
- {List events published by this context}

## API Surface
- POST /{context} — create
- GET /{context} — list
- GET /{context}/{id} — get by id
- PUT /{context}/{id} — update
- DELETE /{context}/{id} — delete

## EF Core Notes
- {Value objects, owned types, enum conversions, indexes}

## Cross-Context Dependencies
- Publishes: {events other contexts may handle}
- Consumes: {events from other contexts this context handles}
