# GemStore – Laboratorul 3 (Flutter)

Aplicație Flutter care folosește **State Management cu BLoC/Cubit** (`flutter_bloc`)
și **programare asincronă** pentru încărcarea datelor dintr-un fișier JSON inclus
în proiect (`assets/data/lab_v1.json`).

## Cum se rulează

Arhiva conține doar codul sursă (`lib/`, `assets/`, `test/`, `pubspec.yaml`).
Folderele de platformă (`android/`, `ios/` etc.) se generează cu o singură comandă:

```bash
cd gemstore
flutter create . --platforms=android,ios   # generează doar fișierele lipsă, nu suprascrie codul
flutter pub get
flutter run
```

În Android Studio: **File → Open** → folderul `gemstore`. Apoi rulezi `flutter create .`
în terminalul din Android Studio și apeși Run.

> Imaginile se încarcă de pe internet (Unsplash / Iconify), așa că emulatorul
> trebuie să aibă conexiune la internet. Pentru un build `release` pe Android, adaugă
> `<uses-permission android:name="android.permission.INTERNET"/>` în
> `android/app/src/main/AndroidManifest.xml` (în modul debug permisiunea există deja).

Testele rulează cu `flutter test`.

## Structura proiectului

```
lib/
├── main.dart                     # punctul de intrare
├── app.dart                      # MaterialApp + furnizarea cubit-urilor (MultiBlocProvider)
├── core/                         # temă, culori, formatare preț, excepții
├── data/
│   ├── models/                   # Product, Category, HomeData, ProductDetails, Review…
│   ├── datasources/              # StoreLocalDataSource – citește JSON-ul asincron
│   └── repositories/             # StoreRepository – cache, tratarea erorilor
├── logic/                        # state management (Cubit)
│   ├── home/                     # HomeCubit + stări sealed: Loading/Loaded/Empty/Error
│   ├── catalog/                  # CatalogCubit – căutare, filtrare, sortare
│   ├── favorites/                # FavoritesCubit – adăugare/eliminare din favorite
│   ├── product_details/          # ProductDetailsCubit – culoare, mărime, descriere
│   ├── navigation/               # NavigationCubit – tab-ul activ
│   └── store_actions.dart        # reîncărcarea datelor pentru toate ecranele
└── presentation/
    ├── shell/                    # ecranul cu bara de navigare de jos
    ├── screens/                  # Home, Discover, Favorites, ProductDetails
    └── widgets/                  # componente UI reutilizabile
```

## Cum sunt îndeplinite cerințele

| Cerință | Implementare |
|---|---|
| Package de state management | `flutter_bloc` (Cubit): `HomeCubit`, `CatalogCubit`, `FavoritesCubit`, `ProductDetailsCubit`, `NavigationCubit` |
| Date în JSON, încărcate asincron | `StoreLocalDataSource.loadJson()` folosește `rootBundle.loadString` și decodează JSON-ul într-un isolate separat cu `compute()`. O întârziere artificială (900 ms) face vizibilă starea Loading |
| Modelarea datelor | clase imutabile cu `fromJson` și `Equatable`, cu parsare defensivă (`json_utils.dart`) |
| Stările Loading / Success / Empty / Error | `HomeState` (clase `sealed`) și `CatalogStatus` (`initial`, `loading`, `success`, `empty`, `error`); fiecare stare are propriul ecran (`LoadingView`, `ErrorView`, `EmptyView`) |
| Căutare | câmp de căutare pe Discover, cu debounce de 300 ms (`Timer`) în `CatalogCubit.search` |
| Filtrare | după categorie (din JSON) și după interval de preț (bottom sheet „Filter”) |
| Sortare | recomandat, preț crescător/descrescător, nume A–Z / Z–A |
| Favorite | butonul inimă pe fiecare card și pe pagina de detalii; tab-ul Favorites cu badge. Produsul `p003` pornește ca favorit (`actions.isFavorite` din JSON) |
| Pagina de detalii | `ProductDetailsScreen` – galerie, rating, culori, mărimi (cele indisponibile sunt tăiate), descriere expandabilă, recenzii, produse similare, „Add To Cart” |
| Componente reutilizabile | `ProductCard`, `ProductGrid`, `ProductHorizontalList`, `CategorySelector`, `PromoBannerCard`, `FavoriteButton`, `PriceText`, `RatingStars`, `SectionHeader`, `AppNetworkImage`, `AppSearchField`, `DotsIndicator`, `LoadingView`, `ErrorView`, `EmptyView` |

## Cum demonstrezi stările la predare

- **Loading** – apare la pornire și la fiecare reîncărcare.
- **Success** – lista de produse după încărcare.
- **Empty** – pe Discover alegi categoria **Men** (în JSON toate produsele sunt în
  categoria selectată implicit, *Women*), cauți un text inexistent sau deschizi
  Favorites fără favorite.
- **Error** – pe Home, meniul ⋮ → **Simulate error**. Butonul **Try again**
  reîncarcă datele.

## Observații despre date

- Produsele din JSON nu au câmp de categorie. De aceea primesc categoria marcată
  `"selected": true` (Women). Dacă adaugi `"categoryId": "men"` la un produs în JSON,
  acesta apare automat la categoria Men.
- Catalogul este format din toate produsele unice din fișier: `featureProducts`,
  `recommended`, produsul de pe `productPage` și `similarProducts` (8 produse).
- Doar `p003` are detalii complete în JSON. Celelalte produse afișează o pagină
  de detalii simplificată: imagine, preț și produse similare.
