// Example C usage of the Monero LWS FFI library
// Compile with: gcc -o lws_example lws_example.c -L. -lmonero_lws_ffi

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../lws_ffi.h"

void print_error(const char* operation, lws_error_t error) {
    fprintf(stderr, "Error in %s: %s (%d)\n", operation, lws_get_error_string(error), error);
}

int main() {
    lws_error_t result;
    lws_client_t* client = NULL;
    
    // Initialize the library
    result = lws_init();
    if (result != LWS_SUCCESS) {
        print_error("lws_init", result);
        return 1;
    }
    
    printf("LWS library initialized successfully\n");
    
    // Configure the client
    lws_config_t config = {
        .daemon_address = "127.0.0.1:18081",
        .lws_daemon_address = "127.0.0.1:8443",
        .network = LWS_MAINNET,
        .timeout_seconds = 30
    };
    
    // Create client
    result = lws_client_create(&client, &config);
    if (result != LWS_SUCCESS) {
        print_error("lws_client_create", result);
        goto cleanup;
    }
    
    printf("Client created successfully\n");
    
    // Connect to daemon
    result = lws_client_connect(client);
    if (result != LWS_SUCCESS) {
        print_error("lws_client_connect", result);
        goto cleanup;
    }
    
    printf("Connected to daemon successfully\n");
    
    // Example: Login (you would use real credentials here)
    /*
    const char* address = "your_wallet_address";
    const char* view_key = "your_view_key";
    
    result = lws_client_login(client, address, view_key, 1); // 1 = create account if needed
    if (result != LWS_SUCCESS) {
        print_error("lws_client_login", result);
        goto cleanup;
    }
    
    printf("Logged in successfully\n");
    
    // Get account information
    lws_account_info_t account_info;
    result = lws_client_get_account_info(client, &account_info);
    if (result != LWS_SUCCESS) {
        print_error("lws_client_get_account_info", result);
        goto cleanup;
    }
    
    printf("Account Information:\n");
    printf("  Address: %s\n", account_info.address ? account_info.address : "N/A");
    printf("  View Key: %s\n", account_info.view_key ? account_info.view_key : "N/A");
    printf("  Scan Height: %llu\n", account_info.scan_height);
    printf("  Total Received: %llu\n", account_info.total_received);
    printf("  Total Sent: %llu\n", account_info.total_sent);
    printf("  Locked Balance: %llu\n", account_info.locked_balance);
    printf("  Unlocked Balance: %llu\n", account_info.unlocked_balance);
    
    // Free account info memory
    lws_free_account_info(&account_info);
    
    // Get current height
    uint64_t height;
    result = lws_client_get_height(client, &height);
    if (result != LWS_SUCCESS) {
        print_error("lws_client_get_height", result);
        goto cleanup;
    }
    
    printf("Current blockchain height: %llu\n", height);
    
    // Get transactions
    lws_transaction_list_t tx_list;
    result = lws_client_get_transactions(client, &tx_list, 0, 0); // Get all transactions
    if (result != LWS_SUCCESS) {
        print_error("lws_client_get_transactions", result);
        goto cleanup;
    }
    
    printf("Found %zu transactions\n", tx_list.count);
    
    for (size_t i = 0; i < tx_list.count; i++) {
        lws_transaction_t* tx = &tx_list.transactions[i];
        printf("Transaction %zu:\n", i + 1);
        printf("  Hash: %s\n", tx->tx_hash ? tx->tx_hash : "N/A");
        printf("  Height: %llu\n", tx->height);
        printf("  Amount: %llu\n", tx->amount);
        printf("  Fee: %llu\n", tx->fee);
        printf("  Incoming: %s\n", tx->is_incoming ? "Yes" : "No");
        printf("\n");
    }
    
    // Free transaction list memory
    lws_free_transaction_list(&tx_list);
    */
    
    printf("Example completed successfully (login/account operations commented out)\n");
    
cleanup:
    // Cleanup
    if (client) {
        lws_client_destroy(client);
    }
    
    lws_cleanup();
    
    return (result == LWS_SUCCESS) ? 0 : 1;
}