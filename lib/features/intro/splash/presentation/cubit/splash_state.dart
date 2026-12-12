part of 'splash_cubit.dart';

class SplashState {
  final RequestStatus status;
  final StartDestination? destination;

  const SplashState({this.status = RequestStatus.initial, this.destination});

  SplashState copyWith({RequestStatus? status, StartDestination? destination}) {
    return SplashState(
      status: status ?? this.status,
      destination: destination ?? this.destination,
    );
  }
}
