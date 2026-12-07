# Лабораторная работа: HTTP-сервер для раздачи файлов в Docker

**Выполнил:** Михаил

**Цель работы:** запустить простой HTTP-сервер на базе **Nginx** в Docker, который раздаёт файлы из папки на моём компьютере, и проверить его через `curl` и браузер.

Образ на Docker Hub: https://hub.docker.com/_/nginx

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

## 2. Проверка порта 8082

Команда ничего не вывела, значит порт свободен:

```shell
ss -tuln | grep ':8082'
```

![Проверка порта](img/port_check.png)

## 3. Создание каталога и файлов

Создал папку `HTTPserver`, в ней тестовый файл из задания и ещё один файл с русским текстом:

```shell
mkdir HTTPserver && cd HTTPserver
echo "Hello from HTTP server" > test.txt
echo "Второй файл: notes" > notes.txt
ls -l
cat test.txt
```

![Создание файлов](img/project.png)

## 4. Запуск HTTP-сервера

```shell
docker run -d \
  --name http-server \
  -p 8082:80 \
  -v $(pwd):/usr/share/nginx/html \
  nginx:alpine
docker ps
docker images nginx
```

`-v $(pwd):/usr/share/nginx/html` монтирует текущую папку `HTTPserver` в папку, из которой Nginx раздаёт файлы. Образа `nginx:alpine` локально не было, Docker скачал его (103 МБ). Рядом остался `nginx:latest` из первой работы: он в 2 с лишним раза больше, потому что собран на Debian, а не на Alpine.

![Запуск контейнера](img/docker_run.png)

## 5. Проверка

### Через curl

```shell
curl http://localhost:8082/test.txt
curl http://localhost:8082/notes.txt
curl -I http://localhost:8082/test.txt
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8082/
```

Оба файла отдаются. `curl -I` показывает только заголовки ответа: `200 OK`, версия Nginx 1.31.10, тип `text/plain` и размер 23 байта. Последняя команда выводит только код ответа для корня сайта, и он `403`:

![Проверка через curl](img/curl.png)

### В браузере

Открыл http://localhost:8082/test.txt, браузер показывает содержимое файла:

![test.txt в браузере](img/web_test.png)

А по адресу http://localhost:8082/ ошибка **403 Forbidden**. Когда открывают папку, Nginx ищет в ней `index.html`, а его нет. Показывать список файлов папки Nginx по умолчанию не разрешает, поэтому и отказывает в доступе:

![403 Forbidden](img/web_403.png)

### Своя страница со списком файлов

Создал в той же папке `index.html` со ссылками на файлы. Контейнер перезапускать не нужно, потому что папка примонтирована:

```shell
cat > index.html << 'EOF'
<!DOCTYPE html>
<html lang="ru">
<head><meta charset="UTF-8"><title>Мой HTTP-сервер</title></head>
<body>
  <h1>Файлы на HTTP-сервере в Docker</h1>
  <ul>
    <li><a href="test.txt">test.txt</a></li>
    <li><a href="notes.txt">notes.txt</a></li>
  </ul>
</body>
</html>
EOF
ls
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8082/
```

Теперь корень сайта отвечает `200`:

![Создание index.html](img/index.png)

Обновил страницу в браузере:

![index.html в браузере](img/web_index.png)

Файлы проекта лежат в папке [HTTPserver](HTTPserver).

## 6. Управление контейнером

### Логи

```shell
docker logs http-server 2>/dev/null | grep HTTP | awk '{print $1, $4, $6, $7, $9}'
docker exec http-server ls -l /usr/share/nginx/html
```

Из каждой строки лога оставил только адрес клиента, время, метод, путь и код ответа. Видны все мои запросы: `200` для файлов, `403` для корня без `index.html` и `200`, когда он появился. `404` для `favicon.ico` — браузер сам ищет иконку сайта, а её нет. Внутри контейнера те же три файла, что и в папке на компьютере.

![Логи](img/logs.png)

### Остановка и удаление

```shell
docker stop http-server
docker rm http-server
docker rmi nginx:alpine
docker ps -a
ls
```

Контейнер и образ удалены, а файлы остались в папке на компьютере.

![Удаление](img/stop_rm.png)

## Вывод

Запустил HTTP-сервер на Nginx, который раздаёт файлы из папки на компьютере через примонтированный том. Проверил его через `curl` и браузер, разобрался, почему без `index.html` корень сайта отвечает `403`, и добавил свою страницу без перезапуска контейнера. Понял, что так можно быстро поделиться файлами по HTTP одной командой.
