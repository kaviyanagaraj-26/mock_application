#pragma once
#include <cctype>
#include <cmath>
#include <map>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>

namespace chv {

struct Json {
    enum Type { Null, Bool, Number, String, Array, Object } type = Null;
    bool b = false;
    double num = 0;
    std::string str;
    std::vector<Json> arr;
    std::map<std::string, Json> obj;

    Json() = default;
    Json(bool v) : type(Bool), b(v) {}
    Json(int v) : type(Number), num(v) {}
    Json(long long v) : type(Number), num((double)v) {}
    Json(double v) : type(Number), num(v) {}
    Json(const char* v) : type(String), str(v) {}
    Json(const std::string& v) : type(String), str(v) {}

    static Json makeObject() { Json j; j.type = Object; return j; }
    static Json makeArray() { Json j; j.type = Array; return j; }

    bool has(const std::string& k) const { return type == Object && obj.count(k) > 0; }
    Json& operator[](const std::string& k) {
        if (type != Object) { type = Object; }
        return obj[k];
    }
    const Json& operator[](const std::string& k) const {
        static const Json empty;
        auto it = obj.find(k);
        return (type == Object && it != obj.end()) ? it->second : empty;
    }
    void push(const Json& v) {
        if (type != Array) type = Array;
        arr.push_back(v);
    }

    std::string asString(const std::string& def = "") const {
        if (type == String) return str;
        if (type == Number) return dumpNum();
        if (type == Bool) return b ? "true" : "false";
        return def;
    }
    int asInt(int def = 0) const {
        if (type == Number) return (int)num;
        if (type == String) { try { return std::stoi(str); } catch (...) { return def; } }
        return def;
    }

    std::string dumpNum() const {
        std::ostringstream oss;
        if (std::floor(num) == num) oss << (long long)num;
        else oss << num;
        return oss.str();
    }

    static std::string escape(const std::string& in) {
        std::string out;
        for (unsigned char c : in) {
            switch (c) {
                case '"': out += "\\\""; break;
                case '\\': out += "\\\\"; break;
                case '\b': out += "\\b"; break;
                case '\f': out += "\\f"; break;
                case '\n': out += "\\n"; break;
                case '\r': out += "\\r"; break;
                case '\t': out += "\\t"; break;
                default:
                    if (c < 0x20) {
                        const char* hex = "0123456789abcdef";
                        out += "\\u00";
                        out += hex[(c >> 4) & 0xF];
                        out += hex[c & 0xF];
                    } else out += (char)c;
            }
        }
        return out;
    }

    std::string dump() const {
        switch (type) {
            case Null: return "null";
            case Bool: return b ? "true" : "false";
            case Number: return dumpNum();
            case String: return "\"" + escape(str) + "\"";
            case Array: {
                std::string out = "[";
                for (size_t i = 0; i < arr.size(); ++i) {
                    if (i) out += ",";
                    out += arr[i].dump();
                }
                return out + "]";
            }
            case Object: {
                std::string out = "{";
                bool first = true;
                for (const auto& kv : obj) {
                    if (!first) out += ",";
                    first = false;
                    out += "\"" + escape(kv.first) + "\":" + kv.second.dump();
                }
                return out + "}";
            }
        }
        return "null";
    }

    static Json parse(const std::string& text) {
        size_t pos = 0;
        Json v = parseValue(text, pos);
        skipWs(text, pos);
        return v;
    }

private:
    static void skipWs(const std::string& s, size_t& p) {
        while (p < s.size() && std::isspace((unsigned char)s[p])) ++p;
    }

    static std::string parseStr(const std::string& s, size_t& p) {
        if (p >= s.size() || s[p] != '"') throw std::runtime_error("expected string");
        ++p;
        std::string out;
        while (p < s.size()) {
            char c = s[p++];
            if (c == '"') return out;
            if (c == '\\' && p < s.size()) {
                char e = s[p++];
                switch (e) {
                    case 'n': out += '\n'; break;
                    case 'r': out += '\r'; break;
                    case 't': out += '\t'; break;
                    case 'b': out += '\b'; break;
                    case 'f': out += '\f'; break;
                    case 'u': {
                        if (p + 4 <= s.size()) {
                            unsigned int code = std::stoul(s.substr(p, 4), nullptr, 16);
                            p += 4;
                            if (code < 0x80) out += (char)code;
                            else if (code < 0x800) {
                                out += (char)(0xC0 | (code >> 6));
                                out += (char)(0x80 | (code & 0x3F));
                            } else {
                                out += (char)(0xE0 | (code >> 12));
                                out += (char)(0x80 | ((code >> 6) & 0x3F));
                                out += (char)(0x80 | (code & 0x3F));
                            }
                            break;
                        }
                    }
                    default: out += e;
                }
            } else out += c;
        }
        throw std::runtime_error("unterminated string");
    }

    static Json parseValue(const std::string& s, size_t& p) {
        skipWs(s, p);
        if (p >= s.size()) return Json();
        char c = s[p];
        if (c == '{') {
            ++p;
            Json j = Json::makeObject();
            skipWs(s, p);
            if (p < s.size() && s[p] == '}') { ++p; return j; }
            while (p < s.size()) {
                skipWs(s, p);
                std::string key = parseStr(s, p);
                skipWs(s, p);
                if (p < s.size() && s[p] == ':') ++p;
                j.obj[key] = parseValue(s, p);
                skipWs(s, p);
                if (p < s.size() && s[p] == ',') { ++p; continue; }
                if (p < s.size() && s[p] == '}') { ++p; break; }
                break;
            }
            return j;
        }
        if (c == '[') {
            ++p;
            Json j = Json::makeArray();
            skipWs(s, p);
            if (p < s.size() && s[p] == ']') { ++p; return j; }
            while (p < s.size()) {
                j.arr.push_back(parseValue(s, p));
                skipWs(s, p);
                if (p < s.size() && s[p] == ',') { ++p; continue; }
                if (p < s.size() && s[p] == ']') { ++p; break; }
                break;
            }
            return j;
        }
        if (c == '"') return Json(parseStr(s, p));
        if (s.compare(p, 4, "true") == 0) { p += 4; return Json(true); }
        if (s.compare(p, 5, "false") == 0) { p += 5; return Json(false); }
        if (s.compare(p, 4, "null") == 0) { p += 4; return Json(); }
        size_t start = p;
        while (p < s.size() && (std::isdigit((unsigned char)s[p]) || s[p] == '-' || s[p] == '+' || s[p] == '.' || s[p] == 'e' || s[p] == 'E')) ++p;
        if (p == start) throw std::runtime_error("invalid json");
        return Json(std::stod(s.substr(start, p - start)));
    }
};

} // namespace chv
