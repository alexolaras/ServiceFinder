# ServiceFinder

**Aplicație de identificare a prestatorilor de servicii în funcție de regiunea geografică**
*Application for identifying service providers by geographical region*

A location-based service mobile application that connects customers with nearby service providers. Users can browse providers by category, view profiles and reviews, book services, and communicate in real time via chat.

---

## Tools & Technologies

### Backend
- **ASP.NET Core 10** — Web API framework
- **Entity Framework Core** — ORM with code-first migrations
- **PostgreSQL 15 + PostGIS 3.4** — Database with geospatial support
- **MediatR** — CQRS command/query dispatching
- **FluentValidation** — Request validation pipeline
- **Mapster** — Object mapping
- **SignalR** — Real-time WebSocket communication (chat, location tracking)
- **Serilog** — Structured logging
- **JWT** — Authentication with access + refresh tokens
- **Docker** — Container for the database

### Frontend
- **Flutter (Dart)** — Cross-platform mobile framework
- **flutter_bloc** — BLoC/Cubit state management
- **Dio** — HTTP client with interceptors
- **GoRouter** — Declarative navigation
- **GetIt + injectable** — Dependency injection
- **json_serializable + build_runner** — Code generation for JSON models
- **flutter_secure_storage** — Secure token storage
- **dartz** — Functional error handling (`Either<Failure, Success>`)
- **Google Maps Flutter** — Map and location features
- **SignalR** — Real-time messaging

---

## Getting Started

### Prerequisites
- [.NET 10 SDK](https://dotnet.microsoft.com/download)
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart ^3.11.0)
- [Docker](https://www.docker.com/get-started)
- An Android emulator or physical device

### Backend

```bash
# 1. Start the PostgreSQL + PostGIS database
cd backend
docker-compose up -d

# 2. Build the solution
cd ..
dotnet build backend/ServiceFinder.slnx

# 3. Run the API server
dotnet run --project backend/src/ServiceFinder.API/ServiceFinder.API.csproj
```

The API will be available at `http://localhost:5082` with Swagger UI at `http://localhost:5082/swagger`.
Database migrations and seed data are applied automatically on startup in Development mode.

### Frontend

```bash
cd frontend

# 1. Install dependencies
flutter pub get

# 2. Run code generation
dart run build_runner build --delete-conflicting-outputs

# 3. Run the app on a connected device or emulator
flutter run
```

The frontend connects to `http://10.0.2.2:5082` by default (Android emulator localhost). Override with:

```bash
flutter run --dart-define=BASE_URL=<url>
```

---

## Project Structure

```text
servicefinder/
├── backend/
│   ├── docker-compose.yaml                 # PostgreSQL + PostGIS container
│   ├── ServiceFinder.slnx                  # .NET solution file
│   ├── src/
│   │   ├── ServiceFinder.API/              # Controllers, SignalR hubs, middleware
│   │   ├── ServiceFinder.Application/      # Commands, queries, DTOs, validators
│   │   ├── ServiceFinder.Domain/           # Entities, value objects, repository interfaces
│   │   └── ServiceFinder.Infrastructure/   # EF Core, repository implementations, JWT service
│   └── tests/
│       ├── ServiceFinder.Application.Tests/
│       └── ServiceFinder.Domain.Tests/
│
├── frontend/
│   ├── lib/
│   │   ├── main.dart                       # App entry point
│   │   ├── app.dart                        # Root widget and configuration
│   │   ├── core/                           # Shared infrastructure
│   │   │   ├── auth/                       # Auth event bus
│   │   │   ├── config/                     # GoRouter navigation, app config
│   │   │   ├── constants/                  # API endpoints, app constants
│   │   │   ├── di/                         # Dependency injection setup
│   │   │   ├── error/                      # Failure types, exception mapping
│   │   │   ├── network/                    # Dio client, interceptors, error handling
│   │   │   ├── notifications/              # Push notifications (FCM)
│   │   │   ├── storage/                    # SharedPreferences + secure storage
│   │   │   ├── usecases/                   # Base use case contracts
│   │   │   ├── utils/                      # Logger, BLoC observer
│   │   │   └── widgets/                    # Shared reusable widgets
│   │   └── features/                       # Feature modules
│   │       ├── auth/                       # Login, registration, token management
│   │       ├── bookings/                   # Service booking flow
│   │       ├── map/                        # Map view with provider locations
│   │       ├── messages/                   # Real-time chat
│   │       ├── profile/                    # User profile management
│   │       ├── provider_registration/      # Provider onboarding flow
│   │       ├── providers/                  # Provider listing and details
│   │       ├── reviews/                    # Ratings and review submissions
│   │       └── service_categories/         # Category browsing
│   ├── android/
│   ├── ios/
│   └── pubspec.yaml
│
└── README.md
```

Each frontend feature module follows a three-layer structure:
- **`data/`** — Remote datasources, JSON models, repository implementations
- **`domain/`** — Entities, repository interfaces, use cases
- **`presentation/`** — BLoC/Cubit, pages, widgets
