#include <algorithm>
#include <cctype>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

struct Character {
    std::string id;
    std::string name;
    std::string origin;
    std::string traits;
};

static std::string toLower(std::string s) {
    std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) { return (char)std::tolower(c); });
    return s;
}

static std::string jsonEscape(const std::string& in) {
    std::string out;
    for (char c : in) {
        switch (c) {
            case '\\': out += "\\\\"; break;
            case '"': out += "\\\""; break;
            case '\n': out += "\\n"; break;
            default: out += c; break;
        }
    }
    return out;
}

static std::string characterJson(const Character& c) {
    std::ostringstream oss;
    oss << "{"
        << "\"id\":\"" << jsonEscape(c.id) << "\","
        << "\"name\":\"" << jsonEscape(c.name) << "\","
        << "\"origin\":\"" << jsonEscape(c.origin) << "\","
        << "\"traits\":\"" << jsonEscape(c.traits) << "\""
        << "}";
    return oss.str();
}

static void printList(const std::vector<Character>& items) {
    std::cout << "[";
    for (size_t i = 0; i < items.size(); ++i) {
        std::cout << characterJson(items[i]);
        if (i + 1 < items.size()) std::cout << ",";
    }
    std::cout << "]\n";
}

int main(int argc, char** argv) {
    std::vector<Character> characters = {
        {"1", "Anansi", "West African Folklore", "Clever, Trickster, Storyteller"},
        {"2", "Mulan", "Chinese Legend", "Brave, Loyal, Determined"},
        {"3", "King Arthur", "British Legend", "Noble, Just, Leader"},
        {"4", "Scheherazade", "Middle Eastern Folklore", "Wise, Creative, Fearless"},
        {"5", "Momotaro", "Japanese Folklore", "Heroic, Kind, Adventurous"},
        {"6", "Tenali Rama", "Indian Folklore", "Witty, Wise, Humorous"}
    };

    std::string cmd = argc > 1 ? argv[1] : "list";
    if (cmd == "list") {
        printList(characters);
        return 0;
    }
    if (cmd == "get" && argc > 2) {
        std::string id = argv[2];
        for (const auto& c : characters) {
            if (c.id == id) {
                std::cout << characterJson(c) << "\n";
                return 0;
            }
        }
        std::cout << "{\"error\":\"not_found\"}\n";
        return 1;
    }
    if (cmd == "search" && argc > 2) {
        std::string q = toLower(argv[2]);
        std::vector<Character> matches;
        for (const auto& c : characters) {
            std::string hay = toLower(c.name + " " + c.origin + " " + c.traits);
            if (hay.find(q) != std::string::npos) matches.push_back(c);
        }
        printList(matches);
        return 0;
    }

    std::cout << "{\"error\":\"usage: chariva_backend [list|get <id>|search <query>]\"}\n";
    return 1;
}
