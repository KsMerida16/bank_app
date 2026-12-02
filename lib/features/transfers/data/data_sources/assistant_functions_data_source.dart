import 'package:bank_app/features/transfers/domain/assistant/assistant_models.dart';
import 'package:cloud_functions/cloud_functions.dart';

/// Llama a la Cloud Function `assistant_chat`, donde corre el modelo de
/// lenguaje. La clave del modelo vive solo en el servidor.
class AssistantFunctionsDataSource {
  const AssistantFunctionsDataSource({required this.functions});

  final FirebaseFunctions functions;

  Future<AssistantAnswer> chat(String message, List<AiTurn> history) async {
    final callable = functions.httpsCallable(
      'assistant_chat',
      options: HttpsCallableOptions(timeout: const Duration(seconds: 75)),
    );
    final result = await callable.call({
      'message': message,
      'history': [for (final turn in history) turn.toJson()],
    });
    final data = Map<String, dynamic>.from(result.data as Map);
    final raw = data['proposal'];
    TransferProposal? proposal;
    if (raw is Map) {
      proposal = TransferProposal(
        fromAccountNumber: raw['fromAccountNumber'].toString(),
        toAccountNumber: raw['toAccountNumber'].toString(),
        amount: (raw['amount'] as num).toDouble(),
      );
    }
    return AssistantAnswer(
      reply: (data['reply'] ?? '').toString(),
      proposal: proposal,
    );
  }
}
