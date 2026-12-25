# Coinpaper Live privacy

[English](#english) · [Русский](#русский)

## English

This describes the bundled plugin in version 0.9.6. Coinpaper has no analytics or advertising service. City search, sky calculations and seasonal effects run locally. You choose the city yourself. The plugin does not look up your location automatically.

### Network requests

| Recipient | When | Information in the request |
| --- | --- | --- |
| Coinbase Exchange (`api.exchange.coinbase.com`), then Kraken (`api.kraken.com`) and Bitstamp (`www.bitstamp.net`) on failure | On activation, on reconnect, once more after a failed startup or reconnect request, and roughly once a minute while the theme and price refresh are active | USD trading pair, candle interval and, depending on the request, time bounds or candle count. The quote client identifies itself as Coinpaper Core with a version string. |
| GitHub (`api.github.com`) | Normally once every 24 hours while the plugin is enabled, even with another theme or price refresh off | Latest release request for `Dusec82/omarchy-coinpaper` with a Coinpaper Live user agent. The installed version is compared locally. |

Each distinct asset and range in use has a shared feed. Providers can infer the assets you follow and may infer the chart range. As with other web requests, recipients can see the source IP address, request time and HTTP headers. Their own privacy and retention policies apply. Coinpaper does not include city searches, coordinates, display identifiers or window information in these requests.

Turn off price refresh or switch themes to stop new market requests. Pausing animation or locking the screen leaves price updates running. Disable the plugin to stop both kinds of periodic requests. Opening release notes or starting an update initiates separate network activity through your browser or Omarchy and Git, using their own settings.

### Data on this computer

| Path | Contents |
| --- | --- |
| `~/.config/omarchy/coinpaper-live.json` | City and coordinates, display preferences, assets and ranges. Per-display keys can include make, model and serial number or connector name. |
| `~/.local/state/coinpaper-live/` | Cached market snapshots by asset and range, release tag, check time and lock files. |
| `~/.config/omarchy/themes/coinpaper-live/` | Local copy of the bundled theme. |

These files can remain after removal. To clear them, switch to another theme, remove the plugin and delete only the listed files and directories after saving any customizations. For just the city, clear the city selection in Landscape. Review settings before sharing them.

## Русский

Описание относится к версии 0.9.6. В Coinpaper нет сервисов аналитики и рекламы. Поиск города, расчёт положения небесных тел и смена сезонов работают локально. Город выбирает пользователь. Плагин не определяет местоположение автоматически.

### Сетевые запросы

| Получатель | Когда | Что передаётся |
| --- | --- | --- |
| Coinbase Exchange (`api.exchange.coinbase.com`), при сбое по очереди Kraken (`api.kraken.com`) и Bitstamp (`www.bitstamp.net`) | При активации, восстановлении связи и примерно раз в минуту. Возможен один повтор после ошибки при запуске или восстановлении связи, пока активна тема и включено обновление котировок | Торговая пара с долларом США, интервал свечей и, в зависимости от запроса, границы времени или число свечей. Клиент указывает название Coinpaper Core и строку версии. |
| GitHub (`api.github.com`) | Обычно раз в 24 часа, пока плагин включён, даже при другой теме или выключенном обновлении цен | Запрос последнего релиза `Dusec82/omarchy-coinpaper` с указанием имени клиента Coinpaper Live. Сравнение с установленной версией происходит локально. |

Экраны с одинаковым активом и диапазоном используют общий поток котировок. Биржи видят, какие активы вас интересуют, и могут предположить выбранный диапазон. Как и при других веб-запросах, получателям доступны исходный IP-адрес, время запроса и HTTP-заголовки. Каждый сервис применяет собственные правила обработки и хранения данных. Coinpaper не включает в эти запросы поисковые фразы, координаты, идентификаторы мониторов и сведения об окнах.

Чтобы прекратить новые запросы котировок, выключите обновление цен или смените тему. Приостановка анимаций и блокировка экрана сохраняют обновление цен. Чтобы прекратить оба вида периодических запросов, отключите плагин. Открытие страницы релиза и запуск обновления вызывают отдельные сетевые обращения браузера или Omarchy и Git с их собственными настройками.

### Данные на компьютере

| Путь | Содержимое |
| --- | --- |
| `~/.config/omarchy/coinpaper-live.json` | Город и координаты, настройки экранов, активы и диапазоны. Ключи экранов могут содержать производителя, модель и серийный номер или название разъёма. |
| `~/.local/state/coinpaper-live/` | Кеш котировок по активам и диапазонам, тег релиза, время проверки и файлы блокировки. |
| `~/.config/omarchy/themes/coinpaper-live/` | Локальная копия темы. |

После удаления плагина эти данные могут остаться. Для полной очистки переключитесь на другую тему, удалите плагин и после сохранения нужных настроек удалите только перечисленные файлы и каталоги. Чтобы сбросить только город, очистите выбор города в Landscape. Перед отправкой настроек другим людям проверьте их содержимое.
