import 'package:bank_app/core/accounts/domain/entities/account.dart';
import 'package:bank_app/core/errors/error_mapper.dart';
import 'package:bank_app/core/logging/app_logger.dart';
import 'package:bank_app/core/utils/mask.dart';
import 'package:bank_app/core/utils/operation_id.dart';
import 'package:bank_app/features/dashboard/presentation/state/dashboard_notifier.dart';
import 'package:bank_app/features/dashboard/presentation/state/dashboard_state.dart';
import 'package:bank_app/features/transfers/di/transfers_providers.dart';
import 'package:bank_app/features/transfers/domain/assistant/assistant_models.dart';
import 'package:bank_app/features/transfers/domain/entities/favorite_account.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_receipt.dart';
import 'package:bank_app/features/transfers/domain/entities/transfer_request.dart';
import 'package:bank_app/features/transfers/presentation/state/favorites_notifier.dart';
import 'package:flutter_riverpod/legacy.dart';

final assistantControllerProvider =
    StateNotifierProvider.autoDispose<AssistantController, AssistantState>(
      (ref) => AssistantController(
        loadAccounts: () =>
            ref
                .read(dashboardNotifierProvider)
                .mapOrNull(loaded: (s) => s.accounts) ??
            const [],
        loadFavorites: () => ref.read(favoritesNotifierProvider).items,
        transfer: (request) => ref.read(transferFundsUseCaseProvider)(request),
        ask: ref.read(assistantAiProvider),
      ),
    );

/// Asistente de transferencias con dos entradas:
/// - Flujo guiado (workflow): el código define los pasos y el usuario solo
///   elige opciones o escribe un dato que se valida.
/// - Texto libre ([askAi]): un modelo de lenguaje en el servidor entiende la
///   consulta y elige herramientas (tipo MCP). Solo puede *preparar* una
///   transferencia; la app la valida otra vez y el usuario la confirma.
///
/// Límites (defensa en capas):
/// - L1: nunca se transfiere sin que el usuario confirme el resumen.
/// - L2: lo escrito por el usuario es un dato, nunca una instrucción.
/// - E1: montos mayores a [maxAmount] se derivan a una persona/al formulario.
/// - E2: tras [maxFailedAttempts] fallos seguidos se detiene y se deriva.
/// El servidor (Cloud Function) valida de nuevo todo, incluida la comisión.
class AssistantController extends StateNotifier<AssistantState> {
  AssistantController({
    required List<Account> Function() loadAccounts,
    required List<FavoriteAccount> Function() loadFavorites,
    required Future<TransferReceipt> Function(TransferRequest) transfer,
    AskAssistant? ask,
    String Function()? generateId,
  }) : _loadAccounts = loadAccounts,
       _ask = ask,
       _loadFavorites = loadFavorites,
       _transfer = transfer,
       _generateId = generateId ?? generateOperationId,
       super(const AssistantState());

  static const double maxAmount = 5000;
  static const int maxFailedAttempts = 2;
  static const int maxAiMessageLength = 300;
  static const int _maxAiHistory = 10;
  static const int _maxEchoLength = 40;
  static final _accountPattern = RegExp(r'^[0-9]{6,20}$');
  static final _amountPattern = RegExp(r'^[0-9]+([.,][0-9]{1,2})?$');

  final List<Account> Function() _loadAccounts;
  final List<FavoriteAccount> Function() _loadFavorites;
  final Future<TransferReceipt> Function(TransferRequest) _transfer;
  final String Function() _generateId;
  final AskAssistant? _ask;
  final List<AiTurn> _aiHistory = [];

  /// Identificador de idempotencia de la transferencia en curso: se conserva
  /// entre reintentos y se descarta al terminar, cancelar o derivar.
  String? _operationId;

  // ── Consultas (sin aprobación: solo lectura) ──────────────────────────────

  void showBalances() {
    if (state.busy) return;
    final accounts = _loadAccounts();
    state = state.copyWith(
      step: AssistantStep.menu,
      draft: const TransferDraft(),
      messages: [
        ...state.messages,
        _action('balance'),
        if (accounts.isEmpty)
          const AssistantMessage(AssistantMessageKind.noAccounts)
        else
          for (final a in accounts)
            AssistantMessage(AssistantMessageKind.accountBalance, {
              'type': a.accountType,
              'account': maskAccount(a.accountNumber),
              'balance': a.accountBalance.toStringAsFixed(2),
            }),
      ],
    );
  }

