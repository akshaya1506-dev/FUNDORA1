#include "fundora/database.hpp"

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

    fundora::Database db(":memory:");
    db.exec_file(schema_path);
    db.exec_file(seed_path);

    auto seeded = db.list_campaigns();
    require(seeded.size() == 3, "Expected 3 seeded campaigns, got " + std::to_string(seeded.size()));
    require(seeded[0].title == "Clean Water Initiative", "Unexpected first campaign title");

    const int64_t user_id = db.create_user("Test User", "test@fundora.local");
    require(user_id > 0, "Expected valid user_id");

    const int64_t campaign_id = db.create_campaign(
        user_id,
        "School Library Drive",
        "Books and reading desks for grades 1-8.",
        100000,
        "USD");
    require(campaign_id > 0, "Expected valid campaign_id");

    const bool contributed = db.add_contribution(campaign_id, user_id, 100000, "Full funding!");
    require(contributed, "Expected contribution to succeed");

    auto updated = db.list_campaigns();
    require(updated.size() == 4, "Expected 4 campaigns after insert");
    require(updated.back().raised_amount_cents == 100000, "Expected raised_amount_cents == 100000");
    require(updated.back().status == "funded", "Expected campaign status to flip to 'funded'");

    const std::string json = fundora::Database::campaigns_to_json(updated);
    require(json.find("School Library Drive") != std::string::npos, "Expected JSON to contain campaign title");

    std::cout << "All FUNDORA database tests passed!" << std::endl;
    return 0;
}
