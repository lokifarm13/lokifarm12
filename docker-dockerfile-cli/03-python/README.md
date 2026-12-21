# Простое приложение на Python

[Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/Python.md)

Скрипт копируется в `/app` и запускается командой `python app.py` внутри контейнера.

## Сборка и запуск

Команды выполняются из папки этой работы, в терминале WSL.

```bash
docker build -t lokifarm-lab03 .
docker run --rm lokifarm-lab03
```

## Проверка

Ожидаемый вывод: `Hello from Python in Docker! 🐍`. После вывода контейнер завершается.

<!-- dockerfile-verification:begin -->
## Результат проверки

Сборка и запуск прошли в Ubuntu WSL 2.

![Вывод живого запуска в терминале](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команды и результат во вкладке Ubuntu](wsl-launch.png)
