# Monero LWS FFI Wrapper

This directory contains a Foreign Function Interface (FFI) wrapper for the Monero Light Wallet Server (LWS) client functionality. The FFI allows you to use monero-lws from other programming languages like Python, Dart, Node.js, etc.

## Files

- `lws_ffi.h` - C header file defining the FFI interface
- `lws_ffi.cpp` - C++ implementation of the FFI wrapper
- `CMakeLists.txt` - CMake build configuration for the FFI library
- `examples/` - Example usage in different languages

## Building the FFI Library

The FFI library is built automatically when you build the main monero-lws project:

```bash
cd monero-lws/build
make -j8
```

This will create:
- `libmonero_lws_ffi.so` (Linux) or `libmonero_lws_ffi.dylib` (macOS) - Shared library
- `libmonero_lws_ffi.a` - Static library

## API Overview

The FFI provides a C-compatible API with the following main functions:

### Initialization
- `lws_init()` - Initialize the library
- `lws_cleanup()` - Clean up resources

### Client Management
- `lws_client_create()` - Create a new client instance
- `lws_client_connect()` - Connect to LWS daemon
- `lws_client_destroy()` - Destroy client instance

### Account Operations
- `lws_client_login()` - Login with wallet credentials
- `lws_client_get_account_info()` - Get account information
- `lws_client_get_transactions()` - Get transaction history
- `lws_client_get_height()` - Get current blockchain height
- `lws_client_rescan()` - Rescan account from specific height

### Memory Management
- `lws_free_account_info()` - Free account info structure
- `lws_free_transaction_list()` - Free transaction list

### Error Handling
- `lws_get_error_string()` - Get human-readable error message

## Usage Examples

### Python

```python
from ctypes import *

# Load the library
lib = CDLL('./libmonero_lws_ffi.so')  # or .dylib on macOS

# Initialize
lib.lws_init()

# Create client
config = LWSConfig(
    daemon_address=b"127.0.0.1:18081",
    lws_daemon_address=b"127.0.0.1:8443",
    network=0,  # MAINNET
    timeout_seconds=30
)

client = c_void_p()
lib.lws_client_create(byref(client), byref(config))

# Connect and login
lib.lws_client_connect(client)
lib.lws_client_login(client, b"wallet_address", b"view_key", 1)

# Get account info
account_info = LWSAccountInfo()
lib.lws_client_get_account_info(client, byref(account_info))

# Cleanup
lib.lws_client_destroy(client)
lib.lws_cleanup()
```

### C

See `examples/lws_example.c` for a complete C example.

## Error Codes

The FFI uses integer error codes:

- `0` - Success
- `-1` - Invalid argument
- `-2` - Connection failed
- `-3` - Timeout
- `-4` - Parse failed
- `-5` - Out of memory
- `-6` - Internal error
- `-7` - Not initialized

## Network Types

- `0` - Mainnet
- `1` - Stagenet
- `2` - Testnet

## Data Structures

### Configuration
```c
typedef struct {
    const char* daemon_address;      // Monero daemon address
    const char* lws_daemon_address;  // LWS daemon address
    int network;                     // Network type
    uint32_t timeout_seconds;        // Operation timeout
} lws_config_t;
```

### Account Information
```c
typedef struct {
    char* address;           // Wallet address
    char* view_key;         // Wallet view key
    uint64_t scan_height;   // Current scan height
    uint64_t total_received;// Total received amount
    uint64_t total_sent;    // Total sent amount
    uint64_t locked_balance;// Locked balance
    uint64_t unlocked_balance; // Available balance
} lws_account_info_t;
```

### Transaction
```c
typedef struct {
    char* tx_hash;          // Transaction hash
    uint64_t height;        // Block height
    uint64_t timestamp;     // Transaction timestamp
    uint64_t amount;        // Transaction amount
    uint64_t fee;          // Transaction fee
    int32_t unlock_time;   // Unlock time
    int is_incoming;       // 1 if incoming, 0 if outgoing
} lws_transaction_t;
```

## Memory Management

**Important**: Always free memory allocated by the FFI:

- Call `lws_free_account_info()` after using account info
- Call `lws_free_transaction_list()` after using transaction lists
- Call `lws_client_destroy()` to clean up client instances
- Call `lws_cleanup()` before program exit

## Thread Safety

The FFI is **not** thread-safe. If you need to use it from multiple threads:

1. Create separate client instances per thread, or
2. Use external synchronization (mutexes, etc.)

## Language Bindings

### Python
- Use `ctypes` to load and call the FFI functions
- See `examples/python_wrapper.py` for a complete wrapper class

### Dart/Flutter
- Use `dart:ffi` to interface with the native library
- See `examples/dart_wrapper.dart` for an example (needs package:ffi dependency)

### Node.js
- Use `ffi-napi` or `node-ffi` packages
- Create bindings similar to the Python example

### Rust
- Use the `libloading` crate to load the dynamic library
- Create safe Rust wrappers around the C functions

### Go
- Use `cgo` to interface with the C library
- Import the header and link against the library

## Installation

After building, you can install the library system-wide:

```bash
sudo make install
```

This installs:
- Library files to `/usr/local/lib/`
- Header file to `/usr/local/include/`

## Troubleshooting

### Library Not Found
Make sure the library is in your system's library path:

```bash
# Linux
export LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH

# macOS
export DYLD_LIBRARY_PATH=/usr/local/lib:$DYLD_LIBRARY_PATH
```

### Link Errors
When compiling programs that use the FFI, link against the library:

```bash
gcc myprogram.c -lmonero_lws_ffi
```

### Runtime Errors
Check that:
1. The LWS daemon is running and accessible
2. The Monero daemon is running and synced
3. Network addresses and ports are correct
4. Wallet credentials are valid

## Contributing

To extend the FFI:

1. Add new function declarations to `lws_ffi.h`
2. Implement the functions in `lws_ffi.cpp`
3. Update this README with usage examples
4. Add tests to verify functionality

## License

This FFI wrapper follows the same license as the main monero-lws project.