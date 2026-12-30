#include <cstdlib>
#include <iostream>
#include "http_server.hpp"
#include "db_store.hpp"

using namespace chv;

static Response jsonRes(int status, const Json& j) {
    Response r;
    r.status = status;
    r.body = j.dump();
    return r;
}

static Json errJson(const std::string& msg) {
    Json j = Json::makeObject();
    j["error"] = msg;
    return j;
}

int main(int argc, char** argv) {
    int port = argc > 1 ? std::atoi(argv[1]) : 8081;
    const char* envPort = std::getenv("CHARIVA_API_PORT");
    if (envPort && std::atoi(envPort) > 0) port = std::atoi(envPort);
    const char* cloudPort = std::getenv("PORT");
    if (cloudPort && std::atoi(cloudPort) > 0) port = std::atoi(cloudPort);

    std::string dbPath = argc > 2 ? argv[2] : "chariva.db";
    const char* envDb = std::getenv("CHARIVA_DB");
    if (envDb) dbPath = envDb;
    DbStore store(dbPath);

    HttpServer::run(port, [&store](const Request& req) -> Response {
        auto seg = splitPath(req.path);
        if (seg.empty()) {
            Json info = Json::makeObject();
            info["name"] = "CHARIVA API";
            info["version"] = "1.0";
            info["endpoints"] = "/api/characters, /api/stories, /api/favourites, /api/bookmarks, /api/quizzes";
            return jsonRes(200, info);
        }
        if (seg[0] != "api") return jsonRes(404, errJson("Not found"));
        std::string res = seg.size() > 1 ? seg[1] : "";

        if (res == "health") {
            Json h = Json::makeObject();
            h["status"] = "ok";
            h["service"] = "chariva-api";
            return jsonRes(200, h);
        }

        Json body = Json::makeObject();
        if (!req.body.empty() && req.method != "GET") {
            try { body = Json::parse(req.body); } catch (...) { return jsonRes(400, errJson("Invalid JSON body")); }
        }

        // Preferences & Quiz Scores
        if (res == "preferences") {
            if (req.method == "GET") return jsonRes(200, store.getPreferences());
            if (req.method == "PUT" || req.method == "POST" || req.method == "PATCH") return jsonRes(200, store.updatePreferences(body));
        }
        if (res == "quiz-scores" || res == "quiz_scores") {
            if (req.method == "GET") return jsonRes(200, store.listQuizScores());
        }

        // Characters
        if (res == "characters") {
            if (seg.size() == 2) {
                if (req.method == "GET") {
                    std::string q = req.query.count("search") ? req.query.at("search") : "";
                    std::string o = req.query.count("origin") ? req.query.at("origin") : "";
                    return jsonRes(200, store.listCharacters(q, o));
                }
                if (req.method == "POST") {
                    if (!body.has("name")) return jsonRes(400, errJson("name is required"));
                    return jsonRes(201, store.createCharacter(body));
                }
            } else if (seg.size() == 3) {
                int id = std::atoi(seg[2].c_str());
                if (req.method == "GET") {
                    Json c = store.getCharacter(id);
                    return c.type == Json::Null ? jsonRes(404, errJson("Character not found")) : jsonRes(200, c);
                }
                if (req.method == "PUT" || req.method == "PATCH") {
                    Json c = store.updateCharacter(id, body);
                    return c.type == Json::Null ? jsonRes(404, errJson("Character not found")) : jsonRes(200, c);
                }
                if (req.method == "DELETE") {
                    return store.deleteCharacter(id) ? jsonRes(200, Json::makeObject()) : jsonRes(404, errJson("Character not found"));
                }
            }
        }

        // Stories
        if (res == "stories") {
            if (seg.size() == 2) {
                if (req.method == "GET") {
                    std::string cid = req.query.count("characterId") ? req.query.at("characterId") : "";
                    return jsonRes(200, store.listStories(cid));
                }
                if (req.method == "POST") {
                    if (!body.has("title")) return jsonRes(400, errJson("title is required"));
                    return jsonRes(201, store.createStory(body));
                }
            } else if (seg.size() == 3) {
                int id = std::atoi(seg[2].c_str());
                if (req.method == "GET") {
                    Json s = store.getStory(id);
                    return s.type == Json::Null ? jsonRes(404, errJson("Story not found")) : jsonRes(200, s);
                }
                if (req.method == "PUT" || req.method == "PATCH") {
                    Json s = store.updateStory(id, body);
                    return s.type == Json::Null ? jsonRes(404, errJson("Story not found")) : jsonRes(200, s);
                }
                if (req.method == "DELETE") {
                    return store.deleteStory(id) ? jsonRes(200, Json::makeObject()) : jsonRes(404, errJson("Story not found"));
                }
            }
        }

        // Favourites
        if (res == "favourites" || res == "favorites") {
            if (seg.size() == 2) {
                if (req.method == "GET") return jsonRes(200, store.listFavourites());
                if (req.method == "POST") {
                    int cid = body.has("characterId") ? body["characterId"].asInt() : body["id"].asInt();
                    if (cid <= 0) return jsonRes(400, errJson("characterId is required"));
                    return jsonRes(201, store.addFavourite(cid));
                }
            } else if (seg.size() == 3) {
                int cid = std::atoi(seg[2].c_str());
                if (req.method == "POST") return jsonRes(201, store.addFavourite(cid));
                if (req.method == "DELETE") return jsonRes(store.removeFavourite(cid) ? 200 : 404, store.listFavourites());
            } else if (seg.size() == 4 && seg[3] == "toggle" && req.method == "POST") {
                return jsonRes(200, store.toggleFavourite(std::atoi(seg[2].c_str())));
            }
        }

        // Bookmarks
        if (res == "bookmarks") {
            if (seg.size() == 2) {
                if (req.method == "GET") return jsonRes(200, store.listBookmarks());
                if (req.method == "POST") return jsonRes(201, store.createBookmark(body));
            } else if (seg.size() == 3) {
                int id = std::atoi(seg[2].c_str());
                if (req.method == "GET") {
                    Json b = store.getBookmark(id);
                    return b.type == Json::Null ? jsonRes(404, errJson("Bookmark not found")) : jsonRes(200, b);
                }
                if (req.method == "PUT" || req.method == "PATCH") {
                    Json b = store.updateBookmark(id, body);
                    return b.type == Json::Null ? jsonRes(404, errJson("Bookmark not found")) : jsonRes(200, b);
                }
                if (req.method == "DELETE") {
                    return store.deleteBookmark(id) ? jsonRes(200, Json::makeObject()) : jsonRes(404, errJson("Bookmark not found"));
                }
            }
        }

        // Quizzes
        if (res == "quizzes") {
            if (seg.size() == 2) {
                if (req.method == "GET") return jsonRes(200, store.listQuizzes());
                if (req.method == "POST") return jsonRes(201, store.createQuiz(body));
            } else if (seg.size() == 3) {
                int id = std::atoi(seg[2].c_str());
                if (req.method == "GET") {
                    Json q = store.getQuiz(id);
                    return q.type == Json::Null ? jsonRes(404, errJson("Quiz not found")) : jsonRes(200, q);
                }
                if (req.method == "PUT" || req.method == "PATCH") {
                    Json q = store.updateQuiz(id, body);
                    return q.type == Json::Null ? jsonRes(404, errJson("Quiz not found")) : jsonRes(200, q);
                }
                if (req.method == "DELETE") {
                    return store.deleteQuiz(id) ? jsonRes(200, Json::makeObject()) : jsonRes(404, errJson("Quiz not found"));
                }
            } else if (seg.size() == 4 && seg[3] == "submit" && req.method == "POST") {
                Json r = store.submitQuiz(std::atoi(seg[2].c_str()), body["answers"]);
                return r.type == Json::Null ? jsonRes(404, errJson("Quiz not found or invalid answers")) : jsonRes(200, r);
            }
        }

        return jsonRes(404, errJson("Endpoint not found"));
    });

    return 0;
}

