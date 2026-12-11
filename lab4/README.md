# GemStore – Laboratorul 4 (Flutter + REST API + Clean Architecture)

Aceeași aplicație și același design ca la Laboratorul 3 (GemStore). Diferența este că
datele nu mai vin dintr-un fișier JSON local, ci de la serviciul Web REST:

| Endpoint | Ce returnează |
|---|---|
| `GET https://test-api-jlbn.onrender.com/lab2026/v1/feed` | pagina principală: categorii, bannere, produse |
| `GET https://test-api-jlbn.onrender.com/lab2026/v1/feed/details` | `{ "product": {...} }` – detaliile complete ale unui produs |

Versiunea API-ului (`v1`) se schimbă dintr-un singur loc: `lib/core/network/api_config.dart`.

## Cum se rulează

```bash
cd gemstore
flutter create . --platforms=android,ios   # generează android/ și ios/, nu suprascrie codul
flutter pub get
flutter run
```

**Important:** aplicația folosește internetul. Deschide
`android/app/src/main/AndroidManifest.xml` și adaugă, deasupra tag-ului `<application`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

(În modul debug permisiunea există deja, dar fără ea build-ul release nu are acces la rețea.)

> Serverul de pe Render este gratuit și „adoarme” după o perioadă de inactivitate.
> Prima cerere poate dura până la ~1 minut. De aceea timeout-ul este de 60 de secunde,
> iar ecranul de încărcare anunță acest lucru.

Testele: `flutter test`.

## Clean Architecture – cele 3 straturi

```
lib/
├── core/                         # cod comun tuturor straturilor
│   ├── network/api_client.dart   # client HTTP (GET/POST, timeout, status, decodare JSON)
│   ├── network/api_config.dart   # URL de bază, versiunea, căile, timeout
│   ├── error/exceptions.dart     # NetworkException, ServerException, ParsingException
│   ├── error/failures.dart       # NetworkFailure, ServerFailure, ParsingFailure…
│   └── result.dart               # Result<T> = Ok(value) | Err(failure)
│
├── domain/                       # DOMAIN – Dart pur, fără Flutter, fără HTTP, fără JSON
│   ├── entities/                 # Product, Category, HomeFeed, ProductDetails, Catalog…
│   ├── repositories/             # StoreRepository (interfață abstractă)
│   └── usecases/                 # GetHomeFeed, GetCatalog, GetProductDetails
│
├── data/                         # DATA – de unde vin datele
│   ├── models/                   # DTO-uri cu fromJson / toJson / toEntity
│   ├── datasources/              # StoreRemoteDataSource – apelează endpoint-urile
│   └── repositories/             # StoreRepositoryImpl – cache, excepții → Failure
│
├── presentation/                 # PRESENTATION – UI și starea UI-ului
│   ├── cubits/                   # HomeCubit, CatalogCubit, FavoritesCubit, ProductDetailsCubit
│   ├── screens/                  # Home, Discover, Favorites, ProductDetails
│   ├── widgets/                  # componente reutilizabile
│   └── shell/                    # bara de navigare de jos
│
├── injection.dart                # leagă straturile între ele (dependency injection manual)
├── app.dart
└── main.dart
```

**Regula dependențelor:** Presentation → Domain ← Data.
- `domain/` nu importă nimic din `data/` sau `presentation/` și nici Flutter.
- `presentation/` nu importă nimic din `data/`. Cubit-urile cunosc doar use case-urile.
- `data/` implementează interfața `StoreRepository` definită în `domain/`
  (inversarea dependențelor).
- Doar `injection.dart` cunoaște clasele concrete și le conectează.

## Fluxul datelor (de explicat la prezentare)

Exemplu: deschiderea aplicației → pagina Home.

