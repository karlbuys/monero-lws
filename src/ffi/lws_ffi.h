#ifndef LWS_FFI_H
#define LWS_FFI_H

#ifdef __cplusplus
extern "C" {
#endif

#include <stdint.h>
#include <stddef.h>

// Error codes
typedef enum {
    LWS_SUCCESS = 0,
    LWS_ERROR_INVALID_ARGUMENT = -1,
    LWS_ERROR_CONNECTION_FAILED = -2,
    LWS_ERROR_TIMEOUT = -3,
    LWS_ERROR_PARSE_FAILED = -4,
    LWS_ERROR_OUT_OF_MEMORY = -5,
    LWS_ERROR_INTERNAL = -6,
    LWS_ERROR_NOT_INITIALIZED = -7
} lws_error_t;

// Network types
typedef enum {
    LWS_MAINNET = 0,
    LWS_STAGENET = 1,
    LWS_TESTNET = 2
} lws_network_t;

// Opaque handle for the client context
typedef struct lws_client_t lws_client_t;

// Structure for configuration
typedef struct {
    const char* daemon_address;    // e.g., "127.0.0.1:18081"
    const char* lws_daemon_address; // e.g., "127.0.0.1:8443"
    lws_network_t network;
    uint32_t timeout_seconds;
} lws_config_t;

// Structure for account information
typedef struct {
    char* address;
    char* view_key;
    uint64_t scan_height;
    uint64_t total_received;
    uint64_t total_sent;
    uint64_t locked_balance;
    uint64_t unlocked_balance;
} lws_account_info_t;

// Structure for transaction information
typedef struct {
    char* tx_hash;
    uint64_t height;
    uint64_t timestamp;
    uint64_t amount;
    uint64_t fee;
    int32_t unlock_time;
    int is_incoming;
} lws_transaction_t;

// Structure for a list of transactions
typedef struct {
    lws_transaction_t* transactions;
    size_t count;
} lws_transaction_list_t;

// Initialize the LWS client library
lws_error_t lws_init(void);

// Create a new client instance
lws_error_t lws_client_create(lws_client_t** client, const lws_config_t* config);

// Connect the client to the LWS daemon
lws_error_t lws_client_connect(lws_client_t* client);

// Login with view key and address
lws_error_t lws_client_login(lws_client_t* client, 
                            const char* address, 
                            const char* view_key,
                            int create_account);

// Get account information
lws_error_t lws_client_get_account_info(lws_client_t* client, lws_account_info_t* info);

// Get transaction history
lws_error_t lws_client_get_transactions(lws_client_t* client, 
                                       lws_transaction_list_t* tx_list,
                                       uint64_t min_height,
                                       uint64_t max_height);

// Get address transaction history
lws_error_t lws_client_get_address_txs(lws_client_t* client,
                                      const char* address,
                                      lws_transaction_list_t* tx_list);

// Get unspent outputs
lws_error_t lws_client_get_unspent_outs(lws_client_t* client,
                                       const char* address,
                                       uint64_t amount,
                                       int mixin,
                                       int use_dust,
                                       const char* dust_threshold);

// Rescan account from a specific height
lws_error_t lws_client_rescan(lws_client_t* client, uint64_t height);

// Submit a raw transaction
lws_error_t lws_client_submit_raw_tx(lws_client_t* client, const char* tx_data);

// Get current blockchain height
lws_error_t lws_client_get_height(lws_client_t* client, uint64_t* height);

// Free allocated memory for account info
void lws_free_account_info(lws_account_info_t* info);

// Free allocated memory for transaction list
void lws_free_transaction_list(lws_transaction_list_t* tx_list);

// Disconnect and destroy client
void lws_client_destroy(lws_client_t* client);

// Cleanup the LWS client library
void lws_cleanup(void);

// Get error message for error code
const char* lws_get_error_string(lws_error_t error);

#ifdef __cplusplus
}
#endif

#endif // LWS_FFI_H