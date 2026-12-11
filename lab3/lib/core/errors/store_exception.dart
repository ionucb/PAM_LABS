/// Eroare "prietenoasa" care poate fi afisata direct utilizatorului.
class StoreException implements Exception {
  const StoreException(this.message);

  final String message;

  @override
  String toString() => message;
}
