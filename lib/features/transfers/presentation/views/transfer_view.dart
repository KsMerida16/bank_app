import 'package:bank_app/core/accounts/domain/entities/account.dart';
import 'package:bank_app/core/navigation/router.dart';
import 'package:bank_app/features/dashboard/presentation/state/dashboard_notifier.dart';
import 'package:bank_app/features/dashboard/presentation/state/dashboard_state.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_request.dart';
import 'package:bank_app/features/transfers/presentation/state/transfer_notifier.dart';
import 'package:bank_app/l10n/app_localizations.dart';
import 'package:bank_app/theme/colors_scope.dart';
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

  @override
  void dispose() {
    _accountController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<Account> _accounts() =>
      ref.read(dashboardNotifierProvider).mapOrNull(loaded: (s) => s.accounts) ??
      const [];

  Future<void> _submit(AppLocalizations t) async {
    final source = _source ?? _accounts().firstOrNull;
    final amount =
        double.tryParse(_amountController.text.trim().replaceAll(',', '.'));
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

    await ref.read(transferNotifierProvider.notifier).submit(
          TransferRequest(
            fromAccountNumber: source!.accountNumber,
            toAccountNumber: dest,
            amount: amount!,
            note: _noteController.text.trim(),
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

    ref.listen<TransferState>(transferNotifierProvider, (_, next) {
      if (next is TransferSuccess) {
        ref.read(dashboardNotifierProvider.notifier).refreshDashboard();
        final fee = next.receipt.fee;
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

    final serverError = state is TransferError ? state.message : null;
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
              dropdownColor: const Color(0xFF1A1F38),
              style: const TextStyle(color: Colors.white),
              iconEnabledColor: Colors.white,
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
          _field(t.enterAccount, _accountController, TextInputType.number),
          _title(t.amount),
          _field(
            t.enterAmount,
            _amountController,
            const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 8),
          Text(
            t.feeInfo,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          _title(t.note),
          _field(t.optionalNote, _noteController, TextInputType.text),
          if (_formError != null || serverError != null) ...[
            const SizedBox(height: 16),
            Text(
              _formError ?? serverError!,
              style: const TextStyle(color: Colors.redAccent),
            ),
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
                  : const Icon(Icons.send, color: Colors.white),
              label: Text(
                t.sendTransfer,
                style: const TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0066FF),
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
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      );

  Widget _box(Widget child) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1F38),
          borderRadius: BorderRadius.circular(12),
        ),
        child: child,
      );

  Widget _field(String hint, TextEditingController ctrl, TextInputType type) =>
      TextField(
        controller: ctrl,
        keyboardType: type,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white38),
          filled: true,
          fillColor: const Color(0xFF1A1F38),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      );
}