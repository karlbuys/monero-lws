# FFI CMakeLists.txt
cmake_minimum_required(VERSION 3.5.0)

# Create FFI library
add_library(monero_lws_ffi SHARED
    lws_ffi.cpp
)

# Link against monero-lws libraries
target_link_libraries(monero_lws_ffi
    PRIVATE
    monero-lws-common
    monero::libraries
    ${IMPORTED_MONERO_LIBRARIES}
    ${ZMQ_LIB}
    ${SODIUM_LIBRARY}
    ${CMAKE_THREAD_LIBS_INIT}
    Threads::Threads
)

# Include directories
target_include_directories(monero_lws_ffi
    PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/..
    ${MONERO_SOURCE_DIR}/src
    ${MONERO_SOURCE_DIR}/contrib/epee/include
    ${LMDB_INCLUDE}
    ${Boost_INCLUDE_DIR}
)

# Set properties for the FFI library
set_target_properties(monero_lws_ffi PROPERTIES
    CXX_STANDARD 17
    CXX_STANDARD_REQUIRED ON
    POSITION_INDEPENDENT_CODE ON
    VERSION 1.0.0
    SOVERSION 1
)

# Install the FFI library and header
install(TARGETS monero_lws_ffi
    LIBRARY DESTINATION lib
    ARCHIVE DESTINATION lib
    RUNTIME DESTINATION bin
)

install(FILES lws_ffi.h
    DESTINATION include
)

# Create a static version as well
add_library(monero_lws_ffi_static STATIC
    lws_ffi.cpp
)

target_link_libraries(monero_lws_ffi_static
    PRIVATE
    monero-lws-common
    monero::libraries
    ${IMPORTED_MONERO_LIBRARIES}
    ${ZMQ_LIB}
    ${SODIUM_LIBRARY}
    ${CMAKE_THREAD_LIBS_INIT}
    Threads::Threads
)

target_include_directories(monero_lws_ffi_static
    PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/..
    ${MONERO_SOURCE_DIR}/src
    ${MONERO_SOURCE_DIR}/contrib/epee/include
    ${LMDB_INCLUDE}
    ${Boost_INCLUDE_DIR}
)

set_target_properties(monero_lws_ffi_static PROPERTIES
    CXX_STANDARD 17
    CXX_STANDARD_REQUIRED ON
    POSITION_INDEPENDENT_CODE ON
    OUTPUT_NAME monero_lws_ffi
)

install(TARGETS monero_lws_ffi_static
    ARCHIVE DESTINATION lib
)