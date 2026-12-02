// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get signInTitle => 'Iniciar sesión';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get userLabel => 'Usuario';

  @override
  String get emailHint => 'nombre@ejemplo.com';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get passwordHint => '••••••••';

  @override
  String get signInCta => 'Iniciar sesión';

  @override
  String get newUser => 'Soy un usuario nuevo.';

  @override
  String get newUserLink => 'Iniciar sesión';

  @override
  String get backTooltip => 'Volver';

  @override
  String get errors_required => 'Este campo es obligatorio';

  @override
  String get errors_invalidEmail => 'Ingresa un correo válido';

  @override
  String get welcomeUser => '¡Hola!';

  @override
  String get transactions => 'Transacciones';

  @override
  String get seeAll => 'Ver todas';

  @override
  String get sent => 'Enviar';

  @override
  String get send => 'Enviar';

  @override
  String get deposit => 'Deposito';

  @override
  String get monetary => 'Monetaria';

  @override
  String get receive => 'Recibir';

  @override
  String get loan => 'Prestar';

  @override
  String get topup => 'Recargar';

  @override
  String get home => 'Inicio';

  @override
  String get myCards => 'Mis tarjetas';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get settings => 'Configuración';

  @override
  String get entertainment => 'Entretenimiento';

  @override
  String get music => 'Música';

  @override
  String get transaction => 'Transacción';

  @override
  String get grocery => 'Abarrotes';

  @override
  String get expiryDate => 'Expira';

  @override
  String get back => 'Regresar';

  @override
  String get noBackPage => 'No hay  página anterior';

  @override
  String get logout => 'Cerrar Sesión';

  @override
  String get sure => 'Estas seguro de cerrar la sesión?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get exit => 'Salir';

  @override
  String get closed => 'Sesión Cerrada';

  @override
  String get myProfile => 'Mi Perfil';

  @override
  String get contactus => 'Contáctanos';

  @override
  String get security => 'Seguridad';

  @override
  String get changePassword => 'Cambiar contraseña';

  @override
  String get privatePolicy => 'Política de Privacidad';

  @override
  String get biometric => 'Biometría';

  @override
  String get biometricEnable => 'Biometría Habilitada';

  @override
  String get biometricDisabled => 'Biometría Deshabilitada';

  @override
  String get language => 'Idioma';

  @override
  String get languageSettings => 'Configuración de Idioma';

  @override
  String get profilePage => 'Página de Perfil';

  @override
  String get contactPage => 'Página de contacto';

  @override
  String get searchLanguage => 'Buscar idioma';

  @override
  String get general => 'General';

  @override
  String get english => 'Inglés';

  @override
  String get spanish => 'Español';

  @override
  String get transfer => 'Transferir';

  @override
  String get thirdParty => 'Terceros';

  @override
  String get ach => 'ACH';

  @override
  String get international => 'Internacional';

  @override
  String get originAccount => 'Cuenta Origen';

  @override
  String get checkingAccount => 'Cuenta Monetaria';

  @override
  String get savingsAccount => 'Cuenta de Ahorros';

  @override
  String get destContact => 'Seleccionar Contacto';

  @override
  String get amount => 'Monto';

  @override
  String get enterAmount => 'Ingrese Monto';

  @override
  String get note => 'Nota';

  @override
  String get optionalNote => 'Nota Opcional';

  @override
  String get selectBank => 'Seccione Banco';

  @override
  String get accountNumber => 'Número de Cuenta';

  @override
  String get enterAccount => 'Ingrese Número de Cuenta';

  @override
  String get country => 'País';

  @override
  String get refresh => 'Actualizar';

  @override
  String get swiftCode => 'Código SWIFT';

  @override
  String get enterSwift => 'Ingrese código SWIFT';

  @override
  String get transferCta => 'Transferencia';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get noResults => 'No se encontraron resultados';

  @override
  String welcomeUserMale(Object name) {
    return '¡Hola, Sr. $name!';
  }

  @override
  String welcomeUserFemale(Object name) {
    return '¡Hola, Sra. $name!';
  }

  @override
  String get unitedStates => 'Estados Unidos';

  @override
  String get spain => 'España';

  @override
  String get canada => 'Canadá';

  @override
  String get receiveHint =>
      'Comparte estos datos para recibir una transferencia.';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Número de cuenta copiado';

  @override
  String get noAccounts => 'No tienes cuentas disponibles.';

  @override
  String get sendTransfer => 'Enviar transferencia';

  @override
  String get transferDone => 'Transferencia realizada';

  @override
  String get invalidAmount => 'Ingresa un monto válido';

  @override
  String get invalidAccount => 'Ingresa el número de cuenta de destino';

  @override
  String get feeInfo =>
      'Comisión: 1 % en transferencias a terceros desde Q 500.00 (máximo Q 50.00). Por debajo de Q 500.00 y entre tus cuentas no se cobra.';

  @override
  String transferDoneWithFee(Object fee) {
    return 'Transferencia realizada. Comisión cobrada: Q $fee';
  }

  @override
  String get favorites => 'Favoritas';

  @override
  String get saveAsFavorite => 'Guardar como favorita';

  @override
  String get favoriteAliasHint => 'Alias (ej. Mamá)';

  @override
  String get favoriteSave => 'Guardar';

  @override
  String get favoriteSaved => 'Cuenta guardada en favoritas';

  @override
  String get favoriteRemoved => 'Favorita eliminada';

  @override
  String get invalidAlias => 'Ingresa un alias (máximo 30 caracteres)';

  @override
  String get transferNotifTitle => 'Transferencia realizada';

  @override
  String transferNotifBody(Object account, Object amount) {
    return 'Enviaste Q $amount a la cuenta $account.';
  }

  @override
  String transferNotifBodyFee(Object account, Object amount, Object fee) {
    return 'Enviaste Q $amount a la cuenta $account. Comisión: Q $fee.';
  }

  @override
  String get assistantTitle => 'Asistente';

  @override
  String get assistantGreeting =>
      'Hola, soy tu asistente. Escríbeme lo que necesitas o elige una opción con los botones. No muevo dinero sin que tú lo confirmes.';

  @override
  String get assistantOptionBalance => 'Consultar saldo';

  @override
  String get assistantOptionTransfer => 'Hacer una transferencia';

  @override
  String get assistantOptionFavorites => 'Mis cuentas favoritas';

  @override
  String get assistantOptionHelp => '¿Qué puedes hacer?';

  @override
  String assistantHelp(Object limit) {
    return 'Puedo mostrarte tus saldos y tus cuentas favoritas, calcular comisiones y preparar una transferencia. Entiendo texto libre o puedes usar los botones. Siempre te pido confirmación antes de mover dinero. Para montos mayores a Q $limit, usa el formulario de transferencias o visita tu agencia.';
  }

  @override
  String assistantBalanceLine(Object account, Object balance, Object type) {
    return '$type $account: Q $balance';
  }

  @override
  String assistantFavoriteLine(Object account, Object alias) {
    return '$alias · $account';
  }

  @override
  String get assistantNoFavorites =>
      'Aún no tienes cuentas favoritas. Puedes guardarlas con la estrella en el formulario de transferencias.';

  @override
  String get assistantAskDestination =>
      '¿A quién quieres transferir? Elige una favorita u otra cuenta.';

  @override
  String get assistantOtherAccount => 'Otra cuenta';

  @override
  String get assistantAskDestinationNumber =>
      'Escribe el número de cuenta de destino (solo dígitos).';

  @override
  String get assistantInvalidNumber =>
      'Ese número no es válido. Usa entre 6 y 20 dígitos, sin letras ni espacios.';

  @override
  String get assistantAskSource => '¿Desde qué cuenta quieres enviar?';

  @override
  String assistantAskAmount(Object limit) {
    return '¿Cuánto quieres enviar? El asistente permite hasta Q $limit.';
  }

  @override
  String get assistantInvalidAmount =>
      'Escribe un monto válido: mayor que 0 y con hasta 2 decimales.';

  @override
  String assistantAmountTooHigh(Object limit) {
    return 'Por seguridad, el asistente no procesa montos mayores a Q $limit.';
  }

  @override
  String assistantSummary(Object amount, Object destination, Object source) {
    return 'Vas a enviar Q $amount desde la cuenta $source a $destination. Desde Q 500.00 a terceros se cobra una comisión del 1 % (máximo Q 50.00). ¿Confirmas?';
  }

  @override
  String get assistantConfirm => 'Confirmar';

  @override
  String get assistantCancelled =>
      'Listo, cancelé la operación. No se movió dinero.';

  @override
  String assistantTransferDone(Object balance) {
    return 'Transferencia realizada. El nuevo saldo de tu cuenta de origen es Q $balance.';
  }

  @override
  String assistantTransferDoneFee(Object balance, Object fee) {
    return 'Transferencia realizada. El nuevo saldo de tu cuenta de origen es Q $balance. Comisión cobrada: Q $fee.';
  }

  @override
  String assistantTransferFailed(Object reason) {
    return 'No se pudo completar: $reason Puedes intentar de nuevo o cancelar.';
  }

  @override
  String get assistantEscalate =>
      'Esto necesita ayuda de una persona. Usa el formulario de transferencias o comunícate con tu agencia. No se movió dinero.';

  @override
  String get assistantInputHint => 'Escribe aquí';

  @override
  String get assistantSend => 'Enviar';

  @override
  String get errInsufficientFunds =>
      'Saldo insuficiente: el monto más la comisión supera tu saldo.';

  @override
  String get errSourceNotFound => 'La cuenta de origen no existe.';

  @override
  String get errDestNotFound => 'La cuenta de destino no existe.';

  @override
  String get errNotOwner => 'La cuenta de origen no te pertenece.';

  @override
  String get errSameAccount =>
      'La cuenta de origen y la de destino son la misma.';

  @override
  String get errCurrencyMismatch => 'Las cuentas deben tener la misma moneda.';

  @override
  String get errAmountInvalid => 'El monto no es válido.';

  @override
  String get errAmountPositive => 'El monto debe ser mayor que cero.';

  @override
  String get errAmountDecimals => 'El monto admite como máximo 2 decimales.';

  @override
  String get errAmountMax =>
      'El monto máximo por transferencia es Q 50,000.00.';

  @override
  String get errNoteInvalid => 'La nota no es válida.';

  @override
  String get errOperationInvalid =>
      'No se pudo identificar la operación. Inténtalo de nuevo.';

  @override
  String get errOperationConflict =>
      'Esta operación ya se usó con otros datos. Inicia una transferencia nueva.';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Usar la del sistema';

  @override
  String get themeHint =>
      'Con la opción del sistema, la app se ve oscura o clara según la configuración de tu teléfono.';

  @override
  String get assistantAiHint =>
      'Escribe tu consulta, por ejemplo: ¿cuánto tengo?';

  @override
  String get assistantAiUnavailable =>
      'El asistente con IA no está disponible ahora. Puedes usar los botones. No se movió dinero.';
}
