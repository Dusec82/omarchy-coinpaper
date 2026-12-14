# Landscape data and astronomy

[GeoNames](https://www.geonames.org/) provides the geographical data under
[Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/).
The SQLite database is a modified extract of the December 14, 2026 download
of [cities15000.zip](https://download.geonames.org/export/dump/cities15000.zip)
and [admin1CodesASCII.txt](https://download.geonames.org/export/dump/admin1CodesASCII.txt).
The build joins administrative names, keeps geographic identifiers, coordinates,
population and time zones, and indexes normalized names, ASCII spellings and
Cyrillic aliases. To rebuild with local copies, run from the project root

```sh
python3 tools/build_cities.py cities15000.zip admin1CodesASCII.txt
```

[SunCalc 2.1.4](https://github.com/mourner/suncalc) by Volodymyr Agafonkin
is bundled as SunCalc.mjs (original index.js). Its [BSD license](SunCalc-LICENSE.txt)
applies to that file.
