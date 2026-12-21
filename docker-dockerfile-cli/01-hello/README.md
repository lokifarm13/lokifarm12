# Привет, Docker!

[Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/hello-world.md)

Собираем образ на базе Alpine. При запуске контейнер печатает сообщение и завершается.

## Сборка и запуск

Команды выполняются из папки этой работы, в терминале WSL.

```bash
docker build -t lokifarm-lab01 .
docker run --rm lokifarm-lab01
```

## Проверка

Ожидаемый вывод: `Привет, Docker! 🐳`. Флаг `--rm` удаляет завершившийся контейнер, но не удаляет образ.

<!-- dockerfile-verification:begin -->
## Результат проверки

Сборка и запуск прошли в Ubuntu WSL 2.

![Вывод живого запуска в терминале](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команды и результат во вкладке Ubuntu](wsl-launch.png)
