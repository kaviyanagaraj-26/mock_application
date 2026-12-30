#pragma once
#include <functional>
#include <map>
#include <sstream>
#include <string>
#include <thread>
#include <vector>

#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <winsock2.h>
#include <ws2tcpip.h>
using SocketFd = SOCKET;
#else
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <unistd.h>
using SocketFd = int;
#endif

namespace chv {

inline std::string urlDecode(const std::string& s) {
    std::string out;
    for (size_t i = 0; i < s.size(); ++i) {
        if (s[i] == '%' && i + 2 < s.size()) {
            try {
                out += (char)std::stoi(s.substr(i + 1, 2), nullptr, 16);
                i += 2;
            } catch (...) { out += s[i]; }
        } else if (s[i] == '+') out += ' ';
        else out += s[i];
    }
    return out;
}

struct Request {
    std::string method;
    std::string path;
    std::string rawQuery;
    std::map<std::string, std::string> query;
    std::map<std::string, std::string> headers;
    std::string body;
};

struct Response {
    int status = 200;
    std::string body = "{}";
    std::string contentType = "application/json; charset=utf-8";
};

inline std::vector<std::string> splitPath(const std::string& p) {
    std::vector<std::string> parts;
    std::stringstream ss(p);
    std::string seg;
    while (std::getline(ss, seg, '/')) {
        if (!seg.empty()) parts.push_back(urlDecode(seg));
    }
    return parts;
}

class HttpServer {
public:
    using Handler = std::function<Response(const Request&)>;

    static void initSockets() {
#ifdef _WIN32
        WSADATA wsa;
        WSAStartup(MAKEWORD(2, 2), &wsa);
#endif
    }

    static void closeFd(SocketFd fd) {
#ifdef _WIN32
        closesocket(fd);
#else
        close(fd);
#endif
    }

    static std::string statusText(int code) {
        switch (code) {
            case 200: return "OK";
            case 201: return "Created";
            case 204: return "No Content";
            case 400: return "Bad Request";
            case 404: return "Not Found";
            case 409: return "Conflict";
            case 500: return "Internal Server Error";
            default: return "OK";
        }
    }

    static void run(int port, Handler handler) {
        initSockets();
        SocketFd srv = socket(AF_INET, SOCK_STREAM, 0);
        int yes = 1;
        setsockopt(srv, SOL_SOCKET, SO_REUSEADDR, (const char*)&yes, sizeof(yes));
        sockaddr_in addr{};
        addr.sin_family = AF_INET;
        addr.sin_addr.s_addr = INADDR_ANY;
        addr.sin_port = htons((unsigned short)port);
        if (bind(srv, (sockaddr*)&addr, sizeof(addr)) != 0) {
            throw std::runtime_error("Failed to bind port " + std::to_string(port));
        }
        listen(srv, 64);
        while (true) {
            SocketFd client = accept(srv, nullptr, nullptr);
            if (client < 0) continue;
            std::thread([client, handler]() {
                handleClient(client, handler);
            }).detach();
        }
    }

private:
    static bool readRequest(SocketFd fd, Request& req) {
        std::string raw;
        char buf[8192];
        while (raw.find("\r\n\r\n") == std::string::npos) {
            int n = recv(fd, buf, sizeof(buf), 0);
            if (n <= 0) return false;
            raw.append(buf, n);
            if (raw.size() > 8 * 1024 * 1024) return false;
        }
        size_t hdrEnd = raw.find("\r\n\r\n");
        std::istringstream hs(raw.substr(0, hdrEnd));
        std::string line;
        if (!std::getline(hs, line)) return false;
        if (!line.empty() && line.back() == '\r') line.pop_back();
        std::istringstream rl(line);
        std::string target;
        rl >> req.method >> target;
        while (std::getline(hs, line)) {
            if (!line.empty() && line.back() == '\r') line.pop_back();
            auto c = line.find(':');
            if (c != std::string::npos) {
                std::string k = line.substr(0, c);
                std::string v = line.substr(c + 1);
                for (auto& ch : k) ch = (char)tolower((unsigned char)ch);
                while (!v.empty() && v.front() == ' ') v.erase(v.begin());
                req.headers[k] = v;
            }
        }
        auto q = target.find('?');
        req.path = urlDecode(q == std::string::npos ? target : target.substr(0, q));
        if (q != std::string::npos) {
            req.rawQuery = target.substr(q + 1);
            std::stringstream qs(req.rawQuery);
            std::string kv;
            while (std::getline(qs, kv, '&')) {
                auto eq = kv.find('=');
                if (eq == std::string::npos) req.query[urlDecode(kv)] = "";
                else req.query[urlDecode(kv.substr(0, eq))] = urlDecode(kv.substr(eq + 1));
            }
        }
        int contentLength = 0;
        if (req.headers.count("content-length")) contentLength = std::stoi(req.headers["content-length"]);
        req.body = raw.substr(hdrEnd + 4);
        while ((int)req.body.size() < contentLength) {
            int n = recv(fd, buf, sizeof(buf), 0);
            if (n <= 0) break;
            req.body.append(buf, n);
        }
        if ((int)req.body.size() > contentLength && contentLength >= 0)
            req.body.resize(contentLength);
        return true;
    }

    static void handleClient(SocketFd fd, const Handler& handler) {
        Request req;
        if (readRequest(fd, req)) {
            Response res;
            if (req.method == "OPTIONS") {
                res.status = 204;
                res.body = "";
            } else {
                try {
                    res = handler(req);
                } catch (const std::exception& e) {
                    res.status = 400;
                    res.body = std::string("{\"error\":\"") + e.what() + "\"}";
                }
            }
            std::ostringstream out;
            out << "HTTP/1.1 " << res.status << " " << statusText(res.status) << "\r\n"
                << "Content-Type: " << res.contentType << "\r\n"
                << "Content-Length: " << res.body.size() << "\r\n"
                << "Access-Control-Allow-Origin: *\r\n"
                << "Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS\r\n"
                << "Access-Control-Allow-Headers: Content-Type, Authorization\r\n"
                << "Connection: close\r\n\r\n";
            std::string head = out.str();
            send(fd, head.c_str(), (int)head.size(), 0);
            if (!res.body.empty())
                send(fd, res.body.c_str(), (int)res.body.size(), 0);
        }
        closeFd(fd);
    }
};

} // namespace chv
