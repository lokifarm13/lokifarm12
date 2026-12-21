# Консольное приложение на C++

В первом этапе Dockerfile компилирует `hello.cpp` в статический бинарник. Во второй этап на базе Alpine попадает только готовый файл.

### Сборка и запуск

```bash
docker build -t lokilab-cpp .
docker run --rm --network none lokilab-cpp
```

Ожидаемая строка: `Hello, Docker! from C++`.

### Проверка внутри контейнера

```bash
docker run --rm -it --network none --entrypoint sh lokilab-cpp
ls -l /usr/local/bin/hello
hello
exit
```

[Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/cpp.md)

[К списку лабораторных](../README.md)

<!-- dockerfile-verification:begin -->
## Результат проверки

Контейнер напечатал приветствие C++; вывод записан в реальном терминале Ubuntu WSL.

![Вывод живого запуска в терминале](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команды и результат во вкладке Ubuntu](wsl-launch.png)
