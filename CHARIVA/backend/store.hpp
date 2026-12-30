#pragma once
#include <algorithm>
#include <cctype>
#include <fstream>
#include <map>
#include <mutex>
#include <set>
#include <sstream>
#include <string>
#include <vector>
#include "json.hpp"

namespace chv {

inline std::string lowerStr(std::string s) {
    std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) { return (char)std::tolower(c); });
    return s;
}

inline Json seedCharacters() {
    struct Row { int id; const char* name; const char* origin; const char* era; const char* emoji; const char* traits; const char* desc; const char* color; };
    const Row rows[] = {
        {1, "Anansi", "West African Folklore", "Traditional", "ðŸ•·ï¸", "Clever, Trickster, Storyteller", "The clever spider trickster who brought stories to the world.", "#D97706"},
        {2, "Mulan", "Chinese Legend", "Northern Wei Dynasty", "âš”ï¸", "Brave, Loyal, Determined", "A brave warrior who disguised herself to protect her family.", "#DC2626"},
        {3, "King Arthur", "British Legend", "Medieval", "ðŸ‘‘", "Noble, Just, Leader", "The legendary king who led the Knights of the Round Table.", "#2563EB"},
        {4, "Scheherazade", "Middle Eastern Folklore", "One Thousand and One Nights", "ðŸŒ™", "Wise, Creative, Fearless", "Master storyteller who saved her life with tales of wonder.", "#7C3AED"},
        {5, "Momotaro", "Japanese Folklore", "Edo Period Tales", "ðŸ‘", "Heroic, Kind, Adventurous", "The Peach Boy born to defeat ogres and bring peace.", "#EC4899"},
        {6, "Tenali Rama", "Indian Folklore", "Vijayanagara Empire", "ðŸª”", "Witty, Wise, Humorous", "Witty poet and advisor known for his clever solutions.", "#EA580C"}
    };
    Json arr = Json::makeArray();
    for (const auto& r : rows) {
        Json j = Json::makeObject();
        j["id"] = r.id; j["name"] = r.name; j["origin"] = r.origin; j["era"] = r.era;
        j["emoji"] = r.emoji; j["traits"] = r.traits; j["description"] = r.desc; j["color"] = r.color;
        arr.push(j);
    }
    return arr;
}

inline Json seedStories() {
    struct Row { int id; int cid; const char* title; const char* body; };
    const Row rows[] = {
        {1, 1, "Anansi and the Box of Stories", "Anansi the Spider wanted to own all the stories in the world. Nyame, the sky god, agreed to give them to him in exchange for three impossible prizes: the hornets of Osebo, the python Onini, and the leopard of the jungle. Using wit and patience rather than strength, Anansi trapped each prize and brought stories to humanity."},
        {2, 2, "Hua Mulan Joins the Army", "When the emperor's conscription order called for one man from every family, Mulan's father was old and frail. Mulan cut her hair, donned his armour, and rode to war in his place. For twelve years she fought bravely, never revealing her identity, earning honour through courage and loyalty."},
        {3, 3, "Arthur and Excalibur", "Many knights tried to pull the sword from the stone, for the prophecy said only the true king could do so. Young Arthur drew it effortlessly to help his foster brother. Later guided by Merlin and the Lady of the Lake, he founded Camelot and the fellowship of the Round Table."},
        {4, 4, "A Thousand and One Nights", "To save her life and the lives of others, Scheherazade began a story each night and stopped before the dawn could end it. Night after night her tales of Sindbad, Aladdin and Ali Baba captivated the king until his heart softened and peace returned to the kingdom."},
        {5, 5, "Momotaro, the Peach Boy", "An elderly couple found a giant peach floating down the river, and from it sprang a healthy boy named Momotaro. Growing strong and kind, he set out with a dog, a monkey and a pheasant to the Island of Ogres, where their teamwork overcame the fearsome demons."},
        {6, 6, "Tenali Rama and the Court's Wisdom", "In King Krishnadevaraya's court, Tenali Rama was tested with puzzles meant to embarrass him. With quick humour and clever wordplay he turned every trap into a lesson, proving that true intelligence serves truth and justice rather than pride."}
    };
    Json arr = Json::makeArray();
    for (const auto& r : rows) {
        Json j = Json::makeObject();
        j["id"] = r.id; j["characterId"] = r.cid; j["title"] = r.title; j["content"] = r.body;
        arr.push(j);
    }
    return arr;
}

