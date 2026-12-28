# Coinpaper Live

Track **BTC, ETH or SOL** in USD on the Omarchy bar. Choose a different asset and live wallpaper for each display. In Landscape, the sun and moon follow the sky above your chosen city.

**0.9.8** · [Latest published release](https://github.com/Dusec82/omarchy-coinpaper/releases/latest) · English and Russian menus follow the Omarchy language setting. Other languages fall back to English.

[Install](#install) · [Screenshots](#screenshots) · [English](#english) · [По-русски](#русский) · [Changelog](CHANGELOG.md) · [Security](SECURITY.md) · [Privacy](PRIVACY.md)

[![Aurora showing BTC with a green price line, daily high and low](preview.png)](preview.png)

## Install

Tested on Omarchy 4.6.1 with Hyprland and Omarchy Shell. Omarchy uses Git and jq to install plugins. Coinpaper uses Python 3, its standard SQLite module and `timeout` from coreutils. The shaders, astronomical calculations and city index are included.

```bash
omarchy plugin add https://github.com/Dusec82/omarchy-coinpaper.git --enable
```

Choose a bar section if prompted. Click the asset symbol on the bar, pick a scene and select **Apply Coinpaper Live theme**. This changes your system palette and wallpaper. The price updater runs inside the plugin. No API key, account or separate service is required.

**Upgrading an existing installation?** For a Git installation, run the command below once. Your existing preferences become the defaults for new displays. After updating, run `omarchy restart shell` or sign out and back in, even if the menu already shows the new version.

```bash
omarchy plugin update org.dusec.coinpaper
```

**Troubleshooting.** If the add command reports a shell timeout after cloning, wait for the shell to respond and run `omarchy plugin list --json`. If Coinpaper is listed but disabled, run `omarchy plugin enable org.dusec.coinpaper`. If it is already enabled, no further action is needed.

## Screenshots

[![Two displays at the same instant, BTC in Aurora and ETH in a moonlit Landscape](multi-monitor.png)](multi-monitor.png)

*Two independent scenes rendered side by side. Wallpaper previews use simulated prices. The menu screenshots below show live quotes at capture time. Click for full resolution.*

| Spring · Moscow | Summer · Moscow |
| --- | --- |
| [![Spring greenery](landscape-spring.png)](landscape-spring.png) | [![Summer mountain ridge](landscape-day.png)](landscape-day.png) |
| **Autumn · Moscow** | **Winter · Moscow** |
| [![Copper forest in autumn](landscape-autumn.png)](landscape-autumn.png) | [![Snow on slopes and pine branches](landscape-winter.png)](landscape-winter.png) |
| **Landscape · ETH** | **Aurora · BTC** |
| [![Full moon and red summit beacon](landscape-night.png)](landscape-night.png) | [![Red aurora during a decline](aurora-down.png)](aurora-down.png) |
| **Terminal · SOL** | **Blueprint · BTC** |
| [![Candles and trading volume](terminal.png)](terminal.png) | [![Price reticle on a drafting grid](blueprint.png)](blueprint.png) |

[![Zen with ETH and a gold price line](zen.png)](zen.png)

### Menu · Меню

| Built-in display · Terminal · BTC 24H | External 4K display · Landscape · ETH 30D |
| --- | --- |
| [![English menu showing the built-in display and the 24-hour range](menu-terminal-en.png)](menu-terminal-en.png) | [![Меню на русском с настройками внешнего экрана и диапазоном 30 дней](menu-landscape-ru.png)](menu-landscape-ru.png) |
| [English](menu-terminal-en.png) · [Русский](menu-terminal-ru.png) | [English](menu-landscape-en.png) · [Русский](menu-landscape-ru.png) |

## English

**What's new in 0.9.8**

[Coinpaper Core 0.1.5](CORE.md) adds a halo around the latest price in Aurora and keeps both edges of the chart fill sharp. Terminal adds a price scale and briefly highlights the current price on updates. In Blueprint, the high and low labels stay clear of the reticle.

In Landscape, sunlight and moonlight shape the mountain lighting. Stars vary in color and brightness, the dark side of the Moon shows a faint glow, and the beacon adjusts to the time of day. Pausing a chart now finishes its color transition immediately.

After updating, run `omarchy restart shell` or sign in again to load the new scenes, even if the menu already shows 0.9.8.

**What's new in 0.9.7**

With [Coinpaper Core 0.1.3](CORE.md), Landscape faces north for cities south of the equator. The Sun and Moon rise on the right and set on the left. The menu and panel tooltip can suggest checking the system clock when quotes are unavailable. After updating, run `omarchy restart shell` or sign in again to load the new code.

**What's new in 0.9.5**

The Update button opens Omarchy’s standard diff and confirmation prompt. To review the changes when upgrading from 0.9.3 or 0.9.4, run `omarchy plugin update org.dusec.coinpaper` in a terminal.

**What's new in 0.9.4**

Restored all five scene thumbnails and English and Russian menu labels after updating from 0.9.3.

**What's new in 0.9.3**

[Coinpaper Core 0.1.1](CORE.md) tries another exchange when the latest candles show at least five minutes without trades. The 24H chart resumes after a long pause, and a valid quote can replace one dated in the future after a clock correction.

**What's new in 0.9.2**

Coinpaper Live now includes [Coinpaper Core 0.1.0](CORE.md). Your display settings, city and cached prices carry over. When you reconnect a monitor, Coinpaper waits for its identity before choosing the saved scene. During an update from 0.9.1, the wallpaper may briefly disappear while Omarchy reloads the plugin. It should return automatically.

### Controls

Click the symbol and USD price to open the menu for that display. Choose BTC, ETH or SOL, a range and a scene. Right-click cycles scenes on the local screen while the theme is active. The asset stays selected. A dash means no price is available. Hover over a dimmed quote for its status.

| Scene | What you see |
| --- | --- |
| Aurora | A glowing price line, opening reference, green HIGH and red LOW markers with local times. |
| Landscape | The ridge follows price. The beacon is green for a gain, red for a loss and white for a flat period. |
| Zen | Price, percentage change and a fine gold line. |
| Terminal | Candles, volume in the base asset and intraperiod extremes. |
| Blueprint | A drafting grid with a crosshair at the latest price. |

**Multiple displays.** Select a connector such as HDMI-A-1 to edit another display. **All** applies only the setting you change to every connected screen. Each bar keeps its own price. The selector hides with one display. Existing settings are the defaults for new screens. Preferences follow make, model and serial number. When a serial is missing, keep identical monitors on the same ports. City, bar color mode, price refresh and the pause policy are shared. Different ranges fetch independently, so the latest price for the same asset can briefly differ across screens.

**Motion.** Set it per screen. The wallpaper briefly blurs and refocuses over two seconds when you change the asset, range or scene. Routine price updates keep the chart in focus. Aurora updates its ambient glow at about 10 FPS on battery and AC, with faster updates during price transitions. Reduced motion is respected. **Pause when covered** pauses rendering independently when windows cover a display’s work area. Locking pauses all screens. Prices continue to update. If transparent windows hide the animation, turn off this option.

### Landscape sky and seasons

Select Landscape, reopen the menu and click **Choose a city**. Search in Latin or Cyrillic, check the country and region, then click or use ↑, ↓ and Enter. Esc cancels. Open **City** to clear the selection.

The sky follows the selected coordinates, including twilight, polar seasons, lunar phase and tilt. The Moon can appear in daylight or disappear behind the ridge. East is on the left. Terrain and scale are stylized. Snow, vegetation and mist change gradually with the hemisphere, latitude and local climate class. This is a seasonal illustration without live weather. Clearing the city restores the original palette and a 06:00–18:00 sun cycle on the computer clock.

City search and sky calculations work offline. No automatic location lookup is performed. Choose a nearby town if yours is missing. The visible sky updates every minute even when price refresh is paused. Switching themes removes the live layers and stops price requests.

### Prices and privacy

While the theme and refresh are active, each asset and range combination in use gets one shared feed. It fetches on first use, once a minute and when the system reports that connectivity has returned. If a startup or reconnect request fails, Coinpaper retries once after five seconds. Requests go to Coinbase Exchange, then Kraken and Bitstamp if necessary. Only the pair and candle request parameters are needed. The plugin does not send city or monitor settings to the exchanges. The label at the bottom identifies the exchange behind the displayed data.

Choose **1H**, **24H** (default), **7D** or **30D** per display. The source candles span one minute, five minutes, one hour or six hours respectively (four hours for 30D on Kraken). Terminal groups them into 1-minute, 15-minute, 2-hour or 12-hour candles. Each chart uses one exchange. Change runs from the first open to the last close. The newest candle may be partial, shortening the window by up to one source interval.

**Bar quote color** applies across displays. Choose Off, Symbol or Full quote (default). Each screen uses its own range to show gains in green and losses in red. Flat quotes stay neutral. Paused, offline or stale quotes are dimmed.

If the menu says “Check the system date and time”, check clock synchronization. Coinpaper retries automatically.

If requests fail, the last valid snapshot keeps its source label. The bar flags data aged 15 minutes or more and timestamps more than 60 seconds ahead of the clock. While fetching a new pair without cache, the old chart keeps its original label. If no data is available, the static wallpaper is shown.

### Update and removal

Starting with 0.8.0, the enabled plugin checks GitHub Releases once every 24 hours across all displays, regardless of the active theme or price refresh settings. The request sends no city, display or asset settings. A dot beside the price signals a newer stable release. Open the menu to see the installed version, read **What’s new** or choose **Update**. Omarchy shows the full diff in the terminal and asks for confirmation. Omarchy updates the Git checkout to the default branch of its origin, which may be ahead of the release tag.

Run `omarchy plugin update org.dusec.coinpaper` to review the full diff before confirming a manual update. After updating or reinstalling, run `omarchy restart shell` or sign out and back in. The shell can keep the previous code in memory even when the menu shows the new version.

Before removal, switch to another Omarchy theme, then run `omarchy plugin remove org.dusec.coinpaper`. Settings, cached prices and the copied theme remain in the [local files](#local-files) listed below.

## Русский

**Что нового в 0.9.8**

В [Coinpaper Core 0.1.5](CORE.md) у последней точки графика Aurora появился светящийся ореол. Оба края заливки остались чёткими. В Terminal появилась шкала цен, а при обновлении котировки текущая цена ненадолго подсвечивается. В Blueprint подписи максимума и минимума больше не пересекаются с прицелом.

В Landscape освещение гор зависит от положения Солнца и Луны. Звёзды различаются цветом и яркостью, на тёмной стороне Луны виден слабый отсвет Земли, а яркость маяка меняется в течение суток. При постановке графика на паузу переход цвета сразу завершается.

После обновления выполните `omarchy restart shell` или войдите в сеанс заново, чтобы загрузить новые сцены, даже если меню уже показывает 0.9.8.

**Что нового в 0.9.7**

В [Coinpaper Core 0.1.3](CORE.md) для городов южнее экватора сцена Landscape обращена на север. Солнце и Луна восходят справа и заходят слева. Если котировки недоступны, в меню и подсказке панели может появиться рекомендация проверить часы компьютера. Чтобы загрузить новый код, после обновления выполните `omarchy restart shell` или войдите в сеанс заново.

**Что нового в 0.9.5**

Кнопка «Обновить» снова открывает штатный просмотр изменений и запрос подтверждения Omarchy. Чтобы увидеть изменения при переходе с 0.9.3 или 0.9.4, выполните в терминале `omarchy plugin update org.dusec.coinpaper`.

**Что нового в 0.9.4**

Восстановлены миниатюры всех пяти сцен и подписи меню на русском и английском языках после обновления с 0.9.3.

**Что нового в 0.9.3**

[Coinpaper Core 0.1.1](CORE.md) пробует другую биржу, если последние свечи показывают, что сделок не было минимум пять минут. График за 24 часа обновляется после долгой паузы. После перевода часов назад новая котировка заменяет прежнюю с отметкой времени из будущего.

**Что нового в 0.9.2**

В плагин встроено [общее ядро Coinpaper 0.1.0](CORE.md). При обновлении сохраняются настройки экранов, город и кеш котировок. После переподключения монитора плагин ждёт, пока система определит экран, и сразу выбирает сохранённую сцену. При обновлении с 0.9.1 обои могут ненадолго исчезнуть, пока Omarchy перезагружает плагин. Они должны восстановиться автоматически.

**Что нового в 0.9.1**

Если рабочий стол загрузился раньше сети, Coinpaper запрашивает цены, как только система сообщает о подключении. После неудачного запроса при запуске или восстановлении связи плагин делает одну повторную попытку через пять секунд. Обновление цен можно отключить в меню.

**Что нового в 0.9.0**

- Для каждого экрана можно выбрать час, сутки, неделю или 30 дней.
- На панели можно выделить цветом символ актива или всю котировку.
- При смене актива, диапазона или оформления обои за две секунды плавно размываются и снова становятся чёткими. Обычное обновление цены сохраняет резкость.

Язык меню следует настройкам Omarchy. Доступны русский и английский. Для остальных языков используется английский.

**Обновление установленного плагина.** Если вы установили плагин через `omarchy plugin add`, выполните `omarchy plugin update org.dusec.coinpaper`. Прежние настройки станут общими для новых экранов. После обновления выполните `omarchy restart shell` или выйдите из сеанса и войдите снова, даже если в меню уже указан новый номер версии.

### Установка

Плагин работает внутри Omarchy Shell на Hyprland. Проверен на Omarchy 4.6.1. Для установки Omarchy использует Git и jq. Плагину нужны Python 3 со стандартным модулем SQLite и `timeout` из coreutils. Шейдеры, база городов и расчёты Солнца и Луны входят в комплект.

1. Выполните команду из раздела [Install](#install). Если Omarchy предложит выбрать место на панели, укажите нужную секцию.
2. Нажмите на символ актива на панели. Выберите BTC, ETH или SOL, диапазон и оформление.
3. Нажмите **Включить тему Coinpaper Live**. При первом запуске плагин скопирует тему и изменит системную палитру и фон. Существующую копию темы он сохранит. Обновление цен встроено в плагин. Ключи API и отдельные службы не нужны.

Если команда установки скопировала файлы, но оболочка не успела ответить, дождитесь её запуска и выполните `omarchy plugin list --json`. Если Coinpaper есть в списке, но выключен, выполните `omarchy plugin enable org.dusec.coinpaper`. Если он уже включён, повторять установку не нужно.

### Управление

Левый клик открывает меню текущего экрана. Правый клик при активной теме переключает оформление только на этом экране, сохраняя валюту. Прочерк означает, что цены пока нет. Если кнопка приглушена, наведите на неё курсор, чтобы узнать причину.

| Режим | Что показывает |
| --- | --- |
| Aurora | Северное сияние, график со свечением, цена в начале периода, зелёная метка HIGH и красная LOW с местным временем. |
| Landscape | График образует горный хребет. Маяк зелёный при росте, красный при падении и белый при нулевом изменении. |
| Zen | Цена, изменение за выбранный период и тонкая золотая линия. |
| Terminal | Свечи, объём в единицах актива и экстремумы внутри интервалов. |
| Blueprint | Чертёжная сетка и прицел на последней точке графика. |

[Галерея](#screenshots) показывает сцены на тестовых котировках, включая четыре сезона в Москве и два независимых экрана. На снимках меню видны реальные котировки на момент съёмки.

**Несколько экранов.** У каждой панели своя цена. В меню можно выбрать другой разъём или **Все**. Меняется только выбранный параметр. Например, если нажать **Все**, затем BTC, на экранах сохранятся разные оформления. При одном экране переключатель скрыт. Новые экраны наследуют исходные настройки. Плагин запоминает производителя, модель и серийный номер. Если номера нет, для одинаковых моделей важен разъём. Город, режим окраски котировки, пауза под окнами и обновление цен общие. Данные для разных диапазонов загружаются независимо, поэтому последняя цена одного актива на экранах может ненадолго различаться.

**Анимация** включается отдельно для каждого экрана. Фон Aurora обновляется примерно 10 раз в секунду как от сети, так и от аккумулятора. Во время движения графика частота выше. Плагин учитывает системное ограничение анимации. **Пауза под окнами** останавливает отрисовку на перекрытом экране, а блокировка сеанса — на всех. Котировки продолжают обновляться. Если под прозрачными окнами анимация замирает, отключите паузу.

### Небо и сезоны в Landscape

Выберите Landscape, снова откройте меню и нажмите **Выбрать город**. Введите название кириллицей или латиницей. Сверьте регион и страну, нажмите на строку или используйте ↑, ↓ и Enter. Esc закрывает поиск без изменений. Для сброса откройте **Город**.

Положение Солнца и Луны, фаза и наклон лунного диска зависят от координат и времени. Луна бывает видна днём и может скрываться за хребтом. Восток слева. Масштаб и рельеф условные. Снег, растительность и дымка постепенно меняются с учётом полушария, широты и климатического класса. Фактическая погода не загружается. Без города действует исходная палитра и условный солнечный цикл с 06:00 до 18:00 по часам компьютера.

Поиск и расчёты работают без сети. Автоматического определения местоположения нет. Если вашего города нет в базе, выберите ближайший. Видимое небо обновляется раз в минуту даже при остановке котировок. Смена темы убирает живые обои и прекращает запросы котировок.

### Котировки и приватность

При активной теме и включённых обновлениях плагин запрашивает каждый используемый актив при первом выборе, при восстановлении связи и раз в минуту. Экраны с одинаковым активом и диапазоном используют общие данные. Сначала опрашивается Coinbase Exchange, при ошибке — Kraken, затем Bitstamp. Город и параметры мониторов биржам не передаются. Источник показанных данных указан внизу обоев.

Для каждого экрана можно выбрать **1H**, **24H** (по умолчанию), **7D** или **30D**. Шаг исходных свечей составляет соответственно минуту, пять минут, час или шесть часов (четыре часа для 30D на Kraken). В Terminal шаг составляет минуту, 15 минут, 2 часа или 12 часов. График строится по данным одной биржи. Изменение считается от открытия первой свечи до текущей цены. Последняя свеча может быть неполной, поэтому диапазон иногда короче на часть одного интервала.

**Цвет котировки на панели** задаётся для всех экранов. Можно отключить окраску, выделить только символ или всю строку (по умолчанию). Рост за выбранный на экране период отмечен зелёным, падение красным. При нулевом изменении цвет нейтральный. При паузе, потере связи или устаревании данных котировка приглушается.

Если в меню появилось сообщение «Проверьте дату и время», проверьте синхронизацию часов. Coinpaper повторит запрос автоматически.

При сбое сохраняются последние данные с названием биржи. Панель предупреждает об устаревании через 15 минут, а также при опережении системных часов более чем на 60 секунд. Пока загружается новая пара без кеша, прежний график сохраняет свою подпись. Если данных нет, виден статичный фон.

### Обновление и удаление

Начиная с 0.8.0 включённый плагин раз в сутки проверяет GitHub Releases независимо от выбранной темы и настроек котировок. Проверка общая для всех экранов. Город, настройки экранов и выбранные активы в запрос не попадают. Точка рядом с ценой означает, что появилась новая стабильная версия. В меню видна установленная версия. **Что нового** открывает описание релиза, а **Обновить** запускает штатную команду Omarchy. В терминале появятся полный список изменений и запрос подтверждения. Omarchy получает последнюю версию из основной ветки исходного Git-репозитория. Она может быть новее тега релиза.

Чтобы посмотреть полный список изменений перед подтверждением, выполните `omarchy plugin update org.dusec.coinpaper`. После обновления или переустановки выполните `omarchy restart shell` или выйдите из сеанса и войдите снова. Оболочка может сохранять в памяти прежний код, даже когда меню показывает новую версию.

Перед удалением выберите другую тему Omarchy, затем выполните `omarchy plugin remove org.dusec.coinpaper`. Настройки, кеш и копия темы останутся на компьютере.

## Local files

| Path | Contents · Содержимое |
| --- | --- |
| `~/.config/omarchy/coinpaper-live.json` | Display preferences and city coordinates · Настройки экранов и координаты города |
| `~/.local/state/coinpaper-live/` | Quote and release caches · Кеш котировок и проверки версий |
| `~/.config/omarchy/themes/coinpaper-live/` | Theme copied on first activation · Копия темы при первом включении |

## Development

From a checkout, run the following checks. Rendering tests and gallery generation use PySide6 and offscreen OpenGL. The gallery uses the same QML scenes with fixed dates and simulated quotes.

```bash
omarchy plugin validate .
python -B -m unittest discover -s tests -v
./tests/run /tmp/coinpaper-live-test
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=rhi QSG_RHI_BACKEND=opengl QT_SCALE_FACTOR=1 QSG_RENDER_LOOP=basic python -B tests/gallery.py /tmp/coinpaper-live-gallery
```

[Coinpaper Core](CORE.md) is bundled with the plugin. No separate installation is needed.

[Coinpaper Core](CORE.md) входит в состав плагина. Устанавливать ядро отдельно не нужно.

To rebuild the bundled shaders for comparison, run `./build.sh` with Qt 6 Shader Tools. See [data sources and build instructions](runtime/core/data/NOTICE.md) for the offline index.

## License and credits

[MIT](LICENSE) · dusec. City data adapted from [GeoNames](https://www.geonames.org/) and climate classes from [Beck et al. (2023)](https://doi.org/10.1038/s41597-023-02549-6) under CC BY 4.0. Astronomy by SunCalc (BSD). [Attribution and licenses](runtime/core/data/NOTICE.md).