```
UI                     HomeScreen  ─ BlocBuilder ascultă HomeCubit
 │                         ▲
 │ 1. load()               │ 8. emit(HomeLoaded(feed))  → UI se redesenează
 ▼                         │
Presentation           HomeCubit   ─ emit(HomeLoading) → spinner
 │                         ▲
 │ 2. getHomeFeed()        │ 7. Result: Ok(HomeFeed) sau Err(Failure)
 ▼                         │
Domain                 GetHomeFeed (use case)
 │                         ▲
 │ 3. repository.getHomeFeed()   (interfață)
 ▼                         │
Data                   StoreRepositoryImpl ─ cache? dacă da, returnează imediat
 │                         ▲   6. model.toEntity(); excepție → Failure
 │ 4. fetchFeed()          │
 ▼                         │
                       StoreRemoteDataSourceImpl ─ HomeFeedModel.fromJson(json)
 │                         ▲
 │ 5. GET /v1/feed         │ răspuns HTTP 200 + JSON (decodat în isolate cu compute)
 ▼                         │
Web                    ApiClient (package:http) ⇄ test-api-jlbn.onrender.com
```

Dacă ceva nu merge, fiecare strat traduce eroarea pentru stratul de deasupra:
`SocketException / timeout` → `NetworkException` (Data) → `NetworkFailure` (Domain)
→ `HomeError("...")` (Presentation) → `ErrorView` cu butonul **Try again**.

## Cum sunt îndeplinite cerințele

| Cerință | Implementare |
|---|---|
| Servicii Web REST prin HTTP | `ApiClient` (package `http`): `getJson`, `postJson`, header `Accept: application/json`, timeout, verificarea codului HTTP |
| JSON serialization / deserialization | modelele din `data/models` au `fromJson` (deserializare), `toJson` (serializare) și `toEntity`. Testele verifică *round-trip*-ul `fromJson → toJson → fromJson` |
| Clean Architecture | straturile Presentation / Domain / Data, use case-uri, repository abstract, `Result` + `Failure` |
| Operații asincrone | `async/await`, `Future.wait` (în `GetCatalog`, cererile către `/feed` și `/feed/details` pornesc în paralel), decodarea JSON cu `compute`, debounce la căutare |
| Stări de încărcare și erori | Loading / Success / Empty / Error în fiecare ecran. Erori tratate separat: fără internet, timeout, eroare de server (4xx/5xx), JSON invalid |
| Componente UI reutilizabile | `ProductCard`, `ProductGrid`, `ProductHorizontalList`, `CategorySelector`, `PromoBannerCard`, `FavoriteButton`, `PriceText`, `RatingStars`, `SectionHeader`, `AppNetworkImage`, `AppSearchField`, `DotsIndicator`, `LoadingView`, `ErrorView`, `EmptyView` |
| Același design ca înainte | ecranele din Laboratorul 3 sunt păstrate; s-a schimbat doar sursa datelor |

## Cum demonstrezi stările

- **Loading** – la pornire sau cu butonul ⟳ de pe Home.
- **Success** – după răspunsul serverului.
- **Error** – pornește modul avion pe emulator sau telefon și apasă ⟳. Apare
  „No internet connection” cu butonul **Try again**.
- **Empty** – pe Discover alegi categoria **Men** (API-ul nu trimite categoria
  produselor, așa că toate primesc categoria selectată implicit, *Women*) sau cauți
  un text inexistent.

## Observații

- API-ul oferă doar operații **GET**. `ApiClient.postJson` (transmiterea datelor,
  cu body serializat prin `toJson` + `jsonEncode`) este pregătit, dar serverul nu are
  un endpoint pentru POST. De aceea favoritele se păstrează local, în `FavoritesCubit`.
  Favoritul inițial vine de la server (`actions.isFavorite`).
- `/feed/details` conține detaliile complete doar pentru un produs (*Sportwear Set*).
  Pentru celelalte produse, use case-ul `GetProductDetails` construiește o pagină
  simplificată din datele de la `/feed`.
- Răspunsurile sunt păstrate în cache în memorie. Mai multe ecrane care cer aceleași
  date în același timp declanșează o singură cerere HTTP. Butonul ⟳ ignoră cache-ul.