inline Json seedQuizzes() {
    Json quizzes = Json::makeArray();
    auto makeQ = [](const char* q, std::initializer_list<const char*> opts, int ans) {
        Json j = Json::makeObject();
        j["question"] = q;
        Json options = Json::makeArray();
        for (auto o : opts) options.push(o);
        j["options"] = options;
        j["answerIndex"] = ans;
        return j;
    };
    Json q1 = Json::makeObject();
    q1["id"] = 1; q1["title"] = "World Folklore Basics"; q1["characterId"] = 0;
    Json qs1 = Json::makeArray();
    qs1.push(makeQ("Which character is the spider trickster of West African folklore?", {"Mulan", "Anansi", "Momotaro", "Arthur"}, 1));
    qs1.push(makeQ("Scheherazade is the storyteller of which collection?", {"One Thousand and One Nights", "Mabinogion", "Mahabharata", "Kojiki"}, 0));
    qs1.push(makeQ("Momotaro is known in Japanese folklore as the?", {"Bamboo Boy", "Peach Boy", "Water Boy", "Rice Boy"}, 1));
    q1["questions"] = qs1;
    quizzes.push(q1);

    Json q2 = Json::makeObject();
    q2["id"] = 2; q2["title"] = "Legendary Heroes"; q2["characterId"] = 0;
    Json qs2 = Json::makeArray();
    qs2.push(makeQ("Which sword is associated with King Arthur?", {"Excalibur", "Gungnir", "Mjolnir", "Durandal"}, 0));
    qs2.push(makeQ("Mulan disguised herself to take whose place in the army?", {"Her brother", "Her father", "Her uncle", "Her husband"}, 1));
    qs2.push(makeQ("Tenali Rama served in the court of which ruler?", {"Ashoka", "Akbar", "Krishnadevaraya", "Harsha"}, 2));
    q2["questions"] = qs2;
    quizzes.push(q2);
    return quizzes;
}

struct Store {
    std::mutex mu;
    std::string filePath;
    Json characters = Json::makeArray();
    Json stories = Json::makeArray();
    Json favourites = Json::makeArray();
    Json bookmarks = Json::makeArray();
    Json quizzes = Json::makeArray();
    int nextCharId = 7;
    int nextStoryId = 7;
    int nextBookmarkId = 1;
    int nextQuizId = 3;

    explicit Store(const std::string& file) : filePath(file) {
        if (!load()) {
            characters = seedCharacters();
            stories = seedStories();
            quizzes = seedQuizzes();
            save();
        }
    }

    void save() {
        Json root = Json::makeObject();
        root["characters"] = characters;
        root["stories"] = stories;
        root["favourites"] = favourites;
        root["bookmarks"] = bookmarks;
        root["quizzes"] = quizzes;
        root["nextCharId"] = nextCharId;
        root["nextStoryId"] = nextStoryId;
        root["nextBookmarkId"] = nextBookmarkId;
        root["nextQuizId"] = nextQuizId;
        std::ofstream f(filePath, std::ios::binary | std::ios::trunc);
        if (f) f << root.dump();
    }

    bool load() {
        std::ifstream f(filePath, std::ios::binary);
        if (!f) return false;
        std::stringstream ss;
        ss << f.rdbuf();
        if (ss.str().empty()) return false;
        try {
            Json root = Json::parse(ss.str());
            characters = root["characters"];
            stories = root["stories"];
            favourites = root["favourites"];
            bookmarks = root["bookmarks"];
            quizzes = root["quizzes"];
            nextCharId = root["nextCharId"].asInt(7);
            nextStoryId = root["nextStoryId"].asInt(7);
            nextBookmarkId = root["nextBookmarkId"].asInt(1);
            nextQuizId = root["nextQuizId"].asInt(3);
            return characters.type == Json::Array;
        } catch (...) { return false; }
    }

    static Json* findById(Json& arr, int id) {
        if (arr.type != Json::Array) return nullptr;
        for (auto& item : arr.arr) if (item["id"].asInt() == id) return &item;
        return nullptr;
    }

