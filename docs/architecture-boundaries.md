# Architecture Boundaries

Nexlingo uses feature-first clean architecture.

## Rules

- Domain code owns entities, repository interfaces, validators, and use cases.
- Domain code must not import Flutter widgets, Dio, Retrofit, JSON annotations, or storage packages.
- Presentation code owns pages, widgets, and BLoCs.
- Presentation code talks to use cases and BLoCs, not data sources or Dio.
- Data code owns DTOs, Retrofit APIs, data sources, repository implementations, and technical error mapping.
- DTOs do not leave the data layer.
- `DioException` must not reach BLoCs.
- BLoCs do not receive `BuildContext`, navigate, show dialogs, or call other BLoCs directly.
- UI side effects happen in `BlocListener`.

## Shared Code

Use `core/` for infrastructure and cross-cutting primitives such as Result, token management, network, storage, localization, theme, and responsive layout. Use `design_system/` for visual tokens and theme foundations. Use `shared/` for cross-feature app building blocks that are not owned by a single feature:

- `shared/constants`: app-level constants that are not environment config.
- `shared/constraints`: common UI sizing constraints.
- `shared/extensions`: small generic language or Flutter extensions.
- `shared/models`: generic value objects used by multiple features.
- `shared/validators`: primitive reusable validators with typed results.
- `shared/widgets`: reusable, domain-neutral UI widgets.

Do not put feature-specific business rules in `shared/`; they belong in `features/<feature>/domain`. Do not put network, storage, token, logging, or environment config in `shared/`; they belong in `core/`. Avoid dumping-ground files named `utils.dart`, `helpers.dart`, or `common.dart`.
