#pragma once
#include <sqlite3.h>
#include <algorithm>
#include <cctype>
#include <functional>
#include <mutex>
#include <stdexcept>
#include <string>
#include <vector>
#include "json.hpp"
#include "store.hpp" // for seed helpers + lowerStr

namespace chv {

struct Stmt {
    sqlite3_stmt* s = nullptr;
    Stmt(sqlite3* db, const std::string& sql) {
        if (sqlite3_prepare_v2(db, sql.c_str(), -1, &s, nullptr) != SQLITE_OK) {
            throw std::runtime_error(std::string("SQLite prepare error: ") + sqlite3_errmsg(db));
        }
    }
    ~Stmt() { sqlite3_finalize(s); }
    Stmt& bind(int i, const std::string& v) { sqlite3_bind_text(s, i, v.c_str(), (int)v.size(), SQLITE_TRANSIENT); return *this; }
    Stmt& bind(int i, int v) { sqlite3_bind_int(s, i, v); return *this; }
    bool step() { return sqlite3_step(s) == SQLITE_ROW; }
    void run() { sqlite3_step(s); }
    std::string text(int c) { const unsigned char* p = sqlite3_column_text(s, c); return p ? (const char*)p : ""; }
    int integer(int c) { return sqlite3_column_int(s, c); }
};

class DbStore {
    sqlite3* db_ = nullptr;
    std::recursive_mutex mu_;

    void exec(const std::string& sql) {
        char* err = nullptr;
        if (sqlite3_exec(db_, sql.c_str(), nullptr, nullptr, &err) != SQLITE_OK) {
            std::string m = err ? err : "sqlite error";
            sqlite3_free(err);
            throw std::runtime_error(m);
        }
    }

    static Json rowToChar(Stmt& st) {
        Json c = Json::makeObject();
        c["id"] = st.integer(0); c["name"] = st.text(1); c["origin"] = st.text(2); c["era"] = st.text(3);
        c["emoji"] = st.text(4); c["traits"] = st.text(5); c["description"] = st.text(6); c["color"] = st.text(7);
        return c;
    }
    static Json rowToStory(Stmt& st) {
        Json s = Json::makeObject();
        s["id"] = st.integer(0); s["characterId"] = st.integer(1); s["title"] = st.text(2); s["content"] = st.text(3);
        return s;
    }
    static Json rowToQuiz(Stmt& st) {
        Json q = Json::makeObject();
        q["id"] = st.integer(0); q["title"] = st.text(1); q["characterId"] = st.integer(2);
        try { q["questions"] = Json::parse(st.text(3)); } catch (...) { q["questions"] = Json::makeArray(); }
        return q;
    }
    static std::string clean(const std::string& v) {
        std::string o = v;
        std::replace(o.begin(), o.end(), '\'', '\'');
        return o;
    }

    int countTable(const std::string& t) {
        Stmt st(db_, "SELECT COUNT(*) FROM " + t);
        return st.step() ? st.integer(0) : 0;
    }

