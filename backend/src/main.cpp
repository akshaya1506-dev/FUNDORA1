#include "fundora/database.hpp"
#include "fundora/http_server.hpp"

#include <cstdint>
#include <iostream>
#include <string>

int main(int argc, char* argv[]) {
    std::string db_path = "database/fundora.db";
    std::string schema_path = "database/schema.sql";
    std::string seed_path;
    uint16_t port = 8080;
    bool init_only = false;

    for (int i = 1; i < argc; ++i) {
        std::string arg = argv[i];
        if (arg == "--db" && i + 1 < argc) {
            db_path = argv[++i];
        } else if (arg == "--schema" && i + 1 < argc) {
            schema_path = argv[++i];
        } else if (arg == "--seed" && i + 1 < argc) {
            seed_path = argv[++i];
        } else if (arg == "--port" && i + 1 < argc) {
            port = static_cast<uint16_t>(std::stoi(argv[++i]));
        } else if (arg == "--init-only") {
            init_only = true;
        }
    }

    try {
        fundora::Database db(db_path);
        if (!schema_path.empty()) {
            db.exec_file(schema_path);
        }
        if (!seed_path.empty()) {
            db.exec_file(seed_path);
        }
        db.ensure_demo_auth_account();

        const auto campaigns = db.list_campaigns();
        std::cout << "Database ready (" << db_path << ") — "
                  << campaigns.size() << " campaign(s) loaded." << std::endl;

        if (init_only) {
            std::cout << fundora::Database::campaigns_to_json(campaigns) << std::endl;
            return 0;
        }

        fundora::HttpServer server(db, port);
        server.serve();
        return 0;
    } catch (const std::exception& ex) {
        std::cerr << "FUNDORA backend error: " << ex.what() << std::endl;
        return 1;
    }
}