    // Characters
    Json listCharacters(const std::string& q, const std::string& origin) {
        std::lock_guard<std::mutex> lk(mu);
        Json out = Json::makeArray();
        std::string lq = lowerStr(q), lo = lowerStr(origin);
        for (const auto& c : characters.arr) {
            bool ok = (lq.empty() || lowerStr(c["name"].asString() + " " + c["origin"].asString() + " " + c["traits"].asString()).find(lq) != std::string::npos)
                   && (lo.empty() || lowerStr(c["origin"].asString()).find(lo) != std::string::npos);
            if (ok) out.push(c);
        }
        return out;
    }
    Json getCharacter(int id) { std::lock_guard<std::mutex> lk(mu); Json* p = findById(characters, id); return p ? *p : Json(); }
    Json createCharacter(const Json& in) {
        std::lock_guard<std::mutex> lk(mu);
        Json c = Json::makeObject();
        c["id"] = nextCharId++;
        c["name"] = in.has("name") ? in["name"].asString() : "Untitled";
        c["origin"] = in.has("origin") ? in["origin"].asString() : "";
        c["era"] = in.has("era") ? in["era"].asString() : "";
        c["emoji"] = in.has("emoji") ? in["emoji"].asString() : "ðŸ“–";
        c["traits"] = in.has("traits") ? in["traits"].asString() : "";
        c["description"] = in.has("description") ? in["description"].asString() : "";
        c["color"] = in.has("color") ? in["color"].asString() : "#8B3A2E";
        characters.push(c);
        save();
        return c;
    }
    Json updateCharacter(int id, const Json& in) {
        std::lock_guard<std::mutex> lk(mu);
        Json* p = findById(characters, id);
        if (!p) return Json();
        for (auto k : {"name", "origin", "era", "emoji", "traits", "description", "color"})
            if (in.has(k)) (*p)[k] = in[k].asString();
        save();
        return *p;
    }
    bool deleteCharacter(int id) {
        std::lock_guard<std::mutex> lk(mu);
        auto it = std::find_if(characters.arr.begin(), characters.arr.end(), [id](const Json& j) { return j["id"].asInt() == id; });
        if (it == characters.arr.end()) return false;
        characters.arr.erase(it);
        save();
        return true;
    }

    // Stories
    Json listStories(const std::string& characterIdFilter) {
        std::lock_guard<std::mutex> lk(mu);
        Json out = Json::makeArray();
        for (const auto& s : stories.arr) {
            if (characterIdFilter.empty() || std::to_string(s["characterId"].asInt()) == characterIdFilter) out.push(s);
        }
        return out;
    }
    Json getStory(int id) { std::lock_guard<std::mutex> lk(mu); Json* p = findById(stories, id); return p ? *p : Json(); }
    Json createStory(const Json& in) {
        std::lock_guard<std::mutex> lk(mu);
        Json s = Json::makeObject();
        s["id"] = nextStoryId++;
        s["characterId"] = in.has("characterId") ? in["characterId"].asInt() : 0;
        s["title"] = in.has("title") ? in["title"].asString() : "New Story";
        s["content"] = in.has("content") ? in["content"].asString() : "";
        stories.push(s);
        save();
        return s;
    }
    Json updateStory(int id, const Json& in) {
        std::lock_guard<std::mutex> lk(mu);
        Json* p = findById(stories, id);
        if (!p) return Json();
        if (in.has("characterId")) (*p)["characterId"] = in["characterId"].asInt();
        if (in.has("title")) (*p)["title"] = in["title"].asString();
        if (in.has("content")) (*p)["content"] = in["content"].asString();
        save();
        return *p;
    }
    bool deleteStory(int id) {
        std::lock_guard<std::mutex> lk(mu);
        auto it = std::find_if(stories.arr.begin(), stories.arr.end(), [id](const Json& j) { return j["id"].asInt() == id; });
        if (it == stories.arr.end()) return false;
        stories.arr.erase(it);
        save();
        return true;
    }

    // Favourites
    bool isFavLocked(int characterId) const {
        for (const auto& f : favourites.arr) if (f["characterId"].asInt() == characterId) return true;
        return false;
    }
    Json listFavourites() { std::lock_guard<std::mutex> lk(mu); return favourites; }
    Json addFavourite(int characterId) {
        std::lock_guard<std::mutex> lk(mu);
        Json out = Json::makeObject();
        if (!isFavLocked(characterId)) {
            Json f = Json::makeObject();
            f["characterId"] = characterId;
            favourites.push(f);
            save();
        }
        out["characterId"] = characterId;
        out["isFavourite"] = true;
        return out;
    }
    bool removeFavourite(int characterId) {
        std::lock_guard<std::mutex> lk(mu);
        auto it = std::find_if(favourites.arr.begin(), favourites.arr.end(), [characterId](const Json& j) { return j["characterId"].asInt() == characterId; });
        if (it == favourites.arr.end()) return false;
        favourites.arr.erase(it);
        save();
        return true;
    }
    Json toggleFavourite(int characterId) {
        std::lock_guard<std::mutex> lk(mu);
        bool now = false;
        auto it = std::find_if(favourites.arr.begin(), favourites.arr.end(), [characterId](const Json& j) { return j["characterId"].asInt() == characterId; });
        if (it != favourites.arr.end()) favourites.arr.erase(it);
        else {
            Json f = Json::makeObject();
            f["characterId"] = characterId;
            favourites.push(f);
            now = true;
        }
        save();
        Json out = Json::makeObject();
        out["characterId"] = characterId;
        out["isFavourite"] = now;
        return out;
    }

