#include "fundora/http_server.hpp"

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

#include <cstring>
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>

namespace fundora {
namespace {

std::string make_http_response(int status_code,
                               const std::string& status_text,
                               const std::string& content_type,
                               const std::string& body) {
    std::ostringstream res;
    res << "HTTP/1.1 " << status_code << " " << status_text << "\r\n"
        << "Content-Type: " << content_type << "\r\n"
        << "Content-Length: " << body.size() << "\r\n"
        << "Access-Control-Allow-Origin: *\r\n"
        << "Access-Control-Allow-Methods: GET, OPTIONS\r\n"
        << "Access-Control-Allow-Headers: Content-Type\r\n"
        << "Connection: close\r\n\r\n"
        << body;
    return res.str();
}

} // namespace

HttpServer::HttpServer(Database& db, uint16_t port) : db_(db), port_(port) {}

std::string HttpServer::build_response(const std::string& method, const std::string& path) const {
    if (method == "OPTIONS") {
        return make_http_response(204, "No Content", "text/plain", "");
    }

    if (method == "GET" && path == "/health") {
        return make_http_response(
            200,
            "OK",
            "application/json",
            "{\"status\":\"ok\",\"service\":\"FUNDORA C++ Backend\"}");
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
                std::string("{\"error\":\"") + ex.what() + "\"}");
        }
    }

    return make_http_response(
        404,
        "Not Found",
        "application/json",
        "{\"error\":\"Endpoint not found\"}");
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

        char buffer[4096];
        std::memset(buffer, 0, sizeof(buffer));
        const int bytes_read = recv(client_fd, buffer, sizeof(buffer) - 1, 0);
        if (bytes_read > 0) {
            std::istringstream req(buffer);
            std::string method;
            std::string path;
            req >> method >> path;

            const auto qpos = path.find('?');
            if (qpos != std::string::npos) {
                path = path.substr(0, qpos);
            }

            const std::string response = build_response(method, path);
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
