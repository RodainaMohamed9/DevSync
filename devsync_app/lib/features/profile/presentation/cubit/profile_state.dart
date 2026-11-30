abstract class ProfileStates {}

class ProfileInitialState extends ProfileStates {}

class ProfileLoadingState extends ProfileStates {}

class ProfileSuccessState extends ProfileStates {
  final Map<String, dynamic> userData;

  ProfileSuccessState(this.userData);
}

class ProfileErrorState extends ProfileStates {
  final String errorMessage;

  ProfileErrorState(this.errorMessage);
}