    // Bookmarks
    Json listBookmarks() { std::lock_guard<std::mutex> lk(mu); return bookmarks; }
    Json getBookmark(int id) { std::lock_guard<std::mutex> lk(mu); Json* p = findById(bookmarks, id); return p ? *p : Json(); }
    Json createBookmark(const Json& in) {
        std::lock_guard<std::mutex> lk(mu);
        Json b = Json::makeObject();
        b["id"] = nextBookmarkId++;
        if (in.has("type")) b["type"] = in["type"].asString();
        else if (in.has("storyId")) b["type"] = "story";
        else b["type"] = "character";
        if (in.has("itemId")) b["itemId"] = in["itemId"].asInt();
        else if (in.has("storyId")) b["itemId"] = in["storyId"].asInt();
        else b["itemId"] = in["characterId"].asInt();
        b["note"] = in.has("note") ? in["note"].asString() : "";
        bookmarks.push(b);
        save();
        return b;
    }
    Json updateBookmark(int id, const Json& in) {
        std::lock_guard<std::mutex> lk(mu);
        Json* p = findById(bookmarks, id);
        if (!p) return Json();
        if (in.has("type")) (*p)["type"] = in["type"].asString();
        if (in.has("itemId")) (*p)["itemId"] = in["itemId"].asInt();
        if (in.has("note")) (*p)["note"] = in["note"].asString();
        save();
        return *p;
    }
    bool deleteBookmark(int id) {
        std::lock_guard<std::mutex> lk(mu);
        auto it = std::find_if(bookmarks.arr.begin(), bookmarks.arr.end(), [id](const Json& j) { return j["id"].asInt() == id; });
        if (it == bookmarks.arr.end()) return false;
        bookmarks.arr.erase(it);
        save();
        return true;
    }

    // Quizzes
    Json listQuizzes() { std::lock_guard<std::mutex> lk(mu); return quizzes; }
    Json getQuiz(int id) { std::lock_guard<std::mutex> lk(mu); Json* p = findById(quizzes, id); return p ? *p : Json(); }
    Json createQuiz(const Json& in) {
        std::lock_guard<std::mutex> lk(mu);
        Json q = Json::makeObject();
        q["id"] = nextQuizId++;
        q["title"] = in.has("title") ? in["title"].asString() : "New Quiz";
        q["characterId"] = in.has("characterId") ? in["characterId"].asInt() : 0;
        q["questions"] = in.has("questions") ? in["questions"] : Json::makeArray();
        quizzes.push(q);
        save();
        return q;
    }
    Json updateQuiz(int id, const Json& in) {
        std::lock_guard<std::mutex> lk(mu);
        Json* p = findById(quizzes, id);
        if (!p) return Json();
        if (in.has("title")) (*p)["title"] = in["title"].asString();
        if (in.has("characterId")) (*p)["characterId"] = in["characterId"].asInt();
        if (in.has("questions")) (*p)["questions"] = in["questions"];
        save();
        return *p;
    }
    bool deleteQuiz(int id) {
        std::lock_guard<std::mutex> lk(mu);
        auto it = std::find_if(quizzes.arr.begin(), quizzes.arr.end(), [id](const Json& j) { return j["id"].asInt() == id; });
        if (it == quizzes.arr.end()) return false;
        quizzes.arr.erase(it);
        save();
        return true;
    }
    Json submitQuiz(int quizId, const Json& answers) {
        std::lock_guard<std::mutex> lk(mu);
        Json* q = findById(quizzes, quizId);
        if (!q || answers.type != Json::Array) return Json();
        int total = (int)(*q)["questions"].arr.size();
        int score = 0;
        for (int i = 0; i < total && i < (int)answers.arr.size(); ++i) {
            if (answers.arr[i].asInt(-1) == (*q)["questions"].arr[i]["answerIndex"].asInt(-2)) ++score;
        }
        Json out = Json::makeObject();
        out["quizId"] = quizId;
        out["score"] = score;
        out["total"] = total;
        out["percentage"] = total ? (int)((score * 100.0) / total) : 0;
        return out;
    }
};

} // namespace chv

