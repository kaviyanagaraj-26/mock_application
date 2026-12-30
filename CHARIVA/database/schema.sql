CREATE TABLE IF NOT EXISTS characters (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  origin TEXT NOT NULL,
  era TEXT NOT NULL,
  traits TEXT NOT NULL,
  description TEXT NOT NULL,
  story TEXT DEFAULT ''
);
CREATE TABLE IF NOT EXISTS favorites (
  character_id INTEGER PRIMARY KEY REFERENCES characters(id) ON DELETE CASCADE,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP
);
INSERT OR IGNORE INTO characters (id,name,origin,era,traits,description) VALUES (1,'Anansi','West African Folklore','Traditional','Clever, Trickster, Storyteller','The clever spider trickster who brought stories to the world.');
INSERT OR IGNORE INTO characters (id,name,origin,era,traits,description) VALUES (2,'Mulan','Chinese Legend','Northern Wei Dynasty','Brave, Loyal, Determined','A brave warrior who disguised herself to protect her family.');
INSERT OR IGNORE INTO characters (id,name,origin,era,traits,description) VALUES (3,'King Arthur','British Legend','Medieval','Noble, Just, Leader','Legendary king who led the Knights of the Round Table.');
INSERT OR IGNORE INTO characters (id,name,origin,era,traits,description) VALUES (4,'Scheherazade','Middle Eastern Folklore','One Thousand and One Nights','Wise, Creative, Fearless','Master storyteller who saved her life with tales of wonder.');
INSERT OR IGNORE INTO characters (id,name,origin,era,traits,description) VALUES (5,'Momotaro','Japanese Folklore','Edo Period Tales','Heroic, Kind, Adventurous','The Peach Boy born to defeat ogres and bring peace.');
INSERT OR IGNORE INTO characters (id,name,origin,era,traits,description) VALUES (6,'Tenali Rama','Indian Folklore','Vijayanagara Empire','Witty, Wise, Humorous','Witty poet and advisor known for his clever solutions.');
