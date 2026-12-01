/// Cuenta de destino guardada por el cliente para transferir más rápido.
/// El número de cuenta es la identidad: no puede haber dos favoritas con el
/// mismo número.
class FavoriteAccount {
  const FavoriteAccount({required this.alias, required this.accountNumber});

  final String alias;
  final String accountNumber;

  @override
  bool operator ==(Object other) =>
      other is FavoriteAccount &&
      other.alias == alias &&
      other.accountNumber == accountNumber;

  @override
  int get hashCode => Object.hash(alias, accountNumber);
}
