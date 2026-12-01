import 'package:bank_app/l10n/app_localizations.dart';

/// Devuelve el mensaje de un error de negocio en el idioma de la app.
///
/// El backend envía un `reason` estable; si no hay traducción para ese motivo
/// (o no hay motivo) se muestra [fallback], el mensaje original.
String localizedFailureMessage(
  AppLocalizations t, {
  String? reason,
  required String fallback,
}) {
  switch (reason) {
    case 'insufficient_funds':
      return t.errInsufficientFunds;
    case 'source_not_found':
      return t.errSourceNotFound;
    case 'dest_not_found':
      return t.errDestNotFound;
    case 'not_owner':
      return t.errNotOwner;
    case 'same_account':
      return t.errSameAccount;
    case 'currency_mismatch':
      return t.errCurrencyMismatch;
    case 'amount_invalid':
      return t.errAmountInvalid;
    case 'amount_positive':
      return t.errAmountPositive;
    case 'amount_decimals':
      return t.errAmountDecimals;
    case 'amount_max':
      return t.errAmountMax;
    case 'note_invalid':
      return t.errNoteInvalid;
    case 'operation_invalid':
      return t.errOperationInvalid;
    case 'operation_conflict':
      return t.errOperationConflict;
    default:
      return fallback;
  }
}
