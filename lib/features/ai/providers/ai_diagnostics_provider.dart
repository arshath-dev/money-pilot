import 'package:flutter_riverpod/flutter_riverpod.dart';

class AiDiagnostics {
  final int? lastStatusCode;
  final String? lastModelId;
  final int? lastContextSize;
  final String? lastErrorCategory;
  final DateTime? lastRequestTimestamp;

  AiDiagnostics({
    this.lastStatusCode,
    this.lastModelId,
    this.lastContextSize,
    this.lastErrorCategory,
    this.lastRequestTimestamp,
  });

  AiDiagnostics copyWith({
    int? lastStatusCode,
    String? lastModelId,
    int? lastContextSize,
    String? lastErrorCategory,
    DateTime? lastRequestTimestamp,
  }) {
    return AiDiagnostics(
      lastStatusCode: lastStatusCode ?? this.lastStatusCode,
      lastModelId: lastModelId ?? this.lastModelId,
      lastContextSize: lastContextSize ?? this.lastContextSize,
      lastErrorCategory: lastErrorCategory ?? this.lastErrorCategory,
      lastRequestTimestamp: lastRequestTimestamp ?? this.lastRequestTimestamp,
    );
  }
}

class AiDiagnosticsNotifier extends StateNotifier<AiDiagnostics> {
  AiDiagnosticsNotifier() : super(AiDiagnostics());

  void updateDiagnostics({
    int? statusCode,
    String? modelId,
    int? contextSize,
    String? errorCategory,
  }) {
    state = state.copyWith(
      lastStatusCode: statusCode,
      lastModelId: modelId,
      lastContextSize: contextSize,
      lastErrorCategory: errorCategory,
      lastRequestTimestamp: DateTime.now(),
    );
  }
  
  void clear() {
    state = AiDiagnostics();
  }
}

final aiDiagnosticsProvider = StateNotifierProvider<AiDiagnosticsNotifier, AiDiagnostics>((ref) {
  return AiDiagnosticsNotifier();
});
