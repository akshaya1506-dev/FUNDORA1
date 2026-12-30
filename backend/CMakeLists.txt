cmake_minimum_required(VERSION 3.20)
project(FUNDORA_BACKEND VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(SQLite3 REQUIRED)
find_package(nlohmann_json REQUIRED)
find_package(CURL REQUIRED)

add_library(fundora_core STATIC
    src/database.cpp
    src/http_server.cpp
)

target_include_directories(fundora_core
    PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}/include
)

target_link_libraries(fundora_core
    PUBLIC
        SQLite3::SQLite3
        nlohmann_json::nlohmann_json
        CURL::libcurl
)

if(WIN32)
    target_link_libraries(fundora_core PUBLIC ws2_32)
endif()

add_executable(fundora_backend
    src/main.cpp
)

target_link_libraries(fundora_backend
    PRIVATE
        fundora_core
)

enable_testing()

add_executable(fundora_database_test
    tests/database_test.cpp
)

target_link_libraries(fundora_database_test
    PRIVATE
        fundora_core
)

set(FUNDORA_DATABASE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../database" CACHE PATH "Path to SQL schema and seed directory")

target_compile_definitions(fundora_database_test
    PRIVATE
        FUNDORA_DATABASE_DIR="${FUNDORA_DATABASE_DIR}"
)

add_test(NAME fundora_database_test COMMAND fundora_database_test)
