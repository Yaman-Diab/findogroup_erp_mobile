import 'dart:async';

/// "Something was written" notification (FLUTTER_ARCHITECTURE.md §5.4).
class RecordChanged {
  const RecordChanged(this.type, this.id);
  final String type;
  final String id;
}

/// After any successful write the repository emits here; list, home and
/// count Cubits subscribe and refresh — mirroring the web client, which
/// invalidates every aggregate view after a write.
class RecordChangeBus {
  final _controller = StreamController<RecordChanged>.broadcast();

  Stream<RecordChanged> get stream => _controller.stream;

  void emit(String type, String id) {
    if (!_controller.isClosed) _controller.add(RecordChanged(type, id));
  }

  Future<void> dispose() => _controller.close();
}
