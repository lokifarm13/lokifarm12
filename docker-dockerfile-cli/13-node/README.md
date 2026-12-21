# Веб-приложение на Node.js

[Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/Node_js.md)

На первом этапе сборки устанавливается Express. В готовом образе сервер запускается от пользователя `node`, а не от `root`.

## Сборка и запуск

Команды выполняются из папки этой работы, в терминале WSL.

```bash
docker build -t lokifarm-lab13 .
docker run --rm -d --name lokifarm-lab13 -p 127.0.0.1:3000:3000 lokifarm-lab13
curl -fsS http://localhost:3000/
docker exec lokifarm-lab13 id -u
```

## Проверка

На [localhost:3000](http://localhost:3000/) должно быть приветствие `Hello from Node.js in Docker! 🐳`. Команда `id -u` должна вернуть число, отличное от нуля.

Чтобы остановить контейнер: `docker stop lokifarm-lab13`.

<!-- dockerfile-verification:begin -->
## Результат проверки

Страница вернула HTTP 200. Процесс в контейнере работает не от root.

![Локальная страница Docker в обычном окне Edge с адресной строкой](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команда запуска и результат проверки в Ubuntu WSL 2](wsl-launch.png)
