import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

/// A [Cubit] that drops emits made after it was closed instead of throwing.
///
/// Every cubit here starts async work (an API call, a stream read) that can
/// outlive the route that owns it: pop a screen while a request is in flight
/// — or let one sit until the 30s connect timeout — and the `emit` in the
/// continuation lands on a closed cubit, which bloc turns into an unhandled
/// `Bad state: Cannot emit new states after calling close`.
///
/// The result of that late work has nowhere to go anyway (the UI listening to
/// it is gone), so dropping it is the correct outcome. It is logged at `fine`
/// so a genuinely unexpected late emit is still traceable.
abstract class SafeCubit<State> extends Cubit<State> {
  SafeCubit(super.initialState);

  static final Logger _logger = Logger('SafeCubit');

  @override
  void emit(State state) {
    if (isClosed) {
      _logger.fine('$runtimeType dropped an emit made after close.');
      return;
    }
    super.emit(state);
  }
}
