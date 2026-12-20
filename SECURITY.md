# Coinpaper Live security policy

[English](#english) · [Русский](#русский)

## English

### Report a vulnerability

[Send a private report through GitHub](https://github.com/Dusec82/omarchy-coinpaper/security/advisories/new). Please keep sensitive details out of public issues, discussions and pull requests.

Include the Coinpaper version or commit, Omarchy and Quickshell versions, the affected feature, what you observed, the potential impact and minimal steps to reproduce it on your own test system. English and Russian are welcome. Redact credentials, home paths, city coordinates and display serial numbers. Avoid attaching your full settings file.

If possible, check the latest stable release. If the problem affects an older version or an unreleased change, identify that version in the report. Please coordinate publication with the maintainer so a fix can be prepared and verified.

### What runs on your desktop

Coinpaper runs inside Omarchy Shell with your user account's permissions. It shares the shell process. Install only code you trust. The plugin itself does not request root privileges.

- QML reads display information, lock state, the current theme and window geometry for per-display rendering and pausing.
- Python helpers in [scripts/](scripts/) and [runtime/core/scripts/](runtime/core/scripts/) search the bundled city database, fetch prices, check releases and activate the theme. Activation copies the bundled theme if missing and runs `omarchy theme set coinpaper-live`.
- Checking for a release reads metadata. **What's new** opens GitHub in your browser. **Update** asks for confirmation in the terminal before running the Omarchy updater with `--yes` for Coinpaper only. To inspect the full diff before confirming, run `omarchy plugin update org.dusec.coinpaper` manually. The updater follows the configured origin's default branch, which can be ahead of the release tag.

See [Privacy](PRIVACY.md#english) for network requests, files and controls. Marketplace verification and automated checks do not constitute an independent security audit.

## Русский

### Как сообщить об уязвимости

[Отправьте приватное сообщение через GitHub](https://github.com/Dusec82/omarchy-coinpaper/security/advisories/new). Пожалуйста, не публикуйте чувствительные подробности в открытых задачах, обсуждениях и запросах на слияние.

Укажите версию или коммит Coinpaper, версии Omarchy и Quickshell, затронутую функцию, наблюдаемое поведение, возможные последствия и краткие шаги для воспроизведения на своей тестовой системе. Можно писать на русском или английском. Скройте учётные данные, пути к домашнему каталогу, координаты города и серийные номера мониторов. Не прикладывайте файл настроек целиком.

По возможности проверьте последний стабильный релиз. Если проблема касается старой версии или неопубликованных изменений, укажите это в отчёте. Просим согласовать публикацию подробностей с автором, чтобы он успел подготовить и проверить исправление.

### Что запускается на компьютере

Coinpaper работает внутри процесса Omarchy Shell с правами вашей учётной записи. Устанавливайте плагин только из доверенного источника. Сам плагин не запрашивает права root.

- Для отрисовки и приостановки анимаций QML получает сведения об экранах, блокировке сеанса, текущей теме и расположении окон.
- Программы на Python в [scripts/](scripts/) и [runtime/core/scripts/](runtime/core/scripts/) ищут города в локальной базе, получают котировки, проверяют релизы и включают тему. При активации плагин копирует тему, если её ещё нет, и запускает `omarchy theme set coinpaper-live`.
- При проверке версии плагин получает сведения о релизе. Кнопка «Что нового» открывает GitHub в браузере. Кнопка «Обновить» запрашивает подтверждение в терминале и после согласия запускает штатную команду Omarchy с `--yes` для одного плагина Coinpaper. Для просмотра полного списка изменений перед подтверждением выполните `omarchy plugin update org.dusec.coinpaper` вручную. Установщик использует основную ветку репозитория origin, где могут быть изменения новее опубликованного релиза.

Сетевые запросы, файлы и настройки описаны в [политике конфиденциальности](PRIVACY.md#русский). Верификация в каталоге и автоматические проверки не заменяют независимый аудит безопасности.
