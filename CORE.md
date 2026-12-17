# Core delivery rehearsal

This branch includes the pinned [core](core/origin.json) and its
[licenses](core/ORIGIN.md) in a regular clone. The runtime still uses the
original v0.9.1 files at the project root. Do not release this intermediate
layout. Verify with `python3 -B tools/delivery.py ../coinpaper-core`. To test
an upgrade or rollback, append `--update TAG FULL_COMMIT_SHA` and run the
plugin tests. Enable release dispatch only after integration into develop
and installation of the workflow on the default branch.

## Проверка поставки

В обычный клон этой ветки включены [ядро](core/origin.json) и [лицензии](core/ORIGIN.md).
Во время работы плагин пока использует файлы v0.9.1 в корне проекта.
Промежуточная структура не предназначена для выпуска. Сверка с исходниками
выполняется командой `python3 -B tools/delivery.py ../coinpaper-core`. Для
обновления или отката добавьте `--update ТЕГ ПОЛНЫЙ_ХЕШ` и проверьте плагин.
Включать автоматические события следует после интеграции в develop и
подключения сценария в ветке по умолчанию.
