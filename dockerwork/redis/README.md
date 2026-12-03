# Лабораторная работа: Redis в Docker

**Выполнил:** Михаил

**Цель работы:** запустить базу данных **Redis** из готового образа Docker Hub, подключиться к ней через консольный клиент `redis-cli`, поработать с ключами и с контейнером.

Redis — база данных «ключ — значение», которая хранит данные в оперативной памяти. Поэтому она очень быстрая, и её часто используют как кэш, для очередей и счётчиков.

Образ на Docker Hub: https://hub.docker.com/_/redis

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

## 2. Проверка порта 6379

6379 — стандартный порт Redis. Проверил, что он свободен. Команда ничего не вывела, значит порт свободен:

```shell
ss -tuln | grep ':6379'
```

![Проверка порта](img/port_check.png)

## 3. Запуск Redis

```shell
docker run -d --name my-redis -p 6379:6379 redis:alpine
docker ps
docker images
```

Образа `redis:alpine` локально не было, поэтому `docker run` сначала скачал его с Docker Hub. Один слой (`Already exists`) уже был на диске: это базовый слой Alpine, общий с другими образами. Контейнер работает, порт 6379 проброшен:

![Запуск контейнера](img/docker_run.png)

## 4. Работа с redis-cli

Подключился к серверу консольным клиентом `redis-cli`, который уже есть внутри контейнера:

```shell
docker exec -it my-redis redis-cli
```

### Строки, счётчик и список

```redis
PING
SET name Mikhail
GET name
SET counter 10
INCR counter
INCR counter
GET counter
RPUSH students Mikhail Anna Ivan
LRANGE students 0 -1
KEYS *
DBSIZE
```

- `PING` → `PONG`: сервер отвечает.
- `SET` и `GET` записывают и читают значение по ключу.
- `INCR` увеличивает число на 1. Redis хранит его как строку, но умеет считать.
- `RPUSH` добавляет элементы в конец списка, `LRANGE students 0 -1` выводит весь список.
- `KEYS *` показывает все ключи, `DBSIZE` — их количество (3).

![redis-cli](img/redis_cli.png)

### Время жизни ключа, удаление

```redis
SET code 1234 EX 10
TTL code
GET code
TTL code
GET code
DEL name
EXISTS name
INFO keyspace
exit
```

Ключ `code` создал со временем жизни 10 секунд (`EX 10`), как одноразовый код из SMS. Сразу `TTL` показал 10 секунд, а через 10 секунд — `-2`: ключа больше нет, и `GET` вернул `(nil)`. Затем удалил ключ `name` через `DEL`, и `EXISTS` вернул `0`. `INFO keyspace` показывает, что в базе осталось 2 ключа:

![TTL и удаление](img/ttl.png)

## 5. Управление контейнером

### Мониторинг

```shell
docker stats --no-stream
docker logs my-redis | tail -n 4
```

Redis занимает всего около 7 МБ памяти. Лог очень длинный, потому что Redis 8 при старте загружает модули (поиск, JSON, временные ряды), поэтому вывел только последние строки. В конце видно `Ready to accept connections` и предупреждение, что Redis работает без пароля и принимает подключения с любого адреса.

![docker stats и logs](img/stats_logs.png)

### Работа внутри контейнера

```shell
docker exec -it my-redis sh
whoami
cat /etc/os-release
redis-server --version
ls -la /data
ps aux
exit
```

Образ собран на Alpine Linux, версия Redis 8.12.0. Сервер работает не от `root`, а от пользователя `redis`, и это единственный процесс в контейнере. Папка для данных `/data` пока пустая: Redis держит всё в памяти и сбрасывает на диск только время от времени.

![Внутри контейнера](img/inside.png)

### Остановка и перезапуск

Проверил, сохранятся ли данные из памяти после остановки контейнера:

```shell
docker stop my-redis
docker ps -a
docker start my-redis
docker exec -it my-redis redis-cli KEYS '*'
docker exec -it my-redis redis-cli LRANGE students 0 -1
docker exec my-redis ls -la /data
```

Ключи `students` и `counter` на месте. При остановке Redis сохранил данные из памяти в файл `/data/dump.rdb`, а при запуске загрузил их обратно. `*` в обычной командной строке взял в кавычки, иначе bash подставит вместо него имена файлов.

![Перезапуск](img/restart.png)

## 6. Удаление контейнера и образа

```shell
docker stop my-redis
docker rm my-redis
docker rmi redis:alpine
docker volume ls
docker volume prune -f
docker ps -a
docker images
```

В отличие от PostgreSQL, Redis не оставил после себя тома: файл `dump.rdb` хранился внутри самого контейнера и удалился вместе с ним.

![Удаление](img/stop_rm.png)

## Вывод

Запустил Redis из готового образа, подключился через `redis-cli`, поработал со строками, счётчиком, списком и ключом с ограниченным временем жизни. Проверил, что после остановки контейнера данные сохраняются в `dump.rdb` и загружаются обратно. Понял, что Redis быстрый, потому что хранит данные в памяти, но по умолчанию он без пароля, поэтому открывать его порт наружу нельзя.
