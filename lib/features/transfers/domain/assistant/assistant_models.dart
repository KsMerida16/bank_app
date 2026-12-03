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

  aiText,

  aiUnavailable,

  userAction,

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

class AiTurn {
  const AiTurn(this.role, this.content);

  final String role;
  final String content;

  Map<String, String> toJson() => {'role': role, 'content': content};
}

class TransferProposal {
  const TransferProposal({
    required this.fromAccountNumber,
    required this.toAccountNumber,
    required this.amount,
  });

  final String fromAccountNumber;
  final String toAccountNumber;
  final double amount;
}

class AssistantAnswer {
  const AssistantAnswer({required this.reply, this.proposal});

  final String reply;
  final TransferProposal? proposal;
}

typedef AskAssistant =
    Future<AssistantAnswer> Function(String message, List<AiTurn> history);
