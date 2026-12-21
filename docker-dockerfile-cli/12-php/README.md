# 12. PHP на Apache

[К списку лабораторных](../README.md) · [Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/php.md)

Контейнер поднимает Apache с PHP. Страница показывает версию PHP и список загруженных расширений, в том числе `mysqli` и `pdo_mysql`.

## Сборка и запуск

Команды выполняются из папки этой работы в WSL или Linux.

```bash
docker build -t dockerfile-lab-php .
docker run -d --rm --name dockerfile-lab-php -p 127.0.0.1:18092:80 dockerfile-lab-php
curl -fsS http://127.0.0.1:18092/
```

## Проверка

Открыть <http://127.0.0.1:18092/> и проверить версию и оба расширения. Внутренний порт `80` остаётся как в методичке. Внешний порт `18092` выбран вместо `8081`, чтобы не конфликтовать с другими контейнерами. Остановка: `docker stop dockerfile-lab-php`.

<!-- dockerfile-verification:begin -->
## Результат проверки

Страница вернула HTTP 200 и показала PHP 8.2.37, mysqli и pdo_mysql.

![Локальная страница Docker в обычном окне Edge с адресной строкой](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команда запуска и результат проверки в Ubuntu WSL 2](wsl-launch.png)
