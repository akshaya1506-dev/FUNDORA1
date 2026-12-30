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

    // Verify libcurl linkage/availability.
    const curl_version_info_data* curl_info = curl_version_info(CURLVERSION_NOW);
    require(curl_info != nullptr && curl_info->version != nullptr, "Expected valid libcurl version info");

    fundora::Database db(":memory:");
    db.exec_file(schema_path);
    db.exec_file(seed_path);

    auto seeded = db.list_campaigns();
    require(seeded.size() == 3, "Expected 3 seeded campaigns, got " + std::to_string(seeded.size()));
    require(seeded[0].title == "Clean Water Initiative", "Unexpected first campaign title");

    // Verify REST handler + nlohmann_json round-trip.
    fundora::HttpServer server(db, 0);
    const std::string health_resp = server.build_response("GET", "/health");
    require(health_resp.find("200 OK") != std::string::npos, "Expected 200 OK from /health");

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
    require(parsed[3]["title"] == "School Library Drive", "Unexpected created campaign title");

    const int64_t created_id = parsed[3]["id"].get<int64_t>();
    const bool contributed = db.add_contribution(created_id, 1, 100000, "Full funding!");
    require(contributed, "Expected contribution to succeed");

    auto updated = db.list_campaigns();
    require(updated.back().raised_amount_cents == 100000, "Expected raised_amount_cents == 100000");
    require(updated.back().status == "funded", "Expected campaign status to flip to 'funded'");

    std::cout << "All FUNDORA C++ dependency tests passed (SQLite3, nlohmann_json, libcurl "
              << curl_info->version << ")!" << std::endl;
    return 0;
}