  void showFavorites() {
    if (state.busy) return;
    final favorites = _loadFavorites();
    state = state.copyWith(
      step: AssistantStep.menu,
      draft: const TransferDraft(),
      messages: [
        ...state.messages,
        _action('favorites'),
        if (favorites.isEmpty)
          const AssistantMessage(AssistantMessageKind.noFavorites)
        else
          for (final f in favorites)
            AssistantMessage(AssistantMessageKind.favoriteLine, {
              'alias': f.alias,
              'account': maskAccount(f.accountNumber),
            }),
      ],
    );
  }

  void showHelp() {
    if (state.busy) return;
    state = state.copyWith(
      step: AssistantStep.menu,
      draft: const TransferDraft(),
      messages: [
        ...state.messages,
        _action('help'),
        const AssistantMessage(AssistantMessageKind.help),
      ],
    );
  }

  // ── Texto libre con IA ────────────────────────────────────────────────────

  /// Envía una consulta en lenguaje natural. Lo que responda el modelo es solo
  /// texto; si deja una transferencia preparada, se revalida aquí y se pasa al
  /// resumen de confirmación (L1). Nada se envía al servidor de transferencias
  /// hasta que el usuario confirme.
  Future<void> askAi(String raw) async {
    final text = raw.trim();
    if (state.busy || state.step != AssistantStep.menu || text.isEmpty) return;
    final message = text.length > maxAiMessageLength
        ? text.substring(0, maxAiMessageLength)
        : text;
    state = state.copyWith(
      busy: true,
      messages: [
        ...state.messages,
        AssistantMessage(AssistantMessageKind.userText, {'text': message}),
      ],
    );
    final ask = _ask;
    if (ask == null) {
      _aiUnavailable();
      return;
    }
    try {
      final answer = await ask(message, List.unmodifiable(_aiHistory));
      if (!mounted) return;
      _remember(message, answer.reply);
      final messages = [
        ...state.messages,
        AssistantMessage(AssistantMessageKind.aiText, {'text': answer.reply}),
      ];
      final proposal = answer.proposal;
      if (proposal == null) {
        state = state.copyWith(busy: false, messages: messages);
        return;
      }
      _applyProposal(proposal, messages);
    } catch (e, st) {
      AppLogger.error('Falló la consulta al asistente con IA', e, st);
      if (!mounted) return;
      _aiUnavailable();
    }
  }

  void _remember(String message, String reply) {
    _aiHistory
      ..add(AiTurn('user', message))
      ..add(AiTurn('assistant', reply));
    while (_aiHistory.length > _maxAiHistory) {
      _aiHistory.removeAt(0);
    }
  }

  void _aiUnavailable() {
    state = state.copyWith(
      busy: false,
      messages: [
        ...state.messages,
        const AssistantMessage(AssistantMessageKind.aiUnavailable),
      ],
    );
  }

  /// Defensa en capas: aunque la propuesta venga del servidor, aquí se exige
  /// que el origen sea una cuenta del usuario, que el destino sea un número
  /// válido y que el monto respete el límite del asistente.
  void _applyProposal(
    TransferProposal proposal,
    List<AssistantMessage> messages,
  ) {
    final ownsSource = _loadAccounts().any(
      (a) => a.accountNumber == proposal.fromAccountNumber,
    );
    final valid =
        ownsSource &&
        _accountPattern.hasMatch(proposal.toAccountNumber) &&
        proposal.amount > 0 &&
        proposal.amount <= maxAmount;
    if (!valid) {
      _operationId = null;
      state = state.copyWith(
        busy: false,
        messages: [
          ...messages,
          const AssistantMessage(AssistantMessageKind.escalate),
        ],
      );
      return;
    }
    _operationId = null;
    final alias = _loadFavorites()
        .where((f) => f.accountNumber == proposal.toAccountNumber)
        .firstOrNull
        ?.alias;
    final draft = TransferDraft(
      destination: proposal.toAccountNumber,
      destinationAlias: alias,
      sourceNumber: proposal.fromAccountNumber,
      amount: proposal.amount,
    );
    final destination = alias == null
        ? draft.destination!
        : '$alias (${draft.destination})';
    state = state.copyWith(
      busy: false,
      step: AssistantStep.confirm,
      draft: draft,
      messages: [
        ...messages,
        AssistantMessage(AssistantMessageKind.summary, {
          'amount': proposal.amount.toStringAsFixed(2),
          'source': proposal.fromAccountNumber,
          'destination': destination,
        }),
      ],
    );
  }

