"""Build the offline city index from GeoNames cities15000.zip and admin1CodesASCII.txt."""
import io
import sqlite3
import sys
import zipfile
from pathlib import Path
from contextlib import closing

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from cities import normalize


def build(archive, divisions, output):
    regions = dict(line.split('\t')[:2] for line in Path(divisions).read_text().splitlines())
    with closing(sqlite3.connect(output)) as db, zipfile.ZipFile(archive) as source:
        db.executescript("""
            DROP TABLE IF EXISTS cities;
            DROP TABLE IF EXISTS names;
            CREATE TABLE cities(id INTEGER PRIMARY KEY, name TEXT, country TEXT,
                region TEXT, lat REAL, lon REAL, timezone TEXT, population INTEGER);
            CREATE TABLE names(key TEXT, city INTEGER, PRIMARY KEY(key, city)) WITHOUT ROWID;
        """)
        with io.TextIOWrapper(source.open('cities15000.txt'), encoding='utf8') as rows:
            for row in rows:
                fields = row.rstrip('\n').split('\t')
                gid, name, ascii_name, aliases, lat, lon = fields[:6]
                country = fields[8]
                region = regions.get(country + '.' + fields[10], '')
                db.execute('INSERT INTO cities VALUES(?,?,?,?,?,?,?,?)',
                           (gid, name, country, region, lat, lon, fields[17], fields[14]))
                keys = {normalize(name), normalize(ascii_name)}
                keys.update(normalize(a) for a in aliases.split(',')
                            if any('\u0400' <= ch <= '\u04ff' for ch in a))
                db.executemany('INSERT INTO names VALUES(?,?)',
                               ((key, gid) for key in sorted(keys) if key))
        db.commit()
        db.execute('VACUUM')


if __name__ == '__main__':
    build(sys.argv[1], sys.argv[2], ROOT / 'data/cities.db')
