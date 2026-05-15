import 'package:socket_io_client/socket_io_client.dart' as socket_io;

class SocketService {
  static socket_io.Socket? _socket;

  static socket_io.Socket get socket {
    final s = _socket;
    if (s == null) {
      throw StateError('Call SocketService.connect() before using socket');
    }
    return s;
  }

  static void connect() {
    disconnect();
    _socket = socket_io.io(
      "https://parthdemorabitmq.onrender.com",
      socket_io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );
    _socket!.connect();
  }

  static void disconnect() {
    _socket?.dispose();
    _socket = null;
  }
}
