/// Shared status enum used by every feature's single state class (see the
/// single-state-pattern rule: state = status enum + fields, transitions via
/// `copyWith`). One field of this type per async action in the state.
enum RequestStatus {
  initial,
  loading,
  success,
  failure;

  bool get isInitial => this == initial;
  bool get isLoading => this == loading;
  bool get isSuccess => this == success;
  bool get isFailure => this == failure;
}
