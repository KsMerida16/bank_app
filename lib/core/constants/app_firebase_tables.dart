abstract class AppFirebaseCollections {
  static final String users = "users";
  static final String accounts = "accounts";
  static final String movements = "movs";
  static final String cards = "cards";
  static final String catalogs = "catalogs";
  static final String favorites = "favorites";
}

abstract class AppFirebaseKeys {
  static final String usersEmailKey = 'email';
  static final String accountsKey = 'user_id';
  static final String movementsKey = 'user_id';
  static final String movementsProductKey = 'product_id';
  static final String cardsKey = 'user_id';
  static final String catalogsKey = 'table';
}

abstract class AppFirebasePaginationConstants {
  static final int defaultLimit = 10;
}
