/// Modelos del asistente guiado de transferencias (sin LLM).
///
/// El asistente es un flujo cerrado de pasos: el usuario elige opciones con
/// botones y solo escribe un número de cuenta o un monto, que se validan con
/// reglas fijas. Nada de lo que escriba se interpreta como una instrucción.
library;

enum AssistantStep {
  menu,
  pickDestination,
  typeDestination,
  pickSource,
  typeAmount,
  confirm,
}

enum AssistantMessageKind {
  greeting,
  help,
  accountBalance,
  noAccounts,
  favoriteLine,
  noFavorites,
  askDestination,
  askDestinationNumber,
  invalidNumber,
  askSource,
  askAmount,
  invalidAmount,
  amountTooHigh,
  summary,
  cancelled,
  transferDone,
  transferFailed,
  escalate,

  /// Eco de una opción elegida por el usuario (`params['action']`).
  userAction,

  /// Eco de un dato escrito o elegido por el usuario (`params['text']`).
  /// Siempre se muestra como texto plano.
  userText,
}

class AssistantMessage {
  const AssistantMessage(this.kind, [this.params = const {}]);

  final AssistantMessageKind kind;
  final Map<String, String> params;

  bool get fromUser =>
      kind == AssistantMessageKind.userAction ||
      kind == AssistantMessageKind.userText;
}

/// Datos de la transferencia que se está armando.
class TransferDraft {
  const TransferDraft({
    this.destination,
    this.destinationAlias,
    this.sourceNumber,
    this.amount,
  });

  final String? destination;
  final String? destinationAlias;
  final String? sourceNumber;
  final double? amount;

  bool get isComplete =>
      destination != null && sourceNumber != null && amount != null;

  TransferDraft copyWith({
    String? destination,
    String? destinationAlias,
    String? sourceNumber,
    double? amount,
  }) => TransferDraft(
    destination: destination ?? this.destination,
    destinationAlias: destinationAlias ?? this.destinationAlias,
    sourceNumber: sourceNumber ?? this.sourceNumber,
    amount: amount ?? this.amount,
  );
}

/// Resultado de la última transferencia hecha desde el asistente.
class CompletedTransfer {
  const CompletedTransfer({
    required this.amount,
    required this.destination,
    required this.fee,
    required this.reference,
  });

  final double amount;
  final String destination;
  final double fee;
  final String reference;
}

class AssistantState {
  const AssistantState({
    this.messages = const [AssistantMessage(AssistantMessageKind.greeting)],
    this.step = AssistantStep.menu,
    this.draft = const TransferDraft(),
    this.busy = false,
    this.failedAttempts = 0,
    this.lastTransfer,
  });

  final List<AssistantMessage> messages;
  final AssistantStep step;
  final TransferDraft draft;
  final bool busy;
  final int failedAttempts;
  final CompletedTransfer? lastTransfer;

  AssistantState copyWith({
    List<AssistantMessage>? messages,
    AssistantStep? step,
    TransferDraft? draft,
    bool? busy,
    int? failedAttempts,
    CompletedTransfer? lastTransfer,
  }) => AssistantState(
    messages: messages ?? this.messages,
    step: step ?? this.step,
    draft: draft ?? this.draft,
    busy: busy ?? this.busy,
    failedAttempts: failedAttempts ?? this.failedAttempts,
    lastTransfer: lastTransfer ?? this.lastTransfer,
  );
}
