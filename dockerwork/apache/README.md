# Лабораторная работа: веб-сервер Apache в Docker

**Выполнил:** Михаил

**Цель работы:** запустить веб-сервер **Apache** (образ `httpd`) из Docker Hub, открыть его стартовую страницу в браузере, зайти в контейнер, установить там редактор **Micro** и отредактировать веб-страницу прямо внутри контейнера.

Образ на Docker Hub: https://hub.docker.com/_/httpd

---

## 1. Подготовка (чистый лист)

Посмотрел, какие контейнеры есть, удалил остановленные и почистил неиспользуемые тома:

```shell
docker ps -a
docker container prune -f
docker volume prune -f
docker ps -a
docker images
```

Запущенных контейнеров не было, поэтому `docker stop $(docker ps -q)` не понадобился. Образы не удалял (`docker image prune -a` и `docker builder prune -a` в лабе необязательные).

![Очистка Docker](img/prep_clean.png)

## 2. Проверка порта 8081

Команда ничего не вывела, значит порт 8081 свободен:

```shell
ss -tuln | grep ':8081'
```

![Проверка порта](img/port_check.png)

## 3. Запуск Apache

```shell
docker run -d --name my-apache -p 8081:80 httpd
docker ps
docker images httpd
```

Образа `httpd:latest` локально не было, поэтому `docker run` сначала скачал его с Docker Hub. Порт 80 контейнера проброшен на 8081 моего компьютера. Рядом в списке остался `httpd:alpine` из прошлой работы: это тот же Apache, только на Alpine Linux, поэтому он меньше (97.6 МБ против 177 МБ).

![Запуск контейнера](img/docker_run.png)

Открыл http://localhost:8081 в браузере. Это стандартная страница Apache:

![Apache в браузере](img/web_default.png)

## 4. Редактирование страницы внутри контейнера

### Вход в контейнер

```shell
docker exec -it my-apache bash
cat /etc/os-release | head -4
cat /usr/local/apache2/htdocs/index.html
```

Образ `httpd` собран на Debian 13 (trixie). Страница «It works!» лежит в `/usr/local/apache2/htdocs/index.html`:

![Внутри контейнера](img/inside.png)

### Установка Micro

```shell
apt update && apt install -y micro
micro --version
```

В образе нет ни одного текстового редактора, поэтому поставил Micro через `apt`. Сообщения `debconf: unable to initialize frontend` — не ошибка: в минимальном образе нет программ для диалоговых окон настройки. Micro 2.0.14 установился:

![Установка micro](img/apt_install.png)

### Редактирование index.html

```shell
micro /usr/local/apache2/htdocs/index.html
```

Выделил весь старый текст (`Ctrl+A`), вставил свою страницу и сохранил по `Ctrl+S`. Внизу появилось сообщение `Saved`. Чтобы русский текст в браузере отображался правильно, добавил тег `<meta charset="UTF-8">`. Вышел из редактора по `Ctrl+Q`.

![Редактирование в micro](img/micro_edit.png)

Обновил страницу http://localhost:8081 в браузере. Apache сразу отдаёт новую страницу, перезапускать контейнер не нужно:

![Отредактированная страница](img/web_edited.png)

### Выход из контейнера и проверка

```shell
ls -la /usr/local/apache2/htdocs/
exit
curl http://localhost:8081
```

Файл стал больше (366 байт). После `exit` контейнер продолжает работать, потому что я вышел только из `bash`, запущенного через `docker exec`. `curl` тоже получает новую страницу:

![Выход и curl](img/exit_curl.png)

## 5. Управление контейнером

### Мониторинг

```shell
docker stats --no-stream
docker logs my-apache | tail -n 8
```

В логах видно запуск Apache 2.4.71 и мои запросы из браузера: сначала страница размером 191 байт (стандартная), потом 366 байт (моя). Предупреждение `AH00558` про `ServerName` не мешает работе: Apache просто не знает доменное имя сервера.

![docker stats и logs](img/stats_logs.png)

### Остановка и удаление

```shell
docker stop my-apache
docker rm my-apache
docker rmi httpd
docker ps -a
docker images
```

![Удаление](img/stop_rm.png)

> Изменения, сделанные внутри контейнера (установленный Micro и новая страница), удалились вместе с контейнером. Чтобы сайт сохранялся, файлы нужно хранить на хосте и монтировать в контейнер, как в работе [Apache со статическим сайтом](/dockerwork/apache-static-site/README.md).

## Вывод

Запустил Apache из официального образа `httpd`, открыл его стартовую страницу в браузере, установил внутри контейнера редактор Micro и отредактировал `index.html`. Убедился, что Apache сразу отдаёт изменённую страницу. Понял, что всё, что меняется внутри контейнера, живёт только пока существует этот контейнер.
