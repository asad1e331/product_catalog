# Product Catalog

A Flutter app that fetches a product catalog from a REST endpoint and displays it with loading and error states. It is structured with Clean Architecture and serves as the foundation for offline data handling.

## Features

- Fetches products from a mock REST API (`GET /products`)
- Parses JSON into typed Dart models
- Loading indicator while the request is in progress
- Error message with a Retry button when the request fails (no connection, timeout, server error, invalid data)
- Refresh action in the app bar
- Unit and widget tests

## Tech Stack

| Purpose | Package |
| --- | --- |
| State management | `provider` |
| HTTP client | `http` |
| Mock API | `json-server` (or mocky.io) |

## Architecture

The project follows Clean Architecture with three layers. Dependencies point inward: `presentation -> domain <- data`.

```
lib/
  main.dart                          Composition root (dependency wiring)
  app.dart                           MaterialApp and Provider setup
  core/
    constants/api_constants.dart     Base URL, endpoint, timeout
    error/exceptions.dart            Data layer exceptions
    error/failures.dart              Domain level failures
    utils/result.dart                Success / FailureResult
  features/catalog/
    domain/
      entities/product.dart          Pure Dart entity
      repositories/                  Repository contract
      usecases/get_products.dart     Use case
    data/
      models/product_model.dart      JSON <-> model mapping
      datasources/                   Remote data source (http)
      repositories/                  Repository implementation
    presentation/
      providers/product_provider.dart  ChangeNotifier (loading / success / error)
      pages/product_list_page.dart
      widgets/                       ProductTile, ErrorView
test/                                Model, data source, repository, provider, widget tests
mock_api/db.json                     Sample data for json-server (12 products)
```

**Data flow:** `ProductListPage` -> `ProductProvider` -> `GetProducts` -> `ProductRepository` -> `ProductRemoteDataSource` -> REST API.
Exceptions from the data layer are mapped to `Failure` objects in the repository, so the UI only deals with a `Result`.

## Getting Started

### Prerequisites

- Flutter SDK (Dart 3.4 or newer)
- Node.js (only for running the json-server mock API)

### Install

```bash
flutter pub get
```

### Run the mock API

```bash
cd mock_api
npx json-server@0.17.4 --watch db.json --port 3000 --host 0.0.0.0
```

Verify at `http://localhost:3000/products`. The response is a JSON array of products:

```json
[
  {
    "id": 1,
    "title": "Wireless Headphones",
    "description": "Over-ear Bluetooth headphones...",
    "price": 89.99,
    "category": "Electronics",
    "imageUrl": "https://picsum.photos/seed/product1/200/200"
  }
]
```

### Run the app

The API base URL defaults to `http://10.0.2.2:3000` (Android emulator). Override it with `--dart-define`:

| Target | Command |
| --- | --- |
| Android emulator | `flutter run` |
| iOS simulator / web | `flutter run --dart-define=API_BASE_URL=http://localhost:3000` |
| Physical Android device (USB) | `adb reverse tcp:3000 tcp:3000` then `flutter run --dart-define=API_BASE_URL=http://localhost:3000` |
| Physical device (Wi-Fi) | `flutter run --dart-define=API_BASE_URL=http://<computer-ip>:3000` |

#### Android configuration

When using a local `http://` server, `android/app/src/main/AndroidManifest.xml` needs the internet permission and cleartext traffic enabled on the `<application>` element (development only):

```xml
<uses-permission android:name="android.permission.INTERNET"/>

<application
    android:usesCleartextTraffic="true"
    ...>
```

#### Using mocky.io instead

Create a mock with the products array as the body, then set `productsEndpoint` to `''` in `lib/core/constants/api_constants.dart` and run:

```bash
flutter run --dart-define=API_BASE_URL=https://run.mocky.io/v3/<mock-id>
```

## Testing

```bash
flutter test
```

| Test | Covers |
| --- | --- |
| `product_model_test.dart` | JSON parsing, defaults, invalid input, and that `mock_api/db.json` yields at least 10 products |
| `product_remote_data_source_test.dart` | Success, server error, invalid JSON, connection failure, timeout |
| `product_repository_impl_test.dart` | Exception to failure mapping |
| `product_provider_test.dart` | State transitions (loading, success, error, recovery) |
| `widget_test.dart` | Loading indicator, list rendering, error message and Retry |

## Roadmap

- Local data source (e.g. SQLite or Hive) behind the existing `ProductRepository`
- Cache-first strategy with background refresh when the network is available
- Connectivity awareness and offline indicator