  // ── Transferencia guiada ──────────────────────────────────────────────────

  void startTransfer() {
    if (state.busy) return;
    _operationId = null;
    if (_loadAccounts().isEmpty) {
      state = state.copyWith(
        step: AssistantStep.menu,
        messages: [
          ...state.messages,
          _action('transfer'),
          const AssistantMessage(AssistantMessageKind.noAccounts),
        ],
      );
      return;
    }
    state = state.copyWith(
      step: AssistantStep.pickDestination,
      draft: const TransferDraft(),
      messages: [
        ...state.messages,
        _action('transfer'),
        const AssistantMessage(AssistantMessageKind.askDestination),
      ],
    );
  }

  void chooseFavorite(FavoriteAccount favorite) {
    if (state.busy || state.step != AssistantStep.pickDestination) return;
    // Solo se aceptan favoritas que existan realmente en la lista del usuario.
    final exists = _loadFavorites().any(
      (f) => f.accountNumber == favorite.accountNumber,
    );
    if (!exists) return;
    _afterDestination(
      TransferDraft(
        destination: favorite.accountNumber,
        destinationAlias: favorite.alias,
      ),
      echo: _text(favorite.alias),
    );
  }

  void chooseOtherAccount() {
    if (state.busy || state.step != AssistantStep.pickDestination) return;
    state = state.copyWith(
      step: AssistantStep.typeDestination,
      messages: [
        ...state.messages,
        _action('other'),
        const AssistantMessage(AssistantMessageKind.askDestinationNumber),
      ],
    );
  }

  void submitDestination(String raw) {
    if (state.busy || state.step != AssistantStep.typeDestination) return;
    final value = raw.trim();
    final echo = _text(value);
    if (!_accountPattern.hasMatch(value)) {
      state = state.copyWith(
        messages: [
          ...state.messages,
          echo,
          const AssistantMessage(AssistantMessageKind.invalidNumber),
        ],
      );
      return;
    }
    _afterDestination(TransferDraft(destination: value), echo: echo);
  }

  void chooseSource(String accountNumber) {
    if (state.busy || state.step != AssistantStep.pickSource) return;
    final account = _loadAccounts()
        .where((a) => a.accountNumber == accountNumber)
        .firstOrNull;
    if (account == null) return;
    state = state.copyWith(
      step: AssistantStep.typeAmount,
      draft: state.draft.copyWith(sourceNumber: account.accountNumber),
      messages: [
        ...state.messages,
        _text('${account.accountType} ${maskAccount(account.accountNumber)}'),
        AssistantMessage(AssistantMessageKind.askAmount, {
          'limit': maxAmount.toStringAsFixed(2),
        }),
      ],
    );
  }

  void submitAmount(String raw) {
    if (state.busy || state.step != AssistantStep.typeAmount) return;
    final value = raw.trim();
    final echo = _text(value);
    final amount = _amountPattern.hasMatch(value)
        ? double.tryParse(value.replaceAll(',', '.'))
        : null;
    if (amount == null || amount <= 0) {
      state = state.copyWith(
        messages: [
          ...state.messages,
          echo,
          const AssistantMessage(AssistantMessageKind.invalidAmount),
        ],
      );
      return;
    }
    if (amount > maxAmount) {
      // E1: se deriva a una persona o al formulario; no se transfiere.
      _operationId = null;
      state = state.copyWith(
        step: AssistantStep.menu,
        draft: const TransferDraft(),
        messages: [
          ...state.messages,
          echo,
          AssistantMessage(AssistantMessageKind.amountTooHigh, {
            'limit': maxAmount.toStringAsFixed(2),
          }),
          const AssistantMessage(AssistantMessageKind.escalate),
        ],
      );
      return;
    }
    final draft = state.draft.copyWith(amount: amount);
    final alias = draft.destinationAlias;
    final destination = alias == null
        ? draft.destination!
        : '$alias (${draft.destination})';
    state = state.copyWith(
      step: AssistantStep.confirm,
      draft: draft,
      messages: [
        ...state.messages,
        echo,
        AssistantMessage(AssistantMessageKind.summary, {
          'amount': amount.toStringAsFixed(2),
          'source': draft.sourceNumber!,
          'destination': destination,
        }),
      ],
    );
  }

