#include "fundora/database.hpp"

#include <nlohmann/json.hpp>
#include <sqlite3.h>

#include <algorithm>
#include <array>
#include <cctype>
#include <cstdint>
#include <fstream>
#include <iomanip>
#include <sstream>
#include <stdexcept>
#include <utility>

namespace fundora {
namespace {

// Minimal self-contained SHA-256 implementation for password hashing.
std::string sha256_hex(const std::string& input) {
    static constexpr std::array<uint32_t, 64> k = {
        0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
        0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
        0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
        0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
        0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
        0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
        0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
        0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    };

    auto rotr = [](uint32_t x, uint32_t n) { return (x >> n) | (x << (32 - n)); };

    std::vector<uint8_t> msg(input.begin(), input.end());
    const uint64_t bit_len = static_cast<uint64_t>(msg.size()) * 8ULL;
    msg.push_back(0x80);
    while ((msg.size() % 64) != 56) {
        msg.push_back(0x00);
    }
    for (int i = 7; i >= 0; --i) {
        msg.push_back(static_cast<uint8_t>((bit_len >> (i * 8)) & 0xFF));
    }

    uint32_t h[8] = {
        0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
        0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
    };

    for (size_t offset = 0; offset < msg.size(); offset += 64) {
        uint32_t w[64]{};
        for (size_t i = 0; i < 16; ++i) {
            w[i] = (static_cast<uint32_t>(msg[offset + i * 4]) << 24) |
                   (static_cast<uint32_t>(msg[offset + i * 4 + 1]) << 16) |
                   (static_cast<uint32_t>(msg[offset + i * 4 + 2]) << 8) |
                   static_cast<uint32_t>(msg[offset + i * 4 + 3]);
        }
        for (size_t i = 16; i < 64; ++i) {
            const uint32_t s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
            const uint32_t s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
            w[i] = w[i - 16] + s0 + w[i - 7] + s1;
        }

        uint32_t a = h[0], b = h[1], c = h[2], d = h[3];
        uint32_t e = h[4], f = h[5], g = h[6], hh = h[7];

        for (size_t i = 0; i < 64; ++i) {
            const uint32_t S1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
            const uint32_t ch = (e & f) ^ ((~e) & g);
            const uint32_t temp1 = hh + S1 + ch + k[i] + w[i];
            const uint32_t S0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
            const uint32_t maj = (a & b) ^ (a & c) ^ (b & c);
            const uint32_t temp2 = S0 + maj;

            hh = g;
            g = f;
            f = e;
            e = d + temp1;
            d = c;
            c = b;
            b = a;
            a = temp1 + temp2;
        }

        h[0] += a; h[1] += b; h[2] += c; h[3] += d;
        h[4] += e; h[5] += f; h[6] += g; h[7] += hh;
    }

    std::ostringstream hex;
    hex << std::hex << std::setfill('0');
    for (uint32_t word : h) {
        hex << std::setw(8) << word;
    }
    return hex.str();
}

std::string col_text(sqlite3_stmt* stmt, int col) {
    const unsigned char* text = sqlite3_column_text(stmt, col);
    return text ? reinterpret_cast<const char*>(text) : "";
}

struct StmtGuard {
    sqlite3_stmt* stmt = nullptr;
    ~StmtGuard() {
        if (stmt) {
            sqlite3_finalize(stmt);
        }
    }
};

} // namespace

std::string Database::hash_password(const std::string& password) {
    return sha256_hex("fundora_v1_salt::" + password);
}

std::string Database::normalize_email(const std::string& email) {
    std::string out;
    out.reserve(email.size());
    for (unsigned char c : email) {
        if (!std::isspace(c)) {
            out.push_back(static_cast<char>(std::tolower(c)));
        }
    }
    return out;
}

std::string Database::normalize_phone(const std::string& phone) {
    std::string digits;
    for (unsigned char c : phone) {
        if (std::isdigit(c)) {
            digits.push_back(static_cast<char>(c));
        }
    }
    if (digits.empty()) {
        return "";
    }
    if (digits.size() == 10) {
        return "+91" + digits;
    }
    if (digits.size() == 12 && digits.rfind("91", 0) == 0) {
        return "+" + digits;
    }
    return "+" + digits;
}

Database::Database(const std::string& db_path) {
    if (sqlite3_open(db_path.c_str(), &db_) != SQLITE_OK) {
        std::string msg = db_ ? sqlite3_errmsg(db_) : "Unknown SQLite error";
        if (db_) {
            sqlite3_close(db_);
            db_ = nullptr;
        }
        throw std::runtime_error("Failed to open SQLite database '" + db_path + "': " + msg);
    }
    exec_sql("PRAGMA foreign_keys = ON;");
}

Database::~Database() {
    if (db_) {
        sqlite3_close(db_);
        db_ = nullptr;
    }
}

Database::Database(Database&& other) noexcept : db_(std::exchange(other.db_, nullptr)) {}

Database& Database::operator=(Database&& other) noexcept {
    if (this != &other) {
        if (db_) {
            sqlite3_close(db_);
        }
        db_ = std::exchange(other.db_, nullptr);
    }
    return *this;
}

void Database::exec_sql(const std::string& sql) {
    char* err_msg = nullptr;
    if (sqlite3_exec(db_, sql.c_str(), nullptr, nullptr, &err_msg) != SQLITE_OK) {
        std::string error = err_msg ? err_msg : sqlite3_errmsg(db_);
        if (err_msg) {
            sqlite3_free(err_msg);
        }
        throw std::runtime_error("SQLite execution failed: " + error);
    }
}

void Database::exec_file(const std::string& sql_file_path) {
    std::ifstream file(sql_file_path);
    if (!file.is_open()) {
        throw std::runtime_error("Unable to open SQL file: " + sql_file_path);
    }
    std::ostringstream buffer;
    buffer << file.rdbuf();
    exec_sql(buffer.str());
}

void Database::ensure_demo_auth_account() {
    const std::string demo_email = "akshaya@fundora.local";
    const std::string demo_phone = "+919876543210";
    const std::string demo_hash = hash_password("Fundora@123");

    const char* sql =
        "INSERT OR IGNORE INTO users (full_name, email, phone, password_hash) "
        "VALUES (?, ?, ?, ?);";
    StmtGuard guard;
    if (sqlite3_prepare_v2(db_, sql, -1, &guard.stmt, nullptr) != SQLITE_OK) {
        throw std::runtime_error(std::string("Prepare failed: ") + sqlite3_errmsg(db_));
    }
    sqlite3_bind_text(guard.stmt, 1, "Akshaya", -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(guard.stmt, 2, demo_email.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(guard.stmt, 3, demo_phone.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(guard.stmt, 4, demo_hash.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_step(guard.stmt);
}

int64_t Database::create_user(const std::string& full_name,
                              const std::string& email,
                              const std::string& phone,
                              const std::string& password,
                              const std::string& community_name,
                              const std::string& community_role,
                              const std::string& city) {
    const char* sql =
        "INSERT INTO users (full_name, email, phone, password_hash, community_name, community_role, city) "
        "VALUES (?, ?, ?, ?, ?, ?, ?);";
    StmtGuard guard;
    if (sqlite3_prepare_v2(db_, sql, -1, &guard.stmt, nullptr) != SQLITE_OK) {
        throw std::runtime_error(std::string("Prepare failed: ") + sqlite3_errmsg(db_));
    }

    const std::string norm_email = normalize_email(email);
    const std::string norm_phone = normalize_phone(phone);
    const std::string pass_hash = password.empty() ? "" : hash_password(password);

    sqlite3_bind_text(guard.stmt, 1, full_name.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(guard.stmt, 2, norm_email.c_str(), -1, SQLITE_TRANSIENT);
    if (norm_phone.empty()) {
        sqlite3_bind_null(guard.stmt, 3);
    } else {
        sqlite3_bind_text(guard.stmt, 3, norm_phone.c_str(), -1, SQLITE_TRANSIENT);
    }
    sqlite3_bind_text(guard.stmt, 4, pass_hash.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(guard.stmt, 5, community_name.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(guard.stmt, 6, community_role.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(guard.stmt, 7, city.c_str(), -1, SQLITE_TRANSIENT);

    if (sqlite3_step(guard.stmt) != SQLITE_DONE) {
        throw std::runtime_error(std::string("Insert user failed: ") + sqlite3_errmsg(db_));
    }
    return sqlite3_last_insert_rowid(db_);
}

std::optional<User> Database::find_user_by_identifier(const std::string& identifier) const {
    const std::string norm_email = normalize_email(identifier);
    const std::string norm_phone = normalize_phone(identifier);

    const char* sql =
        "SELECT id, full_name, email, COALESCE(phone, ''), "
        "       COALESCE(community_name, ''), COALESCE(community_role, 'member'), COALESCE(city, ''), created_at "
        "FROM users WHERE lower(email) = ? OR (phone IS NOT NULL AND phone = ?) LIMIT 1;";
    StmtGuard guard;
    if (sqlite3_prepare_v2(db_, sql, -1, &guard.stmt, nullptr) != SQLITE_OK) {
        throw std::runtime_error(std::string("Prepare failed: ") + sqlite3_errmsg(db_));
    }

    sqlite3_bind_text(guard.stmt, 1, norm_email.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(guard.stmt, 2, norm_phone.c_str(), -1, SQLITE_TRANSIENT);

    if (sqlite3_step(guard.stmt) == SQLITE_ROW) {
        User u;
        u.id = sqlite3_column_int64(guard.stmt, 0);
        u.full_name = col_text(guard.stmt, 1);
        u.email = col_text(guard.stmt, 2);
        u.phone = col_text(guard.stmt, 3);
        u.community_name = col_text(guard.stmt, 4);
        u.community_role = col_text(guard.stmt, 5);
        u.city = col_text(guard.stmt, 6);
        u.created_at = col_text(guard.stmt, 7);
        return u;
    }
    return std::nullopt;
}

std::optional<User> Database::authenticate_user(const std::string& identifier,
                                                const std::string& password) const {
    if (identifier.empty() || password.empty()) {
        return std::nullopt;
    }

    const std::string norm_email = normalize_email(identifier);
    const std::string norm_phone = normalize_phone(identifier);
    const std::string expected_hash = hash_password(password);

    const char* sql =
        "SELECT id, full_name, email, COALESCE(phone, ''), "
        "       COALESCE(community_name, ''), COALESCE(community_role, 'member'), COALESCE(city, ''), created_at, password_hash "
        "FROM users WHERE lower(email) = ? OR (phone IS NOT NULL AND phone = ?) LIMIT 1;";
    StmtGuard guard;
    if (sqlite3_prepare_v2(db_, sql, -1, &guard.stmt, nullptr) != SQLITE_OK) {
        throw std::runtime_error(std::string("Prepare failed: ") + sqlite3_errmsg(db_));
    }

    sqlite3_bind_text(guard.stmt, 1, norm_email.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(guard.stmt, 2, norm_phone.c_str(), -1, SQLITE_TRANSIENT);

    if (sqlite3_step(guard.stmt) == SQLITE_ROW) {
        const std::string stored_hash = col_text(guard.stmt, 8);
        if (!stored_hash.empty() && stored_hash == expected_hash) {
            User u;
            u.id = sqlite3_column_int64(guard.stmt, 0);
            u.full_name = col_text(guard.stmt, 1);
            u.email = col_text(guard.stmt, 2);
            u.phone = col_text(guard.stmt, 3);
            u.community_name = col_text(guard.stmt, 4);
            u.community_role = col_text(guard.stmt, 5);
            u.city = col_text(guard.stmt, 6);
            u.created_at = col_text(guard.stmt, 7);
            return u;
        }
    }
    return std::nullopt;
}

int64_t Database::create_campaign(int64_t owner_id,
                                  const std::string& title,
                                  const std::string& description,
                                  int64_t goal_amount_cents,
                                  const std::string& currency) {
    const char* sql =
        "INSERT INTO campaigns (owner_id, title, description, goal_amount_cents, currency) "
        "VALUES (?, ?, ?, ?, ?);";
    StmtGuard guard;
    if (sqlite3_prepare_v2(db_, sql, -1, &guard.stmt, nullptr) != SQLITE_OK) {
        throw std::runtime_error(std::string("Prepare failed: ") + sqlite3_errmsg(db_));
    }
    sqlite3_bind_int64(guard.stmt, 1, owner_id);
    sqlite3_bind_text(guard.stmt, 2, title.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(guard.stmt, 3, description.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_int64(guard.stmt, 4, goal_amount_cents);
    sqlite3_bind_text(guard.stmt, 5, currency.c_str(), -1, SQLITE_TRANSIENT);
    if (sqlite3_step(guard.stmt) != SQLITE_DONE) {
        throw std::runtime_error(std::string("Insert campaign failed: ") + sqlite3_errmsg(db_));
    }
    return sqlite3_last_insert_rowid(db_);
}

bool Database::add_contribution(int64_t campaign_id,
                                int64_t contributor_id,
                                int64_t amount_cents,
                                const std::string& note) {
    if (amount_cents <= 0) {
        return false;
    }

    exec_sql("BEGIN IMMEDIATE TRANSACTION;");
    try {
        {
            const char* insert_sql =
                "INSERT INTO contributions (campaign_id, contributor_id, amount_cents, note) "
                "VALUES (?, ?, ?, ?);";
            StmtGuard guard;
            if (sqlite3_prepare_v2(db_, insert_sql, -1, &guard.stmt, nullptr) != SQLITE_OK) {
                throw std::runtime_error(sqlite3_errmsg(db_));
            }
            sqlite3_bind_int64(guard.stmt, 1, campaign_id);
            if (contributor_id > 0) {
                sqlite3_bind_int64(guard.stmt, 2, contributor_id);
            } else {
                sqlite3_bind_null(guard.stmt, 2);
            }
            sqlite3_bind_int64(guard.stmt, 3, amount_cents);
            sqlite3_bind_text(guard.stmt, 4, note.c_str(), -1, SQLITE_TRANSIENT);
            if (sqlite3_step(guard.stmt) != SQLITE_DONE) {
                throw std::runtime_error(sqlite3_errmsg(db_));
            }
        }

        {
            const char* update_sql =
                "UPDATE campaigns "
                "SET raised_amount_cents = raised_amount_cents + ?, "
                "    status = CASE WHEN raised_amount_cents + ? >= goal_amount_cents THEN 'funded' ELSE status END "
                "WHERE id = ?;";
            StmtGuard guard;
            if (sqlite3_prepare_v2(db_, update_sql, -1, &guard.stmt, nullptr) != SQLITE_OK) {
                throw std::runtime_error(sqlite3_errmsg(db_));
            }
            sqlite3_bind_int64(guard.stmt, 1, amount_cents);
            sqlite3_bind_int64(guard.stmt, 2, amount_cents);
            sqlite3_bind_int64(guard.stmt, 3, campaign_id);
            if (sqlite3_step(guard.stmt) != SQLITE_DONE) {
                throw std::runtime_error(sqlite3_errmsg(db_));
            }
        }

        exec_sql("COMMIT;");
        return true;
    } catch (...) {
        exec_sql("ROLLBACK;");
        throw;
    }
}

std::vector<Campaign> Database::list_campaigns() const {
    const char* sql =
        "SELECT id, owner_id, title, description, goal_amount_cents, "
        "       raised_amount_cents, currency, status, created_at "
        "FROM campaigns ORDER BY id ASC;";
    StmtGuard guard;
    if (sqlite3_prepare_v2(db_, sql, -1, &guard.stmt, nullptr) != SQLITE_OK) {
        throw std::runtime_error(std::string("Prepare failed: ") + sqlite3_errmsg(db_));
    }

    std::vector<Campaign> results;
    while (sqlite3_step(guard.stmt) == SQLITE_ROW) {
        Campaign c;
        c.id = sqlite3_column_int64(guard.stmt, 0);
        c.owner_id = sqlite3_column_int64(guard.stmt, 1);
        c.title = col_text(guard.stmt, 2);
        c.description = col_text(guard.stmt, 3);
        c.goal_amount_cents = sqlite3_column_int64(guard.stmt, 4);
        c.raised_amount_cents = sqlite3_column_int64(guard.stmt, 5);
        c.currency = col_text(guard.stmt, 6);
        c.status = col_text(guard.stmt, 7);
        c.created_at = col_text(guard.stmt, 8);
        results.push_back(std::move(c));
    }
    return results;
}

std::string Database::campaigns_to_json(const std::vector<Campaign>& campaigns) {
    nlohmann::json arr = nlohmann::json::array();
    for (const auto& c : campaigns) {
        arr.push_back({
            {"id", c.id},
            {"owner_id", c.owner_id},
            {"title", c.title},
            {"description", c.description},
            {"goal_amount_cents", c.goal_amount_cents},
            {"raised_amount_cents", c.raised_amount_cents},
            {"currency", c.currency},
            {"status", c.status},
            {"created_at", c.created_at},
        });
    }
    return arr.dump();
}

} // namespace fundora
