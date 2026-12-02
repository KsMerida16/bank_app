import 'package:bank_app/core/errors/failure_text.dart';
import 'package:bank_app/core/navigation/router.dart';
import 'package:bank_app/core/utils/plain_text.dart';
import 'package:bank_app/core/utils/mask.dart';
import 'package:bank_app/features/dashboard/presentation/state/dashboard_notifier.dart';
import 'package:bank_app/features/dashboard/presentation/state/dashboard_state.dart';
import 'package:bank_app/features/transfers/domain/assistant/assistant_models.dart';
import 'package:bank_app/features/transfers/presentation/helpers/transfer_notifications.dart';
import 'package:bank_app/features/transfers/presentation/state/assistant_controller.dart';
import 'package:bank_app/features/transfers/presentation/state/favorites_notifier.dart';
import 'package:bank_app/l10n/app_localizations.dart';
import 'package:bank_app/theme/colors_scope.dart';
import 'package:bank_app/widgets/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Asistente: botones para consultar saldos, ver favoritas y transferir, y una
/// caja de texto libre atendida por IA. Siempre confirma antes de mover dinero.
class AssistantPage extends ConsumerStatefulWidget {
  const AssistantPage({super.key});

  @override
  ConsumerState<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends ConsumerState<AssistantPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  String _messageText(AssistantMessage m, AppLocalizations t) {
    final p = m.params;
    final limit = AssistantController.maxAmount.toStringAsFixed(2);
    switch (m.kind) {
      case AssistantMessageKind.greeting:
        return t.assistantGreeting;
      case AssistantMessageKind.help:
        return t.assistantHelp(limit);
      case AssistantMessageKind.accountBalance:
        return t.assistantBalanceLine(
          p['type'] ?? '',
          p['account'] ?? '',
          p['balance'] ?? '',
        );
      case AssistantMessageKind.noAccounts:
        return t.noAccounts;
      case AssistantMessageKind.favoriteLine:
        return t.assistantFavoriteLine(p['alias'] ?? '', p['account'] ?? '');
      case AssistantMessageKind.noFavorites:
        return t.assistantNoFavorites;
      case AssistantMessageKind.askDestination:
        return t.assistantAskDestination;
      case AssistantMessageKind.askDestinationNumber:
        return t.assistantAskDestinationNumber;
      case AssistantMessageKind.invalidNumber:
        return t.assistantInvalidNumber;
      case AssistantMessageKind.askSource:
        return t.assistantAskSource;
      case AssistantMessageKind.askAmount:
        return t.assistantAskAmount(p['limit'] ?? limit);
      case AssistantMessageKind.invalidAmount:
        return t.assistantInvalidAmount;
      case AssistantMessageKind.amountTooHigh:
        return t.assistantAmountTooHigh(p['limit'] ?? limit);
      case AssistantMessageKind.summary:
        return t.assistantSummary(
          p['amount'] ?? '',
          p['source'] ?? '',
          p['destination'] ?? '',
        );
      case AssistantMessageKind.cancelled:
        return t.assistantCancelled;
      case AssistantMessageKind.transferDone:
        return p['hasFee'] == '1'
            ? t.assistantTransferDoneFee(p['balance'] ?? '', p['fee'] ?? '')
            : t.assistantTransferDone(p['balance'] ?? '');
      case AssistantMessageKind.transferFailed:
        return t.assistantTransferFailed(
          localizedFailureMessage(
            t,
            reason: p['code'],
            fallback: p['reason'] ?? '',
          ),
        );
      case AssistantMessageKind.escalate:
        return t.assistantEscalate;
      case AssistantMessageKind.userAction:
        switch (p['action']) {
          case 'balance':
            return t.assistantOptionBalance;
          case 'transfer':
            return t.assistantOptionTransfer;
          case 'favorites':
            return t.assistantOptionFavorites;
          case 'help':
            return t.assistantOptionHelp;
          case 'other':
            return t.assistantOtherAccount;
          case 'cancel':
            return t.cancel;
          default:
            return '';
        }
      case AssistantMessageKind.aiUnavailable:
        return t.assistantAiUnavailable;
      case AssistantMessageKind.aiText:
        // Dato del modelo: texto plano, sin Markdown.
        return toPlainText(p['text'] ?? '');
      case AssistantMessageKind.userText:
        // Dato del usuario: siempre texto plano.
        return p['text'] ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorsScope.of(context);
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(assistantControllerProvider);
    final controller = ref.read(assistantControllerProvider.notifier);
    final favorites = ref.watch(favoritesNotifierProvider).items;
    final accounts =
        ref
            .watch(dashboardNotifierProvider)
            .mapOrNull(loaded: (s) => s.accounts) ??
        const [];

    ref.listen<AssistantState>(assistantControllerProvider, (prev, next) {
      if (prev?.messages.length != next.messages.length) _scrollToEnd();
      final done = next.lastTransfer;
      if (done != null && !identical(done, prev?.lastTransfer)) {
        ref.read(dashboardNotifierProvider.notifier).refreshDashboard();
        notifyTransferDone(
          ref,
          t,
          amount: done.amount,
          destination: done.destination,
          fee: done.fee,
        );
      }
    });

    final maxWidth = MediaQuery.of(context).size.width * 0.85;

    Widget bubble(AssistantMessage m) {
      final mine = m.fromUser;
      return Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: mine ? c.primary : c.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            _messageText(m, t),
            style: TextStyle(
              fontSize: 16,
              color: mine ? c.onPrimary : c.textPrimary,
            ),
          ),
        ),
      );
    }

    // Puntos animados mientras la IA piensa (como "escribiendo...").
    final aiThinking =
        state.busy &&
        state.messages.isNotEmpty &&
        state.messages.last.kind == AssistantMessageKind.userText;

    Widget option(String label, VoidCallback? onPressed) => ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 16)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      onPressed: state.busy ? null : onPressed,
    );

    Widget inputRow({
      required TextInputType type,
      required void Function(String) onSend,
      int? maxLength,
      String? hint,
    }) => Row(
      children: [
        Expanded(
          child: TextField(
            controller: _input,
            keyboardType: type,
            maxLength: maxLength,
            enabled: !state.busy,
            style: TextStyle(color: c.textPrimary, fontSize: 16),
            decoration: InputDecoration(
              hintText: hint ?? t.assistantInputHint,
              counterText: '',
              filled: true,
              fillColor: c.fieldFill,
            ),
            onSubmitted: (value) {
              onSend(value);
              _input.clear();
            },
          ),
        ),
        IconButton(
          tooltip: t.assistantSend,
          icon: const Icon(Icons.send),
          onPressed: state.busy
              ? null
              : () {
                  onSend(_input.text);
                  _input.clear();
                },
        ),
      ],
    );

    Widget actions() {
      switch (state.step) {
        case AssistantStep.menu:
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              inputRow(
                type: TextInputType.text,
                onSend: controller.askAi,
                maxLength: AssistantController.maxAiMessageLength,
                hint: t.assistantAiHint,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    option(t.assistantOptionBalance, controller.showBalances),
                    option(t.assistantOptionTransfer, controller.startTransfer),
                    option(
                      t.assistantOptionFavorites,
                      controller.showFavorites,
                    ),
                    option(t.assistantOptionHelp, controller.showHelp),
                  ],
                ),
              ),
            ],
          );
        case AssistantStep.pickDestination:
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in favorites)
                option(f.alias, () => controller.chooseFavorite(f)),
              option(t.assistantOtherAccount, controller.chooseOtherAccount),
              option(t.cancel, controller.cancel),
            ],
          );
        case AssistantStep.typeDestination:
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              inputRow(
                type: TextInputType.number,
                onSend: controller.submitDestination,
                maxLength: 20,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: option(t.cancel, controller.cancel),
              ),
            ],
          );
        case AssistantStep.pickSource:
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in accounts)
                option(
                  '${a.accountType} ${maskAccount(a.accountNumber)} · '
                  'Q ${a.accountBalance.toStringAsFixed(2)}',
                  () => controller.chooseSource(a.accountNumber),
                ),
              option(t.cancel, controller.cancel),
            ],
          );
        case AssistantStep.typeAmount:
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              inputRow(
                type: const TextInputType.numberWithOptions(decimal: true),
                onSend: controller.submitAmount,
                maxLength: 12,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: option(t.cancel, controller.cancel),
              ),
            ],
          );
        case AssistantStep.confirm:
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: state.busy ? null : controller.confirm,
                child: Text(t.assistantConfirm),
              ),
              OutlinedButton(
                onPressed: state.busy ? null : controller.cancel,
                child: Text(t.cancel),
              ),
            ],
          );
      }
    }

    return Scaffold(
      backgroundColor: c.background,
      appBar: CustomAppBar(
        title: t.assistantTitle,
        onPressed: () => context.goNamed(Routes.dashboard),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                children: [
                  for (final m in state.messages) bubble(m),
                  if (aiThinking) const _TypingBubble(),
                ],
              ),
            ),
            if (state.busy && !aiThinking) const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: actions(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Burbuja con tres puntos que suben y bajan, como el indicador de
/// "escribiendo" de los chats.
class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColorsScope.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        key: const ValueKey('assistant_typing'),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++)
                  Padding(
                    padding: EdgeInsets.only(right: i < 2 ? 6 : 0),
                    child: _dot(c.textSecondary, i),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _dot(Color color, int index) {
    // Cada punto va desfasado un tercio del ciclo.
    final t = (_controller.value + (2 - index) / 3) % 1.0;
    final wave = t < 0.5 ? t * 2 : (1 - t) * 2; // 0 -> 1 -> 0
    return Transform.translate(
      offset: Offset(0, -5 * wave),
      child: Opacity(
        opacity: 0.35 + 0.65 * wave,
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
