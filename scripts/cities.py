"""Local prefix search. The QML picker launches this only after typing stops."""
import json
import sqlite3
import sys
import unicodedata
from pathlib import Path
from contextlib import closing

DATABASE = Path(__file__).resolve().parents[1] / 'data/cities.db'


def normalize(text):
    lower = text.strip().casefold().replace('ё', 'е')
    return ''.join(c for c in unicodedata.normalize('NFD', lower)
                   if not unicodedata.combining(c) and not c.isspace() and c not in "-'’.")


def search(text):
    key = normalize(text)
    if not key:
        return []
    with closing(sqlite3.connect(DATABASE.as_uri() + '?mode=ro', uri=True)) as db:
        db.row_factory = sqlite3.Row
        rows = db.execute("""
            SELECT id, name, country, region, lat, lon, timezone
            FROM names JOIN cities ON city=id
            WHERE key >= ? AND key < ?
            GROUP BY id
            ORDER BY max(key = ?) DESC, population DESC, id LIMIT 20
        """, (key, key + chr(0x10ffff), key))
        return [dict(row) for row in rows]


if __name__ == '__main__':
    print(json.dumps(search(sys.argv[1])))
