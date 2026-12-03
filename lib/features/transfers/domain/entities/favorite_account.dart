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
