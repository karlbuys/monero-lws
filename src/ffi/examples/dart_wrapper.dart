import 'dart:ffi' as ffi;
import 'dart:convert';
import 'dart:io';

// Error codes
class LWSError {
  static const int success = 0;
  static const int invalidArgument = -1;
  static const int connectionFailed = -2;
  static const int timeout = -3;
  static const int parseFailed = -4;
  static const int outOfMemory = -5;
  static const int internal = -6;
  static const int notInitialized = -7;
}

// Network types
class LWSNetwork {
  static const int mainnet = 0;
  static const int stagenet = 1;
  static const int testnet = 2;
}

// Native structs
final class LWSConfig extends ffi.Struct {
  external ffi.Pointer<Utf8> daemonAddress;
  external ffi.Pointer<Utf8> lwsDaemonAddress;
  @ffi.Int32()
  external int network;
  @ffi.Uint32()
  external int timeoutSeconds;
}

final class LWSAccountInfo extends ffi.Struct {
  external ffi.Pointer<Utf8> address;
  external ffi.Pointer<Utf8> viewKey;
  @ffi.Uint64()
  external int scanHeight;
  @ffi.Uint64()
  external int totalReceived;
  @ffi.Uint64()
  external int totalSent;
  @ffi.Uint64()
  external int lockedBalance;
  @ffi.Uint64()
  external int unlockedBalance;
}

final class LWSTransaction extends ffi.Struct {
  external ffi.Pointer<Utf8> txHash;
  @ffi.Uint64()
  external int height;
  @ffi.Uint64()
  external int timestamp;
  @ffi.Uint64()
  external int amount;
  @ffi.Uint64()
  external int fee;
  @ffi.Int32()
  external int unlockTime;
  @ffi.Int32()
  external int isIncoming;
}

final class LWSTransactionList extends ffi.Struct {
  external ffi.Pointer<LWSTransaction> transactions;
  @ffi.Size()
  external int count;
}

// Exception class
class LWSException implements Exception {
  final int errorCode;
  final String message;

  LWSException(this.errorCode, this.message);

  @override
  String toString() => 'LWSException($errorCode): $message';
}

class LWSClient {
  late final ffi.DynamicLibrary _lib;
  ffi.Pointer<ffi.Void>? _clientHandle;

