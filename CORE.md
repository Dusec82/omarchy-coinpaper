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
