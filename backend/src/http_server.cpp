#include "fundora/http_server.hpp"

#include <nlohmann/json.hpp>

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <winsock2.h>
#include <ws2tcpip.h>
using SocketType = SOCKET;
static constexpr SocketType kInvalidSocket = INVALID_SOCKET;
static inline void close_socket(SocketType s) { closesocket(s); }
#else
#include <arpa/inet.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <unistd.h>
using SocketType = int;
static constexpr SocketType kInvalidSocket = -1;
static inline void close_socket(SocketType s) { close(s); }
#endif

#include <algorithm>
#include <cctype>
#include <cstring>
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>

namespace fundora {
namespace {

using json = nlohmann::json;

std::string make_http_response(int status_code,
                               const std::string& status_text,
                               const std::string& content_type,
                               const std::string& body) {
    std::ostringstream res;
    res << "HTTP/1.1 " << status_code << " " << status_text << "\r\n"
        << "Content-Type: " << content_type << "\r\n"
        << "Content-Length: " << body.size() << "\r\n"
        << "Access-Control-Allow-Origin: *\r\n"
        << "Access-Control-Allow-Methods: GET, POST, OPTIONS\r\n"
        << "Access-Control-Allow-Headers: Content-Type\r\n"
        << "Connection: close\r\n\r\n"
        << body;
    return res.str();
}

size_t parse_content_length(const std::string& headers) {
    std::istringstream stream(headers);
    std::string line;
    while (std::getline(stream, line)) {
        std::string lower = line;
        std::transform(lower.begin(), lower.end(), lower.begin(),
                       [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
        const std::string key = "content-length:";
        if (lower.rfind(key, 0) == 0) {
            return static_cast<size_t>(std::stoul(lower.substr(key.size())));
        }
    }
    return 0;
}

} // namespace

HttpServer::HttpServer(Database& db, uint16_t port) : db_(db), port_(port) {}

std::string HttpServer::build_response(const std::string& method,
                                       const std::string& path,
                                       const std::string& body) const {
    if (method == "OPTIONS") {
        return make_http_response(204, "No Content", "text/plain", "");
    }

    if (method == "GET" && path == "/health") {
        const json payload = {
            {"status", "ok"},
            {"service", "FUNDORA C++ Backend"},
            {"packages", {"sqlite3", "nlohmann_json", "libcurl"}},
        };
        return make_http_response(200, "OK", "application/json", payload.dump());
    }

    if (method == "POST" && path == "/api/auth/login") {
        try {
            const auto payload = json::parse(body);
            const std::string email = payload.value("email", "");
            const std::string phone = payload.value("phone", "");
            const std::string identifier = payload.value("identifier", !email.empty() ? email : phone);
            const std::string password = payload.at("password").get<std::string>();

            auto user = db_.authenticate_user(identifier, password);
            if (!user && !phone.empty() && !email.empty()) {
                user = db_.authenticate_user(phone, password);
            }
            if (!user) {
                return make_http_response(
                    401,
                    "Unauthorized",
                    "application/json",
                    json{{"error", "Invalid email/mobile number or password"}}.dump());
            }

            const std::string token = Database::hash_password(
                std::to_string(user->id) + "::" + user->email + "::session");
            const json resp = {
                {"status", "authenticated"},
                {"token", token},
                {"user", {
                    {"id", user->id},
                    {"full_name", user->full_name},
                    {"email", user->email},
                    {"phone", user->phone},
                    {"created_at", user->created_at},
                }},
            };
            return make_http_response(200, "OK", "application/json", resp.dump());
        } catch (const json::exception& ex) {
            return make_http_response(
                400,
                "Bad Request",
                "application/json",
                json{{"error", std::string("Invalid JSON: ") + ex.what()}}.dump());
        } catch (const std::exception& ex) {
            return make_http_response(
                500,
                "Internal Server Error",
                "application/json",
                json{{"error", ex.what()}}.dump());
        }
    }

    if (method == "POST" && path == "/api/auth/register") {
        try {
            const auto payload = json::parse(body);
            const std::string full_name = payload.at("full_name").get<std::string>();
            const std::string email = payload.at("email").get<std::string>();
            const std::string phone = payload.value("phone", "");
            const std::string password = payload.at("password").get<std::string>();
            const std::string community_name = payload.value("community_name", "");
            const std::string community_role = payload.value("community_role", "member");
            const std::string city = payload.value("city", "");

            const int64_t id = db_.create_user(
                full_name, email, phone, password, community_name, community_role, city);
            const json resp = {
                {"id", id},
                {"status", "registered"},
                {"user", {
                    {"id", id},
                    {"full_name", full_name},
                    {"email", Database::normalize_email(email)},
                    {"phone", Database::normalize_phone(phone)},
                    {"community_name", community_name},
                    {"community_role", community_role},
                    {"city", city},
                }},
            };
            return make_http_response(
                201,
                "Created",
                "application/json",
                resp.dump());
        } catch (const json::exception& ex) {
            return make_http_response(
                400,
                "Bad Request",
                "application/json",
                json{{"error", std::string("Invalid JSON: ") + ex.what()}}.dump());
        } catch (const std::exception& ex) {
            return make_http_response(
                400,
                "Bad Request",
                "application/json",
                json{{"error", ex.what()}}.dump());
        }
    }

    if (method == "POST" && path == "/api/auth/forgot-password") {
        try {
            const auto payload = json::parse(body);
            const std::string identifier = payload.at("identifier").get<std::string>();
            const auto user = db_.find_user_by_identifier(identifier);
            if (!user) {
                return make_http_response(
                    404,
                    "Not Found",
                    "application/json",
                    json{{"error", "No account found for that email or +91 mobile number"}}.dump());
            }
            return make_http_response(
                200,
                "OK",
                "application/json",
                json{
                    {"status", "reset_sent"},
                    {"message", "Password reset instructions sent to " + user->email + "."},
                }.dump());
        } catch (const json::exception& ex) {
            return make_http_response(
                400,
                "Bad Request",
                "application/json",
                json{{"error", std::string("Invalid JSON: ") + ex.what()}}.dump());
        }
    }

    if (method == "GET" && path == "/api/campaigns") {
        try {
            const auto campaigns = db_.list_campaigns();
            return make_http_response(
                200,
                "OK",
                "application/json",
                Database::campaigns_to_json(campaigns));
        } catch (const std::exception& ex) {
            return make_http_response(
                500,
                "Internal Server Error",
                "application/json",
                json{{"error", ex.what()}}.dump());
        }
    }

    if (method == "POST" && path == "/api/campaigns") {
        try {
            const auto payload = json::parse(body);
            const int64_t owner_id = payload.at("owner_id").get<int64_t>();
            const std::string title = payload.at("title").get<std::string>();
            const std::string description = payload.value("description", "");
            const int64_t goal_amount_cents = payload.at("goal_amount_cents").get<int64_t>();
            const std::string currency = payload.value("currency", "USD");

            const int64_t id = db_.create_campaign(owner_id, title, description, goal_amount_cents, currency);
            return make_http_response(
                201,
                "Created",
                "application/json",
                json{{"id", id}, {"status", "created"}}.dump());
        } catch (const json::exception& ex) {
            return make_http_response(
                400,
                "Bad Request",
                "application/json",
                json{{"error", std::string("Invalid JSON: ") + ex.what()}}.dump());
        } catch (const std::exception& ex) {
            return make_http_response(
                500,
                "Internal Server Error",
                "application/json",
                json{{"error", ex.what()}}.dump());
        }
    }

    if (method == "POST" && path == "/api/contributions") {
        try {
            const auto payload = json::parse(body);
            const int64_t campaign_id = payload.at("campaign_id").get<int64_t>();
            const int64_t contributor_id = payload.value("contributor_id", int64_t{0});
            const int64_t amount_cents = payload.at("amount_cents").get<int64_t>();
            const std::string note = payload.value("note", "");

            const bool ok = db_.add_contribution(campaign_id, contributor_id, amount_cents, note);
            if (!ok) {
                return make_http_response(
                    400,
                    "Bad Request",
                    "application/json",
                    json{{"error", "Contribution amount must be positive"}}.dump());
            }
            return make_http_response(
                201,
                "Created",
                "application/json",
                json{{"status", "recorded"}}.dump());
        } catch (const json::exception& ex) {
            return make_http_response(
                400,
                "Bad Request",
                "application/json",
                json{{"error", std::string("Invalid JSON: ") + ex.what()}}.dump());
        } catch (const std::exception& ex) {
            return make_http_response(
                500,
                "Internal Server Error",
                "application/json",
                json{{"error", ex.what()}}.dump());
        }
    }

    return make_http_response(
        404,
        "Not Found",
        "application/json",
        json{{"error", "Endpoint not found"}}.dump());
}

void HttpServer::serve() {
#ifdef _WIN32
    WSADATA wsa_data{};
    if (WSAStartup(MAKEWORD(2, 2), &wsa_data) != 0) {
        throw std::runtime_error("WSAStartup failed");
    }
#endif

    SocketType server_fd = socket(AF_INET, SOCK_STREAM, 0);
    if (server_fd == kInvalidSocket) {
#ifdef _WIN32
        WSACleanup();
#endif
        throw std::runtime_error("Failed to create socket");
    }

    int opt = 1;
    setsockopt(server_fd, SOL_SOCKET, SO_REUSEADDR, reinterpret_cast<const char*>(&opt), sizeof(opt));

    sockaddr_in addr{};
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    addr.sin_port = htons(port_);

    if (bind(server_fd, reinterpret_cast<sockaddr*>(&addr), sizeof(addr)) != 0) {
        close_socket(server_fd);
#ifdef _WIN32
        WSACleanup();
#endif
        throw std::runtime_error("Failed to bind port " + std::to_string(port_));
    }

    if (listen(server_fd, 16) != 0) {
        close_socket(server_fd);
#ifdef _WIN32
        WSACleanup();
#endif
        throw std::runtime_error("Failed to listen on port " + std::to_string(port_));
    }

    std::cout << "FUNDORA C++ backend listening on http://127.0.0.1:" << port_ << std::endl;

    while (true) {
        sockaddr_in client_addr{};
#ifdef _WIN32
        int client_len = sizeof(client_addr);
#else
        socklen_t client_len = sizeof(client_addr);
#endif
        SocketType client_fd = accept(server_fd, reinterpret_cast<sockaddr*>(&client_addr), &client_len);
        if (client_fd == kInvalidSocket) {
            continue;
        }

        std::string raw;
        char chunk[4096];
        size_t header_end = std::string::npos;
        size_t content_length = 0;

        while (true) {
            const int n = recv(client_fd, chunk, sizeof(chunk), 0);
            if (n <= 0) {
                break;
            }
            raw.append(chunk, static_cast<size_t>(n));
            if (header_end == std::string::npos) {
                header_end = raw.find("\r\n\r\n");
                if (header_end != std::string::npos) {
                    content_length = parse_content_length(raw.substr(0, header_end));
                }
            }
            if (header_end != std::string::npos && raw.size() >= header_end + 4 + content_length) {
                break;
            }
        }

        if (!raw.empty()) {
            std::istringstream req(raw);
            std::string method;
            std::string path;
            req >> method >> path;

            const auto qpos = path.find('?');
            if (qpos != std::string::npos) {
                path = path.substr(0, qpos);
            }

            std::string body;
            if (header_end != std::string::npos && raw.size() > header_end + 4) {
                body = raw.substr(header_end + 4, content_length > 0 ? content_length : std::string::npos);
            }

            const std::string response = build_response(method, path, body);
            send(client_fd, response.c_str(), static_cast<int>(response.size()), 0);
        }

        close_socket(client_fd);
    }

    close_socket(server_fd);
#ifdef _WIN32
    WSACleanup();
#endif
}

} // namespace fundora