  // Function typedefs
  late final ffi.Pointer<ffi.NativeFunction<ffi.Int32 Function()>> _lwsInit;
  late final ffi.Pointer<
    ffi.NativeFunction<
      ffi.Int32 Function(
        ffi.Pointer<ffi.Pointer<ffi.Void>>,
        ffi.Pointer<LWSConfig>,
      )
    >
  >
  _lwsClientCreate;
  late final ffi.Pointer<
    ffi.NativeFunction<ffi.Int32 Function(ffi.Pointer<ffi.Void>)>
  >
  _lwsClientConnect;
  late final ffi.Pointer<
    ffi.NativeFunction<
      ffi.Int32 Function(
        ffi.Pointer<ffi.Void>,
        ffi.Pointer<Utf8>,
        ffi.Pointer<Utf8>,
        ffi.Int32,
      )
    >
  >
  _lwsClientLogin;
  late final ffi.Pointer<
    ffi.NativeFunction<
      ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<LWSAccountInfo>)
    >
  >
  _lwsClientGetAccountInfo;
  late final ffi.Pointer<
    ffi.NativeFunction<
      ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Uint64>)
    >
  >
  _lwsClientGetHeight;
  late final ffi.Pointer<
    ffi.NativeFunction<ffi.Void Function(ffi.Pointer<LWSAccountInfo>)>
  >
  _lwsFreeAccountInfo;
  late final ffi.Pointer<
    ffi.NativeFunction<ffi.Void Function(ffi.Pointer<ffi.Void>)>
  >
  _lwsClientDestroy;
  late final ffi.Pointer<ffi.NativeFunction<ffi.Void Function()>> _lwsCleanup;
  late final ffi.Pointer<
    ffi.NativeFunction<ffi.Pointer<Utf8> Function(ffi.Int32)>
  >
  _lwsGetErrorString;

  LWSClient({String? libraryPath}) {
    // Try to load the library
    libraryPath ??= _findLibrary();
    _lib = ffi.DynamicLibrary.open(libraryPath);

    _setupFunctions();

    // Initialize the library
    final result = _lwsInit.asFunction<int Function()>()();
    if (result != LWSError.success) {
      throw LWSException(result, 'Failed to initialize LWS library');
    }
  }

  String _findLibrary() {
    if (Platform.isLinux) {
      return './libmonero_lws_ffi.so';
    } else if (Platform.isMacOS) {
      return './libmonero_lws_ffi.dylib';
    } else if (Platform.isWindows) {
      return './monero_lws_ffi.dll';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  void _setupFunctions() {
    _lwsInit = _lib.lookup('lws_init');
    _lwsClientCreate = _lib.lookup('lws_client_create');
    _lwsClientConnect = _lib.lookup('lws_client_connect');
    _lwsClientLogin = _lib.lookup('lws_client_login');
    _lwsClientGetAccountInfo = _lib.lookup('lws_client_get_account_info');
    _lwsClientGetHeight = _lib.lookup('lws_client_get_height');
    _lwsFreeAccountInfo = _lib.lookup('lws_free_account_info');
    _lwsClientDestroy = _lib.lookup('lws_client_destroy');
    _lwsCleanup = _lib.lookup('lws_cleanup');
    _lwsGetErrorString = _lib.lookup('lws_get_error_string');
  }

  void createClient({
    required String daemonAddress,
    required String lwsDaemonAddress,
    int network = LWSNetwork.mainnet,
    int timeoutSeconds = 30,
  }) {
    final config = calloc<LWSConfig>();
    config.ref.daemonAddress = daemonAddress.toNativeUtf8();
    config.ref.lwsDaemonAddress = lwsDaemonAddress.toNativeUtf8();
    config.ref.network = network;
    config.ref.timeoutSeconds = timeoutSeconds;

    final clientPtr = calloc<ffi.Pointer<ffi.Void>>();

    try {
      final result = _lwsClientCreate
          .asFunction<
            int Function(
              ffi.Pointer<ffi.Pointer<ffi.Void>>,
              ffi.Pointer<LWSConfig>,
            )
          >()(clientPtr, config);

      if (result != LWSError.success) {
        final errorMsg = _getErrorString(result);
        throw LWSException(result, 'Failed to create client: $errorMsg');
      }

      _clientHandle = clientPtr.value;
    } finally {
      calloc.free(config.ref.daemonAddress);
      calloc.free(config.ref.lwsDaemonAddress);
      calloc.free(config);
      calloc.free(clientPtr);
    }
  }

  void connect() {
    if (_clientHandle == null) {
      throw StateError('Client not created');
    }

    final result = _lwsClientConnect
        .asFunction<int Function(ffi.Pointer<ffi.Void>)>()(_clientHandle!);
    if (result != LWSError.success) {
      final errorMsg = _getErrorString(result);
      throw LWSException(result, 'Failed to connect: $errorMsg');
    }
  }

  void login(String address, String viewKey, {bool createAccount = false}) {
    if (_clientHandle == null) {
      throw StateError('Client not created');
    }

    final addressPtr = address.toNativeUtf8();
    final viewKeyPtr = viewKey.toNativeUtf8();

    try {
      final result = _lwsClientLogin
          .asFunction<
            int Function(
              ffi.Pointer<ffi.Void>,
              ffi.Pointer<Utf8>,
              ffi.Pointer<Utf8>,
              int,
            )
          >()(_clientHandle!, addressPtr, viewKeyPtr, createAccount ? 1 : 0);

      if (result != LWSError.success) {
        final errorMsg = _getErrorString(result);
        throw LWSException(result, 'Failed to login: $errorMsg');
      }
    } finally {
      calloc.free(addressPtr);
      calloc.free(viewKeyPtr);
    }
  }

  Map<String, dynamic> getAccountInfo() {
    if (_clientHandle == null) {
      throw StateError('Client not created');
    }

    final info = calloc<LWSAccountInfo>();

    try {
      final result = _lwsClientGetAccountInfo
          .asFunction<
            int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<LWSAccountInfo>)
          >()(_clientHandle!, info);

      if (result != LWSError.success) {
        final errorMsg = _getErrorString(result);
        throw LWSException(result, 'Failed to get account info: $errorMsg');
      }

      final accountInfo = <String, dynamic>{
        'address': info.ref.address != ffi.nullptr
            ? info.ref.address.toDartString()
            : null,
        'viewKey': info.ref.viewKey != ffi.nullptr
            ? info.ref.viewKey.toDartString()
            : null,
        'scanHeight': info.ref.scanHeight,
        'totalReceived': info.ref.totalReceived,
        'totalSent': info.ref.totalSent,
        'lockedBalance': info.ref.lockedBalance,
        'unlockedBalance': info.ref.unlockedBalance,
      };

      // Free the allocated memory
      _lwsFreeAccountInfo
          .asFunction<void Function(ffi.Pointer<LWSAccountInfo>)>()(info);

      return accountInfo;
    } finally {
      calloc.free(info);
    }
  }

  int getHeight() {
    if (_clientHandle == null) {
      throw StateError('Client not created');
    }

    final height = calloc<ffi.Uint64>();

    try {
      final result = _lwsClientGetHeight
          .asFunction<
            int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Uint64>)
          >()(_clientHandle!, height);

      if (result != LWSError.success) {
        final errorMsg = _getErrorString(result);
        throw LWSException(result, 'Failed to get height: $errorMsg');
      }

      return height.value;
    } finally {
      calloc.free(height);
    }
  }

  String _getErrorString(int errorCode) {
    final errorPtr = _lwsGetErrorString
        .asFunction<ffi.Pointer<Utf8> Function(int)>()(errorCode);
    return errorPtr != ffi.nullptr ? errorPtr.toDartString() : 'Unknown error';
  }

  void close() {
    if (_clientHandle != null) {
      _lwsClientDestroy.asFunction<void Function(ffi.Pointer<ffi.Void>)>()(
        _clientHandle!,
      );
      _clientHandle = null;
    }
  }

  void dispose() {
    close();
    _lwsCleanup.asFunction<void Function()>()();
  }
}

void main() {
  try {
    final client = LWSClient();

    print('LWS Dart wrapper initialized successfully!');

    // Example usage (commented out as it requires real daemon)
    /*
    client.createClient(
      daemonAddress: '127.0.0.1:18081',
      lwsDaemonAddress: '127.0.0.1:8443',
      network: LWSNetwork.mainnet,
    );
    
    client.connect();
    print('Connected successfully!');
    
    client.login('your_wallet_address', 'your_view_key', createAccount: true);
    print('Logged in successfully!');
    
    final accountInfo = client.getAccountInfo();
    print('Account Info: $accountInfo');
    
    final height = client.getHeight();
    print('Current Height: $height');
    */

    client.dispose();
  } catch (e) {
    print('Error: $e');
  }
}
