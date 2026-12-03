# WithLand Core Rebuild

Новая реализация ядра WithLand на C++17. Сейчас есть базовый класс колониста и типы его состояния, библиотека CMake, демонстрационное приложение, песочница и простой тест запуска модели. Симуляция колонии, сохранения и графический интерфейс пока не реализованы в этом репозитории.

## Сборка

Понадобятся CMake **3.25+**, компилятор с поддержкой C++17 и Ninja для пресетов. На Windows запускай команды из терминала Visual Studio с настроенным MSVC.

```sh
cmake --list-presets
cmake --preset linux-debug
cmake --build --preset linux-debug
ctest --preset linux-debug --no-tests=error
```

На macOS используй `macos-debug`, на Windows — `windows-debug` вместо `linux-debug`. Приложение с именем `withland` и песочница собираются в `build/<preset>/bin/`. Приложение пока только запускается и завершает работу.

Сборка без Ninja и пресетов тоже возможна:

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug
cmake --build build --config Debug --parallel
ctest --test-dir build -C Debug --output-on-failure --no-tests=error
```

## CI и архивы SDK

GitHub Actions на каждый PR и пуш в `main` собирает и тестирует ядро на
Linux x86_64 (GCC), macOS (Apple Clang) и Windows x64 (MSVC). Проверка
`WithLand Core CI required` проходит только при успехе всех платформ.

На каждой платформе CI устанавливает Release-библиотеку во временную папку,
а затем собирает и запускает внешний CMake-проект, который находит её через
`find_package(WithlandCore CONFIG REQUIRED)` и линкует
`Withland::WithlandCore`. Код smoke-теста общий: проверяет имя и стартовую
профессию колониста и наличие встроенных списков имён.

В разделе **Artifacts** успешного прогона доступны архивы
`withland-core-sdk-*`: статическая библиотека, заголовки, CMake-конфигурация и
лицензия. Версия для macOS универсальна (Apple Silicon и Intel). Это пакеты
ядра для разработки, не готовая игра и не публичные релизы. Для подключения
передай путь к распакованному пакету в `CMAKE_PREFIX_PATH`; пример находится
в [tests/installed-consumer](tests/installed-consumer).

## Структура

- `include/withland/`: публичные заголовки ядра.
- `src/`: реализация библиотеки.
- `app/` и `sandbox/`: демонстрация и ручная проверка.
- `tests/`: дымовой тест конструктора колониста через CTest.

Лицензия: [GNU GPL v3](LICENSE). Автор: [Alexander Sharzhukov](https://github.com/Sharzhukov).