    void seed() {
        if (countTable("characters") == 0) {
            Stmt st(db_, "INSERT INTO characters(id,name,origin,era,emoji,traits,description,color) VALUES(?,?,?,?,?,?,?,?)");
            for (const auto& c : seedCharacters().arr) {
                sqlite3_reset(st.s);
                st.bind(1, c["id"].asInt()).bind(2, c["name"].asString()).bind(3, c["origin"].asString())
                  .bind(4, c["era"].asString()).bind(5, c["emoji"].asString()).bind(6, c["traits"].asString())
                  .bind(7, c["description"].asString()).bind(8, c["color"].asString());
                st.run();
            }
        }
        if (countTable("stories") == 0) {
            Stmt st(db_, "INSERT INTO stories(id,characterId,title,content) VALUES(?,?,?,?)");
            for (const auto& s : seedStories().arr) {
                sqlite3_reset(st.s);
                st.bind(1, s["id"].asInt()).bind(2, s["characterId"].asInt()).bind(3, s["title"].asString()).bind(4, s["content"].asString());
                st.run();
            }
        }
        if (countTable("quizzes") == 0) {
            Stmt st(db_, "INSERT INTO quizzes(id,title,characterId,questions) VALUES(?,?,?,?)");
            for (const auto& q : seedQuizzes().arr) {
                sqlite3_reset(st.s);
                st.bind(1, q["id"].asInt()).bind(2, q["title"].asString()).bind(3, q["characterId"].asInt()).bind(4, q["questions"].dump());
                st.run();
            }
        }
        Stmt pref(db_, "INSERT OR IGNORE INTO user_preferences(key,value) VALUES(?,?)");
        const char* defaults[][2] = {{"theme","\"system\""},{"fontScale","1.0"},{"language","\"en\""},{"guestMode","false"},{"notifications","true"}};
        for (auto& p : defaults) { sqlite3_reset(pref.s); pref.bind(1, p[0]).bind(2, p[1]).run(); }
    }

public:
    explicit DbStore(const std::string& path) {
        if (sqlite3_open(path.c_str(), &db_) != SQLITE_OK)
            throw std::runtime_error("Cannot open SQLite DB: " + path);
        exec("PRAGMA journal_mode=WAL; PRAGMA foreign_keys=ON;");
        exec(
            "CREATE TABLE IF NOT EXISTS characters ("
            " id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, origin TEXT DEFAULT '', era TEXT DEFAULT '',"
            " emoji TEXT DEFAULT '', traits TEXT DEFAULT '', description TEXT DEFAULT '', color TEXT DEFAULT '#8B3A2E');"
            "CREATE TABLE IF NOT EXISTS stories ("
            " id INTEGER PRIMARY KEY AUTOINCREMENT, characterId INTEGER NOT NULL, title TEXT NOT NULL, content TEXT DEFAULT '',"
            " FOREIGN KEY(characterId) REFERENCES characters(id) ON DELETE CASCADE);"
            "CREATE TABLE IF NOT EXISTS favourites ("
            " characterId INTEGER PRIMARY KEY, createdAt TEXT DEFAULT CURRENT_TIMESTAMP,"
            " FOREIGN KEY(characterId) REFERENCES characters(id) ON DELETE CASCADE);"
            "CREATE TABLE IF NOT EXISTS bookmarks ("
            " id INTEGER PRIMARY KEY AUTOINCREMENT, type TEXT DEFAULT 'story', itemId INTEGER NOT NULL, note TEXT DEFAULT '');"
            "CREATE TABLE IF NOT EXISTS quizzes ("
            " id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, characterId INTEGER DEFAULT 0, questions TEXT NOT NULL);"
            "CREATE TABLE IF NOT EXISTS user_preferences ("
            " key TEXT PRIMARY KEY, value TEXT NOT NULL);"
            "CREATE TABLE IF NOT EXISTS quiz_scores ("
            " id INTEGER PRIMARY KEY AUTOINCREMENT, quizId INTEGER NOT NULL, score INTEGER NOT NULL, total INTEGER NOT NULL,"
            " percentage INTEGER NOT NULL, createdAt TEXT DEFAULT CURRENT_TIMESTAMP);"
        );
        seed();
    }

    ~DbStore() { if (db_) sqlite3_close(db_); }

