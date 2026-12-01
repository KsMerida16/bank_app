import 'package:bank_app/core/accounts/domain/entities/account.dart';
import 'package:bank_app/core/errors/failure_text.dart';
import 'package:bank_app/core/navigation/router.dart';
import 'package:bank_app/core/utils/operation_id.dart';
import 'package:bank_app/features/dashboard/presentation/state/dashboard_notifier.dart';
import 'package:bank_app/features/dashboard/presentation/state/dashboard_state.dart';
import 'package:bank_app/features/transfers/domain/entities/favorite_account.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_request.dart';
import 'package:bank_app/features/transfers/domain/use_cases/save_favorite_use_case.dart';
import 'package:bank_app/features/transfers/presentation/state/favorites_notifier.dart';
import 'package:bank_app/features/transfers/presentation/helpers/transfer_notifications.dart';
import 'package:bank_app/features/transfers/presentation/state/transfer_notifier.dart';
import 'package:bank_app/l10n/app_localizations.dart';
import 'package:bank_app/theme/colors_scope.dart';
import 'package:bank_app/theme/theme_helpers.dart';
import 'package:bank_app/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TransferPage extends ConsumerStatefulWidget {
  const TransferPage({super.key});

  @override
  ConsumerState<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends ConsumerState<TransferPage> {
  final _accountController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  Account? _source;
  String? _formError;

  /// Identificador de idempotencia de la transferencia en curso. Se conserva
  /// entre reintentos y se renueva solo cuando la transferencia se completa.
  String? _operationId;

  @override
  void dispose() {
    _accountController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<Account> _accounts() =>
      ref
          .read(dashboardNotifierProvider)
          .mapOrNull(loaded: (s) => s.accounts) ??
      const [];

  Future<String?> _askAlias(AppLocalizations t) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t.saveAsFavorite),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: SaveFavoriteUseCase.maxAliasLength,
          decoration: InputDecoration(hintText: t.favoriteAliasHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(t.favoriteSave),
          ),
        ],
      ),
    );
  }

  Future<void> _saveFavorite(AppLocalizations t) async {
    final number = _accountController.text.trim();
    if (number.isEmpty) {
      setState(() => _formError = t.invalidAccount);
      return;
    }
    final alias = await _askAlias(t);
    if (alias == null || !mounted) return;
    if (alias.isEmpty) {
      setState(() => _formError = t.invalidAlias);
      return;
    }
    final ok = await ref
        .read(favoritesNotifierProvider.notifier)
        .add(alias, number);
    if (!mounted) return;
    setState(() => _formError = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? t.favoriteSaved
              : (ref.read(favoritesNotifierProvider).error ?? t.invalidAccount),
        ),
      ),
    );
  }

  Future<void> _removeFavorite(
    FavoriteAccount favorite,
    AppLocalizations t,
  ) async {
    final ok = await ref
        .read(favoritesNotifierProvider.notifier)
        .remove(favorite.accountNumber);
    if (!mounted || !ok) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(t.favoriteRemoved)));
  }

  Future<void> _submit(AppLocalizations t) async {
    final source = _source ?? _accounts().firstOrNull;
    final amount = double.tryParse(
      _amountController.text.trim().replaceAll(',', '.'),
    );
    final dest = _accountController.text.trim();

    String? error;
    if (source == null) {
      error = t.noAccounts;
    } else if (dest.isEmpty) {
      error = t.invalidAccount;
    } else if (amount == null || amount <= 0) {
      error = t.invalidAmount;
    }
    setState(() => _formError = error);
    if (error != null) return;

    _operationId ??= generateOperationId();
    await ref
        .read(transferNotifierProvider.notifier)
        .submit(
          TransferRequest(
            fromAccountNumber: source!.accountNumber,
            toAccountNumber: dest,
            amount: amount!,
            note: _noteController.text.trim(),
            operationId: _operationId,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorsScope.of(context);
    final t = AppLocalizations.of(context)!;
    final accounts = _accounts();
    final source = _source ?? accounts.firstOrNull;
    final state = ref.watch(transferNotifierProvider);
    final favorites = ref.watch(favoritesNotifierProvider).items;
    final destination = _accountController.text.trim();
    final isFavorite = favorites.any((f) => f.accountNumber == destination);

    ref.listen<TransferState>(transferNotifierProvider, (_, next) {
      if (next is TransferSuccess) {
        _operationId = null;
        ref.read(dashboardNotifierProvider.notifier).refreshDashboard();
        final fee = next.receipt.fee;
        final sentAmount =
            double.tryParse(
              _amountController.text.trim().replaceAll(',', '.'),
            ) ??
            0;
        notifyTransferDone(
          ref,
          t,
          amount: sentAmount,
          destination: _accountController.text,
          fee: fee,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              fee > 0
                  ? t.transferDoneWithFee(fee.toStringAsFixed(2))
                  : t.transferDone,
            ),
          ),
        );
        context.goNamed(Routes.dashboard);
      }
    });

    final serverError = state is TransferError
        ? localizedFailureMessage(
            t,
            reason: state.reason,
            fallback: state.message,
          )
        : null;
    final loading = state is TransferLoading;

    return Scaffold(
      backgroundColor: c.background,
      appBar: CustomAppBar(
        title: t.transfer,
        onPressed: () => context.goNamed(Routes.dashboard),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _title(t.originAccount),
          _box(
            DropdownButton<Account>(
              value: source,
              isExpanded: true,
              underline: const SizedBox(),
              dropdownColor: cardFill(context),
              style: TextStyle(color: c.textPrimary),
              iconEnabledColor: c.textPrimary,
              items: [
                for (final a in accounts)
                  DropdownMenuItem(
                    value: a,
                    child: Text(
                      '${a.accountType} · ${a.accountNumber} · '
                      '${a.accountBalance.toStringAsFixed(2)}',
                    ),
                  ),
              ],
              onChanged: loading ? null : (a) => setState(() => _source = a),
            ),
          ),
          _title(t.accountNumber),
          _field(
            t.enterAccount,
            _accountController,
            TextInputType.number,
            onChanged: (_) => setState(() {}),
            suffix: IconButton(
              tooltip: t.saveAsFavorite,
              icon: Icon(
                isFavorite ? Icons.star : Icons.star_border,
                color: Colors.amber,
              ),
              onPressed: loading || isFavorite ? null : () => _saveFavorite(t),
            ),
          ),
          if (favorites.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              t.favorites,
              style: TextStyle(color: c.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                for (final favorite in favorites)
                  InputChip(
                    avatar: const Icon(
                      Icons.star,
                      size: 16,
                      color: Colors.amber,
                    ),
                    label: Text(
                      favorite.alias,
                      style: TextStyle(color: c.textPrimary),
                    ),
                    backgroundColor: cardFill(context),
                    side: BorderSide.none,
                    deleteIconColor: c.textSecondary,
                    onPressed: loading
                        ? null
                        : () => setState(
                            () => _accountController.text =
                                favorite.accountNumber,
                          ),
                    onDeleted: loading
                        ? null
                        : () => _removeFavorite(favorite, t),
                  ),
              ],
            ),
          ],
          _title(t.amount),
          _field(
            t.enterAmount,
            _amountController,
            const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 8),
          Text(
            t.feeInfo,
            style: TextStyle(color: c.textSecondary, fontSize: 12),
          ),
          _title(t.note),
          _field(t.optionalNote, _noteController, TextInputType.text),
          if (_formError != null || serverError != null) ...[
            const SizedBox(height: 16),
            Text(_formError ?? serverError!, style: TextStyle(color: c.error)),
          ],
          const SizedBox(height: 30),
          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed: loading ? null : () => _submit(t),
              icon: loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.send, color: c.onPrimary),
              label: Text(t.sendTransfer, style: TextStyle(color: c.onPrimary)),
              style: ElevatedButton.styleFrom(
                backgroundColor: c.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 18),
    child: Text(
      text,
      style: TextStyle(
        color: AppColorsScope.of(context).textSecondary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    ),
  );

  Widget _box(Widget child) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: cardFill(context),
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );

  Widget _field(
    String hint,
    TextEditingController ctrl,
    TextInputType type, {
    Widget? suffix,
    ValueChanged<String>? onChanged,
  }) => TextField(
    controller: ctrl,
    keyboardType: type,
    onChanged: onChanged,
    style: TextStyle(color: AppColorsScope.of(context).textPrimary),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppColorsScope.of(context).textMuted),
      suffixIcon: suffix,
      filled: true,
      fillColor: cardFill(context),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
