#include "fundora/database.hpp"

#include <sqlite3.h>

#include <fstream>
#include <sstream>
#include <stdexcept>
#include <utility>

namespace fundora {
namespace {

std::string json_escape(const std::string& input) {
    std::ostringstream out;
    for (unsigned char c : input) {
        switch (c) {
            case '"':  out << "\\\""; break;
            case '\\': out << "\\\\"; break;
            case '\b': out << "\\b";  break;
            case '\f': out << "\\f";  break;
            case '\n': out << "\\n";  break;
            case '\r': out << "\\r";  break;
            case '\t': out << "\\t";  break;
            default:
                if (c < 0x20) {
                    out << "\\u00";
                    const char hex[] = "0123456789abcdef";
                    out << hex[(c >> 4) & 0xF] << hex[c & 0xF];
                } else {
                    out << static_cast<char>(c);
                }
        }
    }
    return out.str();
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

int64_t Database::create_user(const std::string& full_name, const std::string& email) {
    const char* sql = "INSERT INTO users (full_name, email) VALUES (?, ?);";
    StmtGuard guard;
    if (sqlite3_prepare_v2(db_, sql, -1, &guard.stmt, nullptr) != SQLITE_OK) {
        throw std::runtime_error(std::string("Prepare failed: ") + sqlite3_errmsg(db_));
    }
    sqlite3_bind_text(guard.stmt, 1, full_name.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(guard.stmt, 2, email.c_str(), -1, SQLITE_TRANSIENT);
    if (sqlite3_step(guard.stmt) != SQLITE_DONE) {
        throw std::runtime_error(std::string("Insert user failed: ") + sqlite3_errmsg(db_));
    }
    return sqlite3_last_insert_rowid(db_);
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
    std::ostringstream out;
    out << "[";
    for (size_t i = 0; i < campaigns.size(); ++i) {
        const auto& c = campaigns[i];
        if (i > 0) {
            out << ",";
        }
        out << "{"
            << "\"id\":" << c.id << ","
            << "\"owner_id\":" << c.owner_id << ","
            << "\"title\":\"" << json_escape(c.title) << "\","
            << "\"description\":\"" << json_escape(c.description) << "\","
            << "\"goal_amount_cents\":" << c.goal_amount_cents << ","
            << "\"raised_amount_cents\":" << c.raised_amount_cents << ","
            << "\"currency\":\"" << json_escape(c.currency) << "\","
            << "\"status\":\"" << json_escape(c.status) << "\","
            << "\"created_at\":\"" << json_escape(c.created_at) << "\""
            << "}";
    }
    out << "]";
    return out.str();
}

} // namespace fundora
