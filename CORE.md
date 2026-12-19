# Bundled Coinpaper Core

The plugin loads scenes, market data, city search and shaders from [core](core/ORIGIN.md). [core.lock](core.lock) pins the tag and commit. A normal installation needs no additional checkout.

Omarchy owns screen preferences, the bar, the active theme and the cache directory. The quote adapter checks the theme before each provider and before publishing data. QuoteFeed shares one worker per symbol and period across screens.

Keep the adapter QML in `shell/`. Omarchy can reuse compiled components by URL during a hot update. Reusing the root entry points from 0.9.1 would load the old service, which expects `assets.json` in the plugin root.

For development, verify with `python3 -B tools/delivery.py ../coinpaper-core`. To import a reviewed release, append `--update TAG FULL_COMMIT_SHA`. Keep the imported files unchanged. Run the [plugin checks](README.md#development). To undo an incompatible update, restore the previous plugin revision with its matching core.

## Встроенное ядро

Плагин загружает сцены, котировки, поиск городов и шейдеры из [core](core/ORIGIN.md). Тег и коммит закреплены в [core.lock](core.lock). Установка плагина включает ядро.

Omarchy управляет настройками экранов, панелью, активной темой и каталогом кеша. Перед запросом к каждой бирже и перед записью данных адаптер проверяет тему. QuoteFeed использует один процесс для экранов с одинаковыми активом и периодом.

Компоненты адаптера находятся в `shell/`. При горячем обновлении Omarchy может повторно использовать компоненты по их URL. Если вернуть точки входа 0.9.1 в корень, оболочка может загрузить старый сервис, который ищет там `assets.json`.

Для сверки выполните `python3 -B tools/delivery.py ../coinpaper-core`. Для импорта проверенной версии добавьте `--update ТЕГ ПОЛНЫЙ_ХЕШ`. Сохраняйте импортированные файлы без изменений. Выполните [проверки плагина](README.md#development). При несовместимости верните предыдущую версию плагина вместе с её ядром.

## Automatic updates

At 10:37 and 22:37 UTC, GitHub Actions checks the newest published Core release, including prereleases, against the pin on `develop`. Run the workflow with both inputs empty to check immediately. Automatic discovery requires a successful Core release run for the same tag and commit. Explicit tag and commit inputs are for manual review.

The read-only job verifies the import and runs offline tests. A separate job uses the built-in token to propose a PR against `develop`. Enable PR creation by Actions in this repository. A closed or open PR for the tag prevents automatic resubmission. Review the changes and test Omarchy before merging. Releases remain manual.

## Автоматические обновления

В 10:37 и 22:37 UTC GitHub Actions сверяет последний опубликованный выпуск Core, включая предварительные версии, с версией в `develop`. Для немедленной проверки запустите процесс с двумя пустыми полями. Автоматический выбор требует успешной проверки выпуска Core для того же тега и коммита. Тег и коммит можно указать вручную для отдельной проверки.

Первое задание проверяет импорт и запускает автономные тесты с правами чтения. Второе использует встроенный токен для создания PR в `develop`. Разрешите создание PR в настройках Actions репозитория. Если PR для этого тега уже открыт или закрыт, повторной заявки не будет. Перед слиянием проверьте изменения и работу в Omarchy. Выпуск выполняется вручную.
