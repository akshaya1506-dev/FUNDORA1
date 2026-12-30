#pragma once

#include <cstdint>
#include <optional>
#include <string>
#include <vector>

struct sqlite3;

namespace fundora {

struct User {
    int64_t id = 0;
    std::string full_name;
    std::string email;
    std::string phone;
    std::string community_name;
    std::string community_role = "member";
    std::string city;
    std::string created_at;
};

struct Campaign {
    int64_t id = 0;
    int64_t owner_id = 0;
    std::string title;
    std::string description;
    int64_t goal_amount_cents = 0;
    int64_t raised_amount_cents = 0;
    std::string currency = "USD";
    std::string status = "active";
    std::string created_at;
};

class Database {
public:
    explicit Database(const std::string& db_path);
    ~Database();

    Database(const Database&) = delete;
    Database& operator=(const Database&) = delete;
    Database(Database&& other) noexcept;
    Database& operator=(Database&& other) noexcept;

    void exec_sql(const std::string& sql);
    void exec_file(const std::string& sql_file_path);

    // Ensures auth columns exist and seeds the default demo account if missing.
    void ensure_demo_auth_account();

    int64_t create_user(const std::string& full_name,
                        const std::string& email,
                        const std::string& phone = "",
                        const std::string& password = "",
                        const std::string& community_name = "",
                        const std::string& community_role = "member",
                        const std::string& city = "");

    std::optional<User> authenticate_user(const std::string& identifier,
                                          const std::string& password) const;

    std::optional<User> find_user_by_identifier(const std::string& identifier) const;

    int64_t create_campaign(int64_t owner_id,
                            const std::string& title,
                            const std::string& description,
                            int64_t goal_amount_cents,
                            const std::string& currency = "USD");
    bool add_contribution(int64_t campaign_id,
                          int64_t contributor_id,
                          int64_t amount_cents,
                          const std::string& note = "");

    std::vector<Campaign> list_campaigns() const;

    static std::string campaigns_to_json(const std::vector<Campaign>& campaigns);
    static std::string hash_password(const std::string& password);
    static std::string normalize_phone(const std::string& phone);
    static std::string normalize_email(const std::string& email);

private:
    sqlite3* db_ = nullptr;
};

} // namespace fundora
