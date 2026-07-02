class OnbordingState {}

class InitState extends OnbordingState {}

class LoadingState extends OnbordingState {}

class CompletSteps extends OnbordingState {
  final bool onboardingCompleted;
  CompletSteps({this.onboardingCompleted = true});
}

class otpComplete extends OnbordingState {}

class ErrorState extends OnbordingState {
  String error;
  ErrorState(this.error);
}

class IncompleteOnboardingState extends OnbordingState {
  final int currentStep;
  final Map<String, dynamic>? userData;
  IncompleteOnboardingState({required this.currentStep, this.userData});
}
