# Coinpaper Live

**BTC · ETH · SOL** &nbsp; / &nbsp; Live USD prices in the Omarchy bar and five animated wallpapers for every monitor.

[Install](#install) · [Screenshots](#screenshots) · [English guide](#english) · [По-русски](#русский) · [MIT](LICENSE)

[![Aurora with BTC rising against a green northern sky](preview.png)](preview.png)

## Install

Tested on Omarchy 4.6.1. Coinpaper Live runs inside Omarchy Shell on Hyprland. The price feed uses Python 3 and `timeout` from coreutils. Automatic power switching uses UPower. The Qt 6 shaders are included.

Omarchy uses Git to download and update the plugin and jq to read plugin metadata. Neither runs as part of the price feed or wallpaper rendering.

```bash
omarchy plugin add https://github.com/Dusec82/omarchy-coinpaper.git --enable
```

Click **₿ —** in the bar, choose an asset and a wallpaper, then select **Apply Coinpaper Live theme**. This changes the system palette and wallpaper. A right-click cycles through modes without changing the asset.

## Screenshots

These are frames rendered by the plugin with simulated market data. Click any image for the full 1536 × 864 view.

| Landscape · Day | Landscape · Night |
| --- | --- |
| [![Daylight and a green summit beacon](landscape-day.png)](landscape-day.png) | [![Moonlight and a red summit beacon](landscape-night.png)](landscape-night.png) |
| **Terminal · SOL** | **Blueprint · BTC** |
| [![Solana candles and volume](terminal.png)](terminal.png) | [![Bitcoin chart with a drafting grid and a price reticle](blueprint.png)](blueprint.png) |
| **Zen · ETH** | **Aurora · BTC** |
| [![Minimal Ethereum price and gold line](zen.png)](zen.png) | [![Red aurora during a Bitcoin decline](aurora-down.png)](aurora-down.png) |

## Русский

Живые обои BTC/USD, ETH/USD и SOL/USD для Omarchy 4. Один плагин добавляет кнопку на панель и рисует обои на каждом мониторе в процессе Omarchy Shell. В комплекте есть отдельная тема `coinpaper-live`. Предыдущая установка Coinpaper для работы не нужна.

| Режим | Вид | Что показывает |
| --- | --- | --- |
| Aurora | ![Aurora](previews/Aurora.png) | Северное сияние, график со свечением, цена в начале периода и метки экстремумов. |
| Landscape | ![Landscape](previews/Landscape.png) | Горный маяк отмечает последнюю цену на хребте. При росте за 24 часа он зелёный, при снижении красный, при нулевом изменении белый. |
| Zen | ![Zen](previews/Zen.png) | Цена, изменение за сутки и тонкая золотая линия. |
| Terminal | ![Terminal](previews/Terminal.png) | 15-минутные свечи, объём в выбранной валюте, временная шкала и экстремумы. |
| Blueprint | ![Blueprint](previews/Blueprint.png) | Чертёжная сетка, штриховка и прицел на последней точке. При снижении линия становится коралловой. |

[Полноразмерные снимки](#screenshots) и миниатюры созданы в самом плагине на тестовых данных.

### Небо в Landscape

Выберите Landscape, снова откройте меню на панели и нажмите **Выбрать город**. Введите название кириллицей или латиницей. Сверьте страну и регион, затем нажмите на строку или используйте ↑, ↓ и Enter. Esc закрывает поиск без изменений. Для возврата к прежнему циклу откройте **Город** и сбросьте выбор.

Плагин рассчитывает положение Солнца и Луны, фазу Луны и наклон освещённой части диска для выбранного города. Высота Солнца определяет освещение и сумерки, включая полярный день и ночь. Восток слева, запад справа. Рельеф и масштаб условные. Без города солнце проходит по дуге с 06:00 до 18:00 по часам компьютера. Небо обновляется раз в минуту при видимой сцене, даже если котировки приостановлены.

При выборе города включается смена сезонов. Высота снежного покрова, оттенки склонов и хвойного леса, густота дымки постепенно меняются в течение года. Лунный свет подсвечивает снег. Плагин учитывает полушарие, широту и климатический класс города. Это художественная модель сезонных изменений без прогноза погоды. Без города остаётся исходная палитра.

Поиск и расчёты работают без сети. Выбранный город и его координаты сохраняются в `~/.config/omarchy/coinpaper-live.json`. Автоматического определения местоположения нет. Если вашего города нет в списке, выберите ближайший крупный город.

### Установка и управление

Плагин работает внутри Omarchy Shell на Hyprland. Для получения котировок нужны Python 3 и `timeout` из coreutils, для автоматической смены профиля питания — UPower. Готовые шейдеры Qt 6 входят в комплект. Omarchy использует Git для загрузки и обновления плагина, а jq для чтения его метаданных. Установите плагин командой из раздела [Install](#install). Если вы уже установили его из локальной копии, повторная установка не нужна.

1. Нажмите на символ актива и цену на панели. Символы ₿, Ξ и ◎ обозначают BTC, ETH и SOL. Пока цены нет, рядом с символом виден прочерк. Если котировка устарела, обновления остановлены или нет связи, кнопка приглушается. Наведите курсор, чтобы увидеть причину. Выберите BTC, ETH или SOL над списком режимов, затем нажмите миниатюру. По умолчанию выбран BTC.
2. Нажмите **Включить тему Coinpaper Live**. При первом запуске плагин скопирует палитру и статичный фон в `~/.config/omarchy/themes/coinpaper-live/` и применит тему Omarchy. Это также меняет цвета интерфейса и приложений. Уже существующая тема с таким именем сохраняется.
3. Открывайте меню для выбора другого режима или нажимайте правой кнопкой для перехода к следующему. Правый клик меняет только оформление на экране с этой кнопкой. Автоматической ротации валют нет. Композиция каждого экрана зависит от его пропорций.
4. **Анимация** управляет движением обоев и плавным переходом. Плагин учитывает системное ограничение анимации. При блокировке сеанса отрисовка приостанавливается на всех экранах. **Обновлять котировки** разрешает сетевые запросы. Оба переключателя доступны ещё до активации темы.

### Несколько экранов

У каждой панели своя цена. Меню открывается для её экрана. Вверху можно выбрать другой разъём (например, HDMI-A-1) или **Все**. Меняйте валюту, оформление и анимацию независимо. Например, выбрав **Все** и нажав BTC, вы сохраните разные оформления. «Все» действует только на подключённые экраны. Город Landscape, профиль питания, пауза под окнами и сетевые обновления общие.

При первом запуске используются настройки прежней версии. Для известных экранов выбор восстанавливается после переподключения. Идентификатор включает производителя, модель и серийный номер, а при его отсутствии — имя разъёма. Поэтому одинаковые экраны без серийного номера следует подключать к прежним портам. На одном мониторе переключатель экранов скрыт.

При переключении темы плагин убирает слой обоев и прекращает запросы. При возврате загружается локальный снимок и сразу запрашивается новая цена, если обновления разрешены. До первого успешного запроса виден статичный фон без цифр. Настройки записываются в `~/.config/omarchy/coinpaper-live.json`. Для отключения выберите другую тему и выполните `omarchy plugin disable org.dusec.coinpaper`.

### Энергосбережение

В меню на панели выберите профиль. Он меняет только работу обоев, без переключения системного профиля питания.

| Профиль | Работа обоев |
| --- | --- |
| **Авто** (по умолчанию) | От сети действует обычный режим, от батареи включается экономия. Источник питания сообщает UPower. |
| **Обычный** | Фон Aurora обновляется примерно 10 раз в секунду, переходы между сценами занимают 820 мс. |
| **Экономия** | Фон Aurora обновляется примерно 3 раза в секунду, графики рисуют меньше промежуточных кадров, переходы занимают 450 мс. |

В Landscape плагин сохраняет слои неба, дальних гор и леса. При движении цены обновляются ближний хребет и маяк. Профиль не меняет интервал получения котировок и не включает отключённую вручную анимацию.

**Пауза под окнами** включена по умолчанию. Если одно или несколько окон полностью закрыли рабочую область монитора, плагин приостанавливает отрисовку на нём. Цена на панели продолжает обновляться. Когда обои снова видны, они сразу показывают последний снимок. Hyprland не всегда передаёт прозрачность окон. Если обои видны сквозь развёрнутое окно, эту опцию можно отключить.

### Данные

Пока активна тема и разрешены обновления, сервис запрашивает свечи каждой используемой пары при первом выборе и затем раз в минуту. Когда пару перестаёт показывать последний экран, её запросы прекращаются. Сначала сервис запрашивает Coinbase Exchange. При ошибке или непригодных данных он пробует Kraken, затем Bitstamp. Каждое обновление начинается с Coinbase. При успешном ответе основной биржи на каждую уникальную пару достаточно одного HTTPS-запроса независимо от числа экранов. Смена оформления не вызывает сетевых запросов. Ключи API не нужны.

Внизу по центру обоев указана биржа, откуда получены показанные данные. При смене источника обновляется весь график, включая объёмы и экстремумы. Цены на разных биржах могут немного отличаться. Если все три недоступны, остаётся последняя успешная выборка с её подписью. Старые файлы без указания биржи относятся к Coinbase.

Снимки хранятся отдельно в `~/.local/state/coinpaper-live/` в файлах `btc.json`, `eth.json` и `sol.json`. Совместимость с кэшем BTC версии 0.2 сохранена. При смене валюты плагин сразу показывает её кэш. Запоздалый ответ сервера не перезаписывает более свежие данные той же пары. Если снимка ещё нет, до завершения запроса прежний график сохраняет свою исходную подпись. Когда связи нет или обновления выключены, для пары без кэша используется статичный фон. Через 15 минут появляется отметка об устаревших данных.

Цена и экстремумы BTC округляются до целого доллара, ETH и SOL показываются до цента. Пары задаются в `assets.json`. Ключ — тикер на Coinbase Exchange с котировкой в USD, `decimals` — количество знаков после запятой, `glyph` — символ кнопки.

Используются 288 последовательных пятиминутных свечей. Последняя может быть неполной, поэтому окно составляет от 23 ч 55 мин до 24 ч. Процент считается от открытия первой свечи до текущей цены закрытия последней. Линейные графики отображают открытие первой свечи и дальнейшие закрытия. При равных экстремумах Blueprint отмечает первое достижение цены. В Terminal тени показывают внутрисвечные экстремумы, а время HIGH и LOW обозначает начало соответствующего 15-минутного интервала по местному времени. Крайние интервалы могут быть неполными. Котировки могут отличаться от агрегированных цен других источников.

### Удаление

Сначала выберите другую тему Omarchy. Для удаления плагина выполните `omarchy plugin remove org.dusec.coinpaper`. Настройки, кэш котировок и тема в `~/.config/omarchy/themes/coinpaper-live/` останутся на компьютере.

## Проверка и разработка

Для установки из локальной копии можно использовать `./install.sh`. Установщик сохраняет резервную копию shell.json и добавляет кнопку справа на панель. При сбое копирования, обнаружения или включения плагина можно повторить установку. Существующую копию плагина установщик не перезаписывает.

```bash
omarchy plugin validate .
python -m unittest discover -s tests -v
./tests/run /tmp/coinpaper-live-preview
./build.sh
```

Проверка сцен использует PySide6, Xvfb и OpenGL. Она создаёт снимки для растущего и падающего рынка, портретного и сверхширокого мониторов, проверяет быструю смену режимов, отключение движения и предупреждение о давности данных. Для пересборки шейдеров после правок GLSL нужен qsb из qt6-shadertools.

## English

Coinpaper Live is an Omarchy 4 bar widget and wallpaper service. Choose Aurora, Landscape, Zen, Terminal or Blueprint by clicking the asset symbol and USD price on the bar. A dash indicates a missing quote. Hover over a dimmed quote to see its status. Select BTC, ETH or SOL above the mode list. Right-click cycles wallpaper modes only. The currency stays selected until you change it. Each bar shows its own display’s price. Right-click changes the local mode only. During a transition, the incoming wallpaper fades over the previous one. Only the selected scene stays loaded.

### Multiple displays

The menu targets its own display by default. Choose a connector to edit another display or **All** to change one setting on all connected displays. Asset, mode and motion are independent per display. City, power profile, pause when covered and price refresh are shared. Existing settings provide defaults for new displays. Preferences follow the monitor’s make, model and serial number. If no serial is available, reconnect identical monitors to the same ports. The selector hides with a single display.

For a local development checkout, run `./install.sh` instead of the Git installation command. The installer backs up the bar configuration and enables the plugin. If copying, discovery or activation fails, you can rerun the installer. Existing installations are preserved. Open its menu, choose a mode and select **Apply Coinpaper Live theme**. This installs the bundled palette and static background on first use and applies a system-wide Omarchy theme. You can turn off motion and network refresh independently. Switch themes and run `omarchy plugin disable org.dusec.coinpaper` to disable the plugin.

In Landscape, a green, red or white mountain beacon marks the last price for a positive, negative or flat 24-hour change. Select Landscape, reopen the bar menu and click **Choose a city**. Search by name in Latin or Cyrillic, check the region and country, then click a result or use ↑, ↓ and Enter. Esc cancels. Open **City** to clear the selection.

The sky uses the selected city's solar and lunar positions, lunar phase and tilt, including daytime moons and polar seasons. East is on the left. Terrain and scale are stylized. Without a city, the sun follows the computer clock from 06:00 to 18:00. The visible sky updates every minute even when quotes are paused. Search and calculations are offline. The city and coordinates stay in `~/.config/omarchy/coinpaper-live.json`. There is no automatic location lookup. For smaller towns, choose a nearby city.

Selecting a city also enables seasons. Snow retreats up the slopes, forests change colour and mist varies with the time of year. Moonlight brightens winter snow. These gradual changes use hemisphere, latitude and local climate class. This is a seasonal illustration without live weather data. Clearing the city restores the original palette.

With refresh enabled and the theme active, the service fetches public candles via HTTPS once per distinct visible pair and then every minute while at least one display uses it. Displays using the same pair share one feed, including while covered. Each update tries Coinbase first, then Kraken and Bitstamp in order if needed. The subtle label at the bottom centre identifies the exchange behind the displayed snapshot. A switch replaces all 288 candles together. If every request fails, the cached snapshot keeps its original label. Older caches came from Coinbase. BTC prices use whole dollars, ETH and SOL use cents. It keeps the newest valid snapshot for each pair, flags stale data after 15 minutes and stops fetching when you leave the theme. The latest of the 288 five-minute candles may be incomplete. Terminal groups the data by local quarter-hour, showing actual high, low and traded volume. Line-based modes plot sampled closing prices. The screenshots and thumbnails use simulated data.

The development commands above validate the plugin, exercise the offline feed tests, render the scenes using PySide6 with Xvfb and OpenGL, and rebuild the included shaders with Qt 6 Shader Tools.

### Power profiles

**Auto** follows UPower and selects **Normal** on AC or **Eco** on battery. You can also select either profile manually. Eco lowers Aurora’s ambient refresh rate from about 10 to 3 frames per second, reduces chart animation frames and shortens scene transitions. Landscape caches the sky, distant mountains and forest independently of the moving price ridge and beacon. Profiles leave the system power plan, manual animation switch and one-minute feed interval untouched.

**Pause when covered** is enabled by default. Rendering pauses independently for each monitor when windows cover its usable area, and on all monitors during session lock. The bar still receives quotes. The latest snapshot appears on resume. Hyprland may omit window opacity, so turn this option off if you want to see updates through a transparent maximized window.

### Update and removal

For a Git installation, run `omarchy plugin update org.dusec.coinpaper` to update. To uninstall, switch to another Omarchy theme first, then run the following command.

```bash
omarchy plugin remove org.dusec.coinpaper
```

Removal leaves the settings in `~/.config/omarchy/coinpaper-live.json`, the quote cache in `~/.local/state/coinpaper-live/` and the installed theme in `~/.config/omarchy/themes/coinpaper-live/`.

[MIT](LICENSE) · dusec

City data adapted from [GeoNames](https://www.geonames.org/) (CC BY 4.0). Climate classes adapted from [Beck et al. (2023)](https://doi.org/10.1038/s41597-023-02549-6) (CC BY 4.0). Astronomy by SunCalc (BSD). [Sources, changes and licenses](data/NOTICE.md).
