# Лабораторная работа: сервер для раздачи файлов в Docker

**Выполнил:** Михаил

**Цель работы:** запустить веб-сервер **Apache** (`httpd:alpine`), который раздаёт по HTTP содержимое папки на моём компьютере, и посмотреть и скачать файлы через браузер и `curl`.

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

## 2. Проверка порта 8084

Команда ничего не вывела, значит порт свободен:

```shell
ss -tuln | grep ':8084'
```

![Проверка порта](img/port_check.png)

## 3. Папка с файлами

Создал папку `file-server` с подпапками и положил в неё несколько файлов: текстовый файл, скрипты из работ про [Python](/dockerwork/python/README.md) и [Node.js](/dockerwork/nodejs/README.md), заметку и файл с числами от 1 до 1000:

```shell
mkdir -p file-server/docs file-server/scripts && cd file-server
echo "Файл для скачивания через Apache" > readme.txt
cp ~/my_python_script/*.py scripts/ && cp ~/my_node_script/hello.js scripts/
echo "# Конспект по Docker" > docs/docker.md && seq 1 1000 > docs/numbers.txt
ls -lR
```

`ls -lR` выводит содержимое папки вместе со всеми подпапками.

![Папка с файлами](img/project.png)

## 4. Запуск сервера

Команду запустил из папки `file-server`:

```shell
docker run -d \
  --name my-apache-server \
  -p 8084:80 \
  -v "$(pwd):/usr/local/apache2/htdocs/" \
  httpd:alpine
docker ps
docker images httpd
```

`-v "$(pwd):/usr/local/apache2/htdocs/"` монтирует текущую папку в папку, из которой Apache раздаёт файлы. `$(pwd)` взят в кавычки, чтобы команда работала, даже если в пути есть пробелы. Образ `httpd:alpine` остался у меня после работы [Apache со статическим сайтом](/dockerwork/apache-static-site/README.md), поэтому контейнер запустился сразу, без скачивания.

![Запуск контейнера](img/docker_run.png)

## 5. Файлы в браузере

Открыл http://localhost:8084. В папке нет `index.html`, поэтому Apache показывает список файлов (**Index of /**). В отличие от Nginx в работе [HTTP-сервер для раздачи файлов](/dockerwork/http-server/README.md), который в таком случае отвечает `403`, у Apache показ списка файлов включён по умолчанию.

![Список файлов](img/web_index.png)

По папкам можно переходить. Содержимое `scripts/`:

![Папка scripts](img/web_scripts.png)

Открыл `info.py`, браузер показывает его как текст:

![Просмотр файла](img/web_file.png)

## 6. Скачивание через curl

```shell
cd /tmp
curl -O http://localhost:8084/docs/numbers.txt
wc -l numbers.txt && tail -n 3 numbers.txt
curl -s http://localhost:8084/readme.txt
cd ~/file-server && echo 'new file' > new.txt
curl -s http://localhost:8084/ | grep -o 'href="[^"]*"'
```

- `curl -O` скачивает файл и сохраняет его под тем же именем. В файле 1000 строк, как и было;
- русский текст из `readme.txt` передаётся правильно;
- после создания `new.txt` в папке на компьютере он сразу появился в списке на сервере, без перезапуска контейнера. Список ссылок вытащил из HTML через `grep -o`.

![Скачивание через curl](img/download.png)

## 7. Логи, остановка и удаление

```shell
docker logs my-apache-server 2>/dev/null | grep HTTP | awk '{print $4, $6, $7, $9}'
```

В логе видны все запросы: открытие папок и файлов в браузере (`200`), запрос иконки сайта, которой нет (`404`), и скачивания через `curl`:

![Логи](img/logs.png)

```shell
docker stop my-apache-server
docker rm my-apache-server
docker ps -a
rm /tmp/numbers.txt new.txt && ls
```

Удалил контейнер и временные файлы. Образ `httpd:alpine` оставил, он нужен для других работ. Сами файлы остались в папке на компьютере.

![Удаление](img/stop_rm.png)

## Вывод

Запустил файловый сервер на Apache, который раздаёт папку с компьютера через примонтированный том. Посмотрел список файлов и сами файлы в браузере, скачал файл через `curl` и убедился, что новые файлы в папке сразу становятся доступны. Понял, что Apache по умолчанию показывает список файлов в папке без `index.html`, а Nginx — нет.
