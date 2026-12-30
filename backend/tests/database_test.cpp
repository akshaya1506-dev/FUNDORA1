#include "fundora/database.hpp"
#include "fundora/http_server.hpp"

#include <curl/curl.h>
#include <nlohmann/json.hpp>

#include <cstdlib>
#include <iostream>
#include <string>

#ifndef FUNDORA_DATABASE_DIR
#define FUNDORA_DATABASE_DIR "database"
#endif

namespace {

void require(bool condition, const std::string& message) {
    if (!condition) {
        std::cerr << "TEST FAILED: " << message << std::endl;
        std::exit(1);
    }
}

} // namespace

int main() {
    const std::string db_dir = FUNDORA_DATABASE_DIR;
    const std::string schema_path = db_dir + "/schema.sql";
    const std::string seed_path = db_dir + "/seed.sql";

    const curl_version_info_data* curl_info = curl_version_info(CURLVERSION_NOW);
    require(curl_info != nullptr && curl_info->version != nullptr, "Expected valid libcurl version info");

    fundora::Database db(":memory:");
    db.exec_file(schema_path);
    db.exec_file(seed_path);
    db.ensure_demo_auth_account();

    auto seeded = db.list_campaigns();
    require(seeded.size() == 3, "Expected 3 seeded campaigns, got " + std::to_string(seeded.size()));

    fundora::HttpServer server(db, 0);
    const std::string health_resp = server.build_response("GET", "/health");
    require(health_resp.find("200 OK") != std::string::npos, "Expected 200 OK from /health");

    // Auth test: login with email
    const std::string login_email = server.build_response(
        "POST",
        "/api/auth/login",
        R"({"email":"akshaya@fundora.local","password":"Fundora@123"})");
    require(login_email.find("200 OK") != std::string::npos, "Expected 200 OK for email login");

    // Auth test: login with +91 mobile number
    const std::string login_phone = server.build_response(
        "POST",
        "/api/auth/login",
        R"({"phone":"+91 98765 43210","password":"Fundora@123"})");
    require(login_phone.find("200 OK") != std::string::npos, "Expected 200 OK for +91 mobile login");

    // Auth test: wrong password -> 401
    const std::string login_bad = server.build_response(
        "POST",
        "/api/auth/login",
        R"({"email":"akshaya@fundora.local","password":"wrong"})");
    require(login_bad.find("401 Unauthorized") != std::string::npos, "Expected 401 for wrong password");

    // Auth test: register new user with community details
    const std::string register_resp = server.build_response(
        "POST",
        "/api/auth/register",
        R"({"full_name":"Priya Nair","email":"priya@fundora.local","phone":"9845012345","password":"Password@1","community_name":"Green Meadows Circle","community_role":"organizer","city":"Coimbatore"})");
    require(register_resp.find("201 Created") != std::string::npos, "Expected 201 Created for registration");

    const std::string register_login = server.build_response(
        "POST",
        "/api/auth/login",
        R"({"phone":"+919845012345","password":"Password@1"})");
    require(register_login.find("200 OK") != std::string::npos, "Expected newly registered user to log in");

    // Auth test: forgot password -> 200 for existing, 404 for unknown
    const std::string forgot_ok = server.build_response(
        "POST",
        "/api/auth/forgot-password",
        R"({"identifier":"+919876543210"})");
    require(forgot_ok.find("200 OK") != std::string::npos, "Expected 200 OK for forgot-password");

    const std::string forgot_missing = server.build_response(
        "POST",
        "/api/auth/forgot-password",
        R"({"identifier":"missing@fundora.local"})");
    require(forgot_missing.find("404 Not Found") != std::string::npos, "Expected 404 for unknown forgot-password");

    // Campaigns + contribution round-trip
    const std::string create_resp = server.build_response(
        "POST",
        "/api/campaigns",
        R"({"owner_id":1,"title":"School Library Drive","description":"Books and desks.","goal_amount_cents":100000,"currency":"USD"})");
    require(create_resp.find("201 Created") != std::string::npos, "Expected 201 Created from POST /api/campaigns");

    const std::string list_resp = server.build_response("GET", "/api/campaigns");
    const auto body_pos = list_resp.find("\r\n\r\n");
    require(body_pos != std::string::npos, "Expected HTTP header/body separator");
    const auto parsed = nlohmann::json::parse(list_resp.substr(body_pos + 4));
    require(parsed.is_array() && parsed.size() == 4, "Expected 4 campaigns in JSON array");

    const int64_t created_id = parsed[3]["id"].get<int64_t>();
    require(db.add_contribution(created_id, 1, 100000, "Full funding!"), "Expected contribution to succeed");

    std::cout << "All FUNDORA C++ auth & database tests passed!" << std::endl;
    return 0;
}
