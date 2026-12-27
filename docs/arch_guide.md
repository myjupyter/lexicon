# Architecture guide

This guide is the source of truth. Where an architecture skill (for example `flutter-apply-architecture-best-practices`) disagrees with it, follow this guide.

## Layout

```
lib/
├── main.dart
├── config/                  # dependency injection, environment setup
├── routing/                 # routes (e.g. go_router)
├── utils/                   # small shared helpers
├── data/
│   ├── services/            # one folder per concern, no loose files
│   │   ├── ai/              # language model API
│   │   ├── local_storage/   # database, secure storage
│   │   ├── connectivity/    # network state
│   │   └── notifications/   # local notifications
│   ├── repositories/        # source of truth, caching, error handling
│   └── models/              # raw API/database models
├── domain/
│   ├── models/              # clean app models and interfaces
│   └── use_cases/           # optional, only for complex logic
└── ui/
    ├── core/                # theme and shared widgets
    ├── auth/
    │   ├── view_models/     # blocs
    │   └── widgets/         # screens and their widgets
    └── home/
        ├── view_models/
        └── widgets/
test/                        # mirrors lib/
testing/                     # fakes and mocks shared by tests
```

Add `routing/` or `utils/` under `lib/` only when there is something to put there.

UI is grouped by feature, data and domain by type. Feature folders sit directly under `ui/`, without a `features/` level.

## Layers

```
widgets -> blocs -> use cases (optional) -> repositories -> services
```

- **Widgets** render state and send events to blocs. They keep only UI logic: layout, animation, navigation. They may read a repository or use case from the context only to pass it to a bloc.
- **Blocs** are the view models. They expose immutable state and get repositories and use cases through the constructor. They never use services.
- **Use cases** hold logic that is complex or shared between blocs. Without such logic, a bloc uses a repository directly.
- **Repositories** are the source of truth. They use services, map raw models to domain models and handle caching and errors. They do not depend on each other.
- **Services** are thin wrappers over one external API, database or plugin, without business logic.
- **Domain** does not import `ui/` or `data/services/`. When a use case needs a service, declare an interface in `domain/models/`, implement it in `data/services/` and connect them in `config/`.

## Dependency injection

Classes get their dependencies through the constructor. `config/` builds the object graph, and `RepositoryProvider` and `BlocProvider` pass objects down the widget tree. No service locator.

## Tests

Cover blocs, use cases and repositories with unit tests.

## Stack

| Need             | Choice                             |
| ---------------- | ---------------------------------- |
| State            | Bloc (flutter_bloc)                |
| Dependency injection | constructors, flutter_bloc providers |
| Navigation       | go_router (recommended, not used yet) |
| Networking       | http or dio                        |
| Immutable models | freezed (recommended, not used yet) |
| Lints            | flutter_lints                      |
