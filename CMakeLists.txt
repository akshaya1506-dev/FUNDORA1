cmake_minimum_required(VERSION 3.20)
project(FUNDORA VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

option(FUNDORA_BUILD_BACKEND "Build the FUNDORA C++ backend" ON)
option(FUNDORA_BUILD_TESTS "Build and register CTest tests" ON)

set(FUNDORA_ASSETS_DIR "${CMAKE_CURRENT_SOURCE_DIR}/assets")
set(FUNDORA_FRONTEND_DIR "${CMAKE_CURRENT_SOURCE_DIR}/frontend")
set(FUNDORA_DATABASE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/database")

if(FUNDORA_BUILD_TESTS)
    enable_testing()
endif()

if(FUNDORA_BUILD_BACKEND)
    add_subdirectory(backend)
endif()

# Copies shared root assets/ into frontend/assets/ for Flutter bundling.
add_custom_target(sync_assets
    COMMAND ${CMAKE_COMMAND} -E copy_directory
        "${FUNDORA_ASSETS_DIR}"
        "${FUNDORA_FRONTEND_DIR}/assets"
    COMMENT "Syncing root assets/ to frontend/assets/"
)

# Optional helper target to initialize a local SQLite database file from schema + seed.
find_program(SQLITE3_EXECUTABLE sqlite3)
if(SQLITE3_EXECUTABLE)
    add_custom_target(init_db
        COMMAND ${SQLITE3_EXECUTABLE} "${FUNDORA_DATABASE_DIR}/fundora.db" ".read ${FUNDORA_DATABASE_DIR}/schema.sql"
        COMMAND ${SQLITE3_EXECUTABLE} "${FUNDORA_DATABASE_DIR}/fundora.db" ".read ${FUNDORA_DATABASE_DIR}/seed.sql"
        WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
        COMMENT "Initializing database/fundora.db from schema.sql and seed.sql"
    )
endif()