    // Characters
    Json listCharacters(const std::string& q, const std::string& origin) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Json out = Json::makeArray();
        Stmt st(db_, "SELECT id,name,origin,era,emoji,traits,description,color FROM characters ORDER BY id");
        std::string lq = lowerStr(q), lo = lowerStr(origin);
        while (st.step()) {
            Json c = rowToChar(st);
            bool ok = (lq.empty() || lowerStr(c["name"].asString() + " " + c["origin"].asString() + " " + c["traits"].asString()).find(lq) != std::string::npos)
                   && (lo.empty() || lowerStr(c["origin"].asString()).find(lo) != std::string::npos);
            if (ok) out.push(c);
        }
        return out;
    }
    Json getCharacter(int id) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Stmt st(db_, "SELECT id,name,origin,era,emoji,traits,description,color FROM characters WHERE id=?");
        st.bind(1, id);
        return st.step() ? rowToChar(st) : Json();
    }
    Json createCharacter(const Json& in) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Stmt st(db_, "INSERT INTO characters(name,origin,era,emoji,traits,description,color) VALUES(?,?,?,?,?,?,?)");
        st.bind(1, in["name"].asString()).bind(2, in["origin"].asString("")).bind(3, in["era"].asString(""))
          .bind(4, in["emoji"].asString("📖")).bind(5, in["traits"].asString(""))
          .bind(6, in["description"].asString("")).bind(7, in["color"].asString("#8B3A2E")).run();
        return getCharacter((int)sqlite3_last_insert_rowid(db_));
    }
    Json updateCharacter(int id, const Json& in) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Json cur = getCharacter(id);
        if (cur.type == Json::Null) return Json();
        for (auto k : {"name", "origin", "era", "emoji", "traits", "description", "color"})
            if (in.has(k)) cur[k] = in[k].asString();
        Stmt st(db_, "UPDATE characters SET name=?,origin=?,era=?,emoji=?,traits=?,description=?,color=? WHERE id=?");
        st.bind(1, cur["name"].asString()).bind(2, cur["origin"].asString()).bind(3, cur["era"].asString())
          .bind(4, cur["emoji"].asString()).bind(5, cur["traits"].asString()).bind(6, cur["description"].asString())
          .bind(7, cur["color"].asString()).bind(8, id).run();
        return getCharacter(id);
    }
    bool deleteCharacter(int id) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        if (getCharacter(id).type == Json::Null) return false;
        Stmt st(db_, "DELETE FROM characters WHERE id=?"); st.bind(1, id).run();
        return true;
    }

    // Stories
    Json listStories(const std::string& cid) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Json out = Json::makeArray();
        Stmt st(db_, cid.empty() ? "SELECT id,characterId,title,content FROM stories ORDER BY id" : "SELECT id,characterId,title,content FROM stories WHERE characterId=? ORDER BY id");
        if (!cid.empty()) st.bind(1, std::atoi(cid.c_str()));
        while (st.step()) out.push(rowToStory(st));
        return out;
    }
    Json getStory(int id) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Stmt st(db_, "SELECT id,characterId,title,content FROM stories WHERE id=?"); st.bind(1, id);
        return st.step() ? rowToStory(st) : Json();
    }
    Json createStory(const Json& in) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Stmt st(db_, "INSERT INTO stories(characterId,title,content) VALUES(?,?,?)");
        st.bind(1, in["characterId"].asInt(0)).bind(2, in["title"].asString("New Story")).bind(3, in["content"].asString("")).run();
        return getStory((int)sqlite3_last_insert_rowid(db_));
    }
    Json updateStory(int id, const Json& in) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Json cur = getStory(id);
        if (cur.type == Json::Null) return Json();
        if (in.has("characterId")) cur["characterId"] = in["characterId"].asInt();
        if (in.has("title")) cur["title"] = in["title"].asString();
        if (in.has("content")) cur["content"] = in["content"].asString();
        Stmt st(db_, "UPDATE stories SET characterId=?,title=?,content=? WHERE id=?");
        st.bind(1, cur["characterId"].asInt()).bind(2, cur["title"].asString()).bind(3, cur["content"].asString()).bind(4, id).run();
        return getStory(id);
    }
    bool deleteStory(int id) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        if (getStory(id).type == Json::Null) return false;
        Stmt st(db_, "DELETE FROM stories WHERE id=?"); st.bind(1, id).run();
        return true;
    }

    // Favourites
    Json listFavourites() {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Json out = Json::makeArray();
        Stmt st(db_, "SELECT characterId FROM favourites ORDER BY createdAt");
        while (st.step()) { Json f = Json::makeObject(); f["characterId"] = st.integer(0); out.push(f); }
        return out;
    }
    Json addFavourite(int cid) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Stmt st(db_, "INSERT OR IGNORE INTO favourites(characterId) VALUES(?)"); st.bind(1, cid).run();
        Json r = Json::makeObject(); r["characterId"] = cid; r["isFavourite"] = true; return r;
    }
    bool removeFavourite(int cid) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Stmt st(db_, "DELETE FROM favourites WHERE characterId=?"); st.bind(1, cid).run();
        return sqlite3_changes(db_) > 0;
    }
    Json toggleFavourite(int cid) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Stmt q(db_, "SELECT 1 FROM favourites WHERE characterId=?"); q.bind(1, cid);
        if (q.step()) { removeFavourite(cid); Json r = Json::makeObject(); r["characterId"] = cid; r["isFavourite"] = false; return r; }
        return addFavourite(cid);
    }

    // Bookmarks
    Json listBookmarks() {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Json out = Json::makeArray();
        Stmt st(db_, "SELECT id,type,itemId,note FROM bookmarks ORDER BY id");
        while (st.step()) { Json b = Json::makeObject(); b["id"] = st.integer(0); b["type"] = st.text(1); b["itemId"] = st.integer(2); b["note"] = st.text(3); out.push(b); }
        return out;
    }
    Json getBookmark(int id) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Stmt st(db_, "SELECT id,type,itemId,note FROM bookmarks WHERE id=?"); st.bind(1, id);
        if (!st.step()) return Json();
        Json b = Json::makeObject(); b["id"] = st.integer(0); b["type"] = st.text(1); b["itemId"] = st.integer(2); b["note"] = st.text(3); return b;
    }
    Json createBookmark(const Json& in) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        std::string type = in.has("type") ? in["type"].asString() : (in.has("storyId") ? "story" : "character");
        int itemId = in.has("itemId") ? in["itemId"].asInt() : (in.has("storyId") ? in["storyId"].asInt() : in["characterId"].asInt());
        Stmt st(db_, "INSERT INTO bookmarks(type,itemId,note) VALUES(?,?,?)");
        st.bind(1, type).bind(2, itemId).bind(3, in["note"].asString("")).run();
        return getBookmark((int)sqlite3_last_insert_rowid(db_));
    }
    Json updateBookmark(int id, const Json& in) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Json cur = getBookmark(id);
        if (cur.type == Json::Null) return Json();
        if (in.has("type")) cur["type"] = in["type"].asString();
        if (in.has("itemId")) cur["itemId"] = in["itemId"].asInt();
        if (in.has("note")) cur["note"] = in["note"].asString();
        Stmt st(db_, "UPDATE bookmarks SET type=?,itemId=?,note=? WHERE id=?");
        st.bind(1, cur["type"].asString()).bind(2, cur["itemId"].asInt()).bind(3, cur["note"].asString()).bind(4, id).run();
        return getBookmark(id);
    }
    bool deleteBookmark(int id) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        if (getBookmark(id).type == Json::Null) return false;
        Stmt st(db_, "DELETE FROM bookmarks WHERE id=?"); st.bind(1, id).run();
        return true;
    }

    // Quizzes + quiz scores
    Json listQuizzes() {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Json out = Json::makeArray();
        Stmt st(db_, "SELECT id,title,characterId,questions FROM quizzes ORDER BY id");
        while (st.step()) out.push(rowToQuiz(st));
        return out;
    }
    Json getQuiz(int id) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Stmt st(db_, "SELECT id,title,characterId,questions FROM quizzes WHERE id=?"); st.bind(1, id);
        return st.step() ? rowToQuiz(st) : Json();
    }
    Json createQuiz(const Json& in) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Stmt st(db_, "INSERT INTO quizzes(title,characterId,questions) VALUES(?,?,?)");
        st.bind(1, in["title"].asString("New Quiz")).bind(2, in["characterId"].asInt(0)).bind(3, in.has("questions") ? in["questions"].dump() : "[]").run();
        return getQuiz((int)sqlite3_last_insert_rowid(db_));
    }
    Json updateQuiz(int id, const Json& in) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Json cur = getQuiz(id);
        if (cur.type == Json::Null) return Json();
        if (in.has("title")) cur["title"] = in["title"].asString();
        if (in.has("characterId")) cur["characterId"] = in["characterId"].asInt();
        if (in.has("questions")) cur["questions"] = in["questions"];
        Stmt st(db_, "UPDATE quizzes SET title=?,characterId=?,questions=? WHERE id=?");
        st.bind(1, cur["title"].asString()).bind(2, cur["characterId"].asInt()).bind(3, cur["questions"].dump()).bind(4, id).run();
        return getQuiz(id);
    }
    bool deleteQuiz(int id) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        if (getQuiz(id).type == Json::Null) return false;
        Stmt st(db_, "DELETE FROM quizzes WHERE id=?"); st.bind(1, id).run();
        return true;
    }
    Json submitQuiz(int quizId, const Json& answers) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Json q = getQuiz(quizId);
        if (q.type == Json::Null || answers.type != Json::Array) return Json();
        int total = (int)q["questions"].arr.size(), score = 0;
        for (int i = 0; i < total && i < (int)answers.arr.size(); ++i)
            if (answers.arr[i].asInt(-1) == q["questions"].arr[i]["answerIndex"].asInt(-2)) ++score;
        int pct = total ? (score * 100) / total : 0;
        Stmt st(db_, "INSERT INTO quiz_scores(quizId,score,total,percentage) VALUES(?,?,?,?)");
        st.bind(1, quizId).bind(2, score).bind(3, total).bind(4, pct).run();
        Json out = Json::makeObject();
        out["id"] = (long long)sqlite3_last_insert_rowid(db_);
        out["quizId"] = quizId; out["score"] = score; out["total"] = total; out["percentage"] = pct;
        return out;
    }
    Json listQuizScores() {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Json out = Json::makeArray();
        Stmt st(db_, "SELECT id,quizId,score,total,percentage,createdAt FROM quiz_scores ORDER BY id DESC");
        while (st.step()) {
            Json r = Json::makeObject();
            r["id"] = st.integer(0); r["quizId"] = st.integer(1); r["score"] = st.integer(2);
            r["total"] = st.integer(3); r["percentage"] = st.integer(4); r["createdAt"] = st.text(5);
            out.push(r);
        }
        return out;
    }

    // User preferences (key/value JSON)
    Json getPreferences() {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        Json out = Json::makeObject();
        Stmt st(db_, "SELECT key,value FROM user_preferences");
        while (st.step()) {
            try { out[st.text(0)] = Json::parse(st.text(1)); }
            catch (...) { out[st.text(0)] = st.text(1); }
        }
        return out;
    }
    Json updatePreferences(const Json& in) {
        std::lock_guard<std::recursive_mutex> lk(mu_);
        if (in.type == Json::Object) {
            Stmt st(db_, "INSERT INTO user_preferences(key,value) VALUES(?,?) ON CONFLICT(key) DO UPDATE SET value=excluded.value");
            for (const auto& kv : in.obj) {
                sqlite3_reset(st.s);
                std::string val = kv.second.type == Json::String ? Json(kv.second.str).dump() : kv.second.dump();
                if (kv.second.type == Json::String) val = kv.second.dump(); else val = kv.second.dump();
                st.bind(1, kv.first).bind(2, val).run();
            }
        }
        return getPreferences();
    }
};

} // namespace chv
