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

## Структура

- `include/withland/`: публичные заголовки ядра.
- `src/`: реализация библиотеки.
- `app/` и `sandbox/`: демонстрация и ручная проверка.
- `tests/`: дымовой тест конструктора колониста через CTest.

Лицензия: [GNU GPL v3](LICENSE). Автор: [Alexander Sharzhukov](https://github.com/Sharzhukov).
