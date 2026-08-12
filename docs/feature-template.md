# Feature Template

Use this shape for production features:

```text
lib/features/<feature>/
  data/
    api/
    data_sources/
    dto/
    repositories/
  domain/
    entities/
    repositories/
    use_cases/
    validators/
  presentation/
    bloc/
    pages/
    widgets/
test/features/<feature>/
  data/
  domain/
  presentation/
```

## Add a Retrofit Endpoint

1. Add request/response DTOs in `data/dto`.
2. Add the endpoint to the feature API contract.
3. Run `dart run build_runner build`.
4. Call the API from a data source only.
5. Map DTOs to domain entities in the repository implementation.
6. Return `Result<T>` from the repository interface.

## Add a BLoC

1. Define event/state classes in the feature presentation folder.
2. Inject use cases through the constructor.
3. Use `droppable`, `restartable`, or `sequential` from `bloc_concurrency` when event concurrency matters.
4. Keep navigation and dialogs in the page through `BlocListener`.
5. Add BLoC tests before implementation.

## Reuse Shared Code

Use `lib/shared/` for generic widgets, extensions, models, constants, constraints, and primitive validators that are useful across features. Keep feature-specific validation and business rules inside the feature domain layer.