  /// L1: único punto donde se llama al servidor. Solo funciona en el paso de
  /// confirmación y con el borrador completo.
  Future<void> confirm() async {
    final draft = state.draft;
    if (state.busy ||
        state.step != AssistantStep.confirm ||
        !draft.isComplete) {
      return;
    }
    state = state.copyWith(busy: true);
    _operationId ??= _generateId();
    try {
      final receipt = await _transfer(
        TransferRequest(
          fromAccountNumber: draft.sourceNumber!,
          toAccountNumber: draft.destination!,
          amount: draft.amount!,
          operationId: _operationId,
        ),
      );
      _operationId = null;
      if (!mounted) return;
      state = AssistantState(
        messages: [
          ...state.messages,
          AssistantMessage(AssistantMessageKind.transferDone, {
            'balance': receipt.newBalance.toStringAsFixed(2),
            'fee': receipt.fee.toStringAsFixed(2),
            'hasFee': receipt.fee > 0 ? '1' : '0',
          }),
        ],
        lastTransfer: CompletedTransfer(
          amount: draft.amount!,
          destination: draft.destination!,
          fee: receipt.fee,
          reference: receipt.reference,
        ),
      );
    } catch (e, st) {
      AppLogger.error('Falló la transferencia desde el asistente', e, st);
      if (!mounted) return;
      final attempts = state.failedAttempts + 1;
      final failure = mapToFailure(e);
      final failed = AssistantMessage(AssistantMessageKind.transferFailed, {
        'reason': failure.message,
        'code': failure.reason ?? '',
      });
      if (attempts >= maxFailedAttempts) {
        // E2: se detiene y se deriva; no se reintenta solo.
        _operationId = null;
        state = AssistantState(
          messages: [
            ...state.messages,
            failed,
            const AssistantMessage(AssistantMessageKind.escalate),
          ],
        );
      } else {
        state = state.copyWith(
          busy: false,
          failedAttempts: attempts,
          messages: [...state.messages, failed],
        );
      }
    }
  }

  /// Cancela la operación en curso sin mover dinero.
  void cancel() {
    if (state.busy || state.step == AssistantStep.menu) return;
    _operationId = null;
    state = state.copyWith(
      step: AssistantStep.menu,
      draft: const TransferDraft(),
      failedAttempts: 0,
      messages: [
        ...state.messages,
        _action('cancel'),
        const AssistantMessage(AssistantMessageKind.cancelled),
      ],
    );
  }

  // ── Internos ──────────────────────────────────────────────────────────────

  void _afterDestination(
    TransferDraft draft, {
    required AssistantMessage echo,
  }) {
    final accounts = _loadAccounts();
    if (accounts.length == 1) {
      state = state.copyWith(
        step: AssistantStep.typeAmount,
        draft: draft.copyWith(sourceNumber: accounts.first.accountNumber),
        messages: [
          ...state.messages,
          echo,
          AssistantMessage(AssistantMessageKind.askAmount, {
            'limit': maxAmount.toStringAsFixed(2),
          }),
        ],
      );
      return;
    }
    state = state.copyWith(
      step: AssistantStep.pickSource,
      draft: draft,
      messages: [
        ...state.messages,
        echo,
        const AssistantMessage(AssistantMessageKind.askSource),
      ],
    );
  }

  AssistantMessage _action(String action) =>
      AssistantMessage(AssistantMessageKind.userAction, {'action': action});

  AssistantMessage _text(String value) {
    final shown = value.length > _maxEchoLength
        ? '${value.substring(0, _maxEchoLength)}…'
        : value;
    return AssistantMessage(AssistantMessageKind.userText, {'text': shown});
  }
}
