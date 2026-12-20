# Jaz Office для macOS

Сборка для Mac идет в GitHub, на компьютерах Apple, которые GitHub дает для сборки (на Windows программу для Mac
собрать нельзя). План: журнал, лист «План», №254–261.

| Что | Где | Доступ |
|---|---|---|
| Ядро: LibreOffice 26.8.3.1 + правки Jaz (core-patches), значки, имена модулей | github.com/jaz-office/jaz-office-mac-core | открытый (только то, что MPL требует публиковать) |
| Упаковка: пакеты Jaz (.oxt), шрифты, издание, программы Jaz для Mac, подпись Apple, DMG | github.com/jaz-office/jaz-office-mac | закрытый |

## Ядро (открытый репозиторий)

- `.github/workflows/core.yml` — сборка на раннере `macos-15-intel` (Intel) или `macos-15` (Apple Silicon:
  «Run workflow» → arch = arm). Полная сборка может не уложиться в 6 часов: тогда «Re-run» — кеш компиляции
  (ccache) сохраняется, и второй запуск идет намного быстрее.
- `build/mac/prepare.sh` — исходники LibreOffice той же версии, что на Windows, overlay, патчи по номерам,
  пустой пакет `jazext`, имена модулей (`build/core/jaz-names*.ps1`), значки (`make-icons.sh`), `autogen.input`.
- Результат — выпуск `core-<X64|ARM64>-<номер>`: `JazOffice-core-*.app.tar.gz` и DMG от LibreOffice.

## Что меняется в Jaz для Mac (план)

1. Ядро — эта сборка.
2. Программы на веб-страницах (Jaz Qujat, Joba, Syzba, Suret, Kids): на Windows это .exe с WebView2; для Mac —
   свое приложение на Swift (WKWebView) с тем же мостом к страницам.
3. jaz-settings: папки (~/Library/Application Support/Jaz Office), настройки, номер компьютера, запуск программ.
4. Лицензия, активация, обновления, издания.
5. Подпись Apple (Developer ID) и нотаризация — после регистрации ТОО «BIGVIA» в Apple Developer.
