# Architecture guide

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
│   │   └── connectivity/    # network state
│   ├── repositories/        # source of truth, caching, error handling
│   └── model/               # raw API/database models
├── domain/
│   ├── models/              # clean app models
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

## Stack

| Need             | Choice              |
| ---------------- | ------------------- |
| State            | Bloc (flutter_bloc) |
| Navigation       | go_router           |
| Networking       | http or dio         |
| Immutable models | freezed             |
| Lints            | flutter_lints       |
