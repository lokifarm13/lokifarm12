# Статический сайт на Nginx

[Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/my-site.md)

Образ включает свою HTML-страницу. При запуске подключаем папку с `index.html`, чтобы Nginx сразу видел изменения.

## Сборка и запуск

Команды выполняются из папки этой работы, в терминале WSL.

```bash
docker build -t lokifarm-lab02 .
docker run --rm -d --name lokifarm-lab02 -p 127.0.0.1:8081:80 \
  -v "$(pwd)":/usr/share/nginx/html:ro lokifarm-lab02
curl -fsS http://localhost:8081
```

## Проверка

В браузере на [localhost:8081](http://localhost:8081) должна открыться страница «Привет из контейнера! 🐳». Чтобы проверить подключение папки, измени текст в `index.html` и обнови страницу: перезапуск контейнера не нужен.

Чтобы остановить контейнер: `docker stop lokifarm-lab02`.

<!-- dockerfile-verification:begin -->
## Результат проверки

Страница ответила HTTP 200. Отдельно проверено: в read-only bind mount новая версия index.html появилась без перезапуска, ID контейнера не изменился.

![Локальная страница Docker в обычном окне Edge с адресной строкой](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команда запуска и результат проверки в Ubuntu WSL 2](wsl-launch.png)
