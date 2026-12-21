# Веб-приложение на Flask

[Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/Flask%2BPython_Mini.md)

Контейнер запускает Flask на внутреннем порту 5000. С компьютера приложение доступно на порту 8082.

## Сборка и запуск

Команды выполняются из папки этой работы, в терминале WSL.

```bash
docker build -t lokifarm-lab04 .
docker run --rm -d --name lokifarm-lab04 -p 127.0.0.1:8082:5000 lokifarm-lab04
curl -fsS http://localhost:8082/
curl -fsS http://localhost:8082/health
```

## Проверка

На [главной](http://localhost:8082/) должно быть приветствие `Hello, Docker! Привет из Flask!`. Адрес `/health` должен вернуть HTTP 200 и JSON `{"status":"healthy"}`.

Чтобы остановить контейнер: `docker stop lokifarm-lab04`.

<!-- dockerfile-verification:begin -->
## Результат проверки

Страница вернула HTTP 200, /health ответил JSON со статусом healthy.

![Локальная страница Docker в обычном окне Edge с адресной строкой](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команда запуска и результат проверки в Ubuntu WSL 2](wsl-launch.png)
