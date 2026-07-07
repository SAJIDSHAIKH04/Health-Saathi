import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/medical_procedures_database.dart';
import '../models/procedure_step.dart';

/// State for the full-screen procedure viewer: which procedure is loaded,
/// which step is currently active, and loading status.
class ProcedureViewerState {
  final MedicalProcedure? procedure;
  final int currentStepIndex;
  final bool isLoading;
  final String? error;

  const ProcedureViewerState({
    this.procedure,
    this.currentStepIndex = 0,
    this.isLoading = false,
    this.error,
  });

  ProcedureStep? get currentStep {
    if (procedure == null) return null;
    if (currentStepIndex < 0 || currentStepIndex >= procedure!.steps.length) return null;
    return procedure!.steps[currentStepIndex];
  }

  bool get hasNext => procedure != null && currentStepIndex < procedure!.steps.length - 1;
  bool get hasPrevious => currentStepIndex > 0;

  ProcedureViewerState copyWith({
    MedicalProcedure? procedure,
    int? currentStepIndex,
    bool? isLoading,
    String? error,
  }) {
    return ProcedureViewerState(
      procedure: procedure ?? this.procedure,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ProcedureViewerController extends StateNotifier<ProcedureViewerState> {
  ProcedureViewerController() : super(const ProcedureViewerState());

  void loadById(String procedureId) {
    state = state.copyWith(isLoading: true, error: null);
    final procedure = findProcedureById(procedureId);
    if (procedure == null) {
      state = ProcedureViewerState(error: 'Procedure not found: $procedureId');
      return;
    }
    state = ProcedureViewerState(procedure: procedure, currentStepIndex: 0);
  }

  void loadProcedure(MedicalProcedure procedure) {
    state = ProcedureViewerState(procedure: procedure, currentStepIndex: 0);
  }

  void nextStep() {
    if (state.hasNext) {
      state = state.copyWith(currentStepIndex: state.currentStepIndex + 1);
    }
  }

  void previousStep() {
    if (state.hasPrevious) {
      state = state.copyWith(currentStepIndex: state.currentStepIndex - 1);
    }
  }

  void goToStep(int index) {
    if (state.procedure == null) return;
    if (index >= 0 && index < state.procedure!.steps.length) {
      state = state.copyWith(currentStepIndex: index);
    }
  }

  void reset() {
    state = const ProcedureViewerState();
  }
}

final procedureViewerProvider =
    StateNotifierProvider<ProcedureViewerController, ProcedureViewerState>((ref) {
  return ProcedureViewerController();
});
