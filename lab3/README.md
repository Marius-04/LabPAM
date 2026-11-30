# GemStore - Laborator 3 (Flutter + BLoC/Cubit)

State management cu `flutter_bloc` (Cubit), date încărcate asincron din `assets/data/gemstore.json`.

## Structură
- `lib/data/models` - modele (Product, ProductDetails, Promo, StoreData, CartLine)
- `lib/data/repositories` - `StoreRepository` + `AssetStoreRepository` (încărcare asincronă JSON)
- `lib/logic` - `StoreCubit` (Loading / Success / Empty / Error, căutare, filtrare, sortare), `FavoritesCubit`, `CartCubit`
- `lib/presentation/screens` - Home, Shop, Favorites, Cart, Product details
- `lib/presentation/widgets` - componente reutilizabile (ProductCard, NetImage, state views etc.)
- `test/widget_test.dart` - teste pentru Cubit-uri

## Rulare
```
flutter create --platforms=android,ios --project-name gemstore_lab3 .
flutter pub get
flutter run
```
Imaginile se încarcă de pe internet (URL-uri din JSON), deci emulatorul trebuie să aibă internet.
