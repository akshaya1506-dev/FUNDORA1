#pragma once

#include "fundora/database.hpp"

#include <cstdint>
#include <string>

namespace fundora {

class HttpServer {
public:
    HttpServer(Database& db, uint16_t port = 8080);

    // Starts the blocking HTTP/1.1 API server on 127.0.0.1:<port>.
    void serve();

private:
    std::string build_response(const std::string& method, const std::string& path) const;

    Database& db_;
    uint16_t port_;
};

} // namespace fundora
