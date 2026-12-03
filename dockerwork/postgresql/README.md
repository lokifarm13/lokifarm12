# Лабораторная работа: PostgreSQL в Docker

**Выполнил:** Михаил

**Цель работы:** запустить сервер баз данных **PostgreSQL** из готового образа Docker Hub, подключиться к нему через консольный клиент `psql`, выполнить несколько запросов и поработать с контейнером.

Образ на Docker Hub: https://hub.docker.com/_/postgres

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

## 2. Проверка порта 5432

5432 — стандартный порт PostgreSQL. Проверил, что он свободен. Команда ничего не вывела, значит порт свободен:

```shell
ss -tuln | grep ':5432'
```

![Проверка порта](img/port_check.png)

## 3. Запуск PostgreSQL

Запустил контейнер. Пароль для пользователя `postgres` задаётся переменной окружения `POSTGRES_PASSWORD`, без неё контейнер не запустится:

```shell
docker run -d \
  --name my-postgres \
  -p 5432:5432 \
  -e POSTGRES_PASSWORD=mysecretpassword \
  postgres:alpine
docker ps
docker images
```

Образа `postgres:alpine` локально не было, поэтому `docker run` сначала скачал его с Docker Hub (446 МБ на диске). Контейнер работает, порт 5432 проброшен:

![Запуск контейнера](img/docker_run.png)

## 4. Подключение к базе через psql

Подключился к серверу консольным клиентом `psql`, который уже есть внутри контейнера:

```shell
docker exec -it my-postgres psql -U postgres
```

Посмотрел список баз данных и версию сервера:

```sql
\l
SELECT version();
```

На сервере три базы: рабочая `postgres` и служебные шаблоны `template0` и `template1`. Версия — PostgreSQL 19.0, собранный под Alpine Linux:

![psql](img/psql.png)

### Своя таблица

Чтобы проверить, что база работает, создал таблицу, добавил в неё три строки и вывел их:

```sql
CREATE TABLE students (id SERIAL PRIMARY KEY, name TEXT, grade INT);
INSERT INTO students (name, grade) VALUES ('Mikhail', 5), ('Anna', 4), ('Ivan', 3);
SELECT * FROM students;
\dt
exit
```

`SERIAL` сам проставил номера `id`, а `\dt` показал, что таблица `students` появилась в базе:

![Таблица students](img/table.png)

## 5. Управление контейнером

### Мониторинг

```shell
docker stats --no-stream
docker logs my-postgres 2>&1 | tail -n 8
```

PostgreSQL занимает около 45 МБ памяти. В логе видно, что сервер слушает порт 5432 и готов принимать подключения (`ready to accept connections`).

> `2>&1` нужен потому, что PostgreSQL пишет часть лога в stderr, а через `|` проходит только stdout. Без него строки перемешиваются.

![docker stats и logs](img/stats_logs.png)

### Работа внутри контейнера

```shell
docker exec -it my-postgres sh
whoami
cat /etc/os-release
ls /var/lib/postgresql
ps aux
exit
```

Образ собран на Alpine Linux. Данные базы лежат в `/var/lib/postgresql/19` (папка названа по версии). Сам сервер работает не от `root`, а от пользователя `postgres`, и состоит из нескольких процессов: главный `postgres` и служебные (checkpointer, walwriter, autovacuum и другие):

![Внутри контейнера](img/inside.png)

### Остановка и перезапуск

Проверил, сохраняются ли данные после остановки контейнера:

```shell
docker stop my-postgres
docker ps -a
docker start my-postgres
docker exec -it my-postgres psql -U postgres -c 'SELECT * FROM students;'
```

После `docker start` таблица `students` на месте со всеми строками: при остановке контейнер не удаляется, и данные остаются.

![Перезапуск](img/restart.png)

## 6. Удаление контейнера, образа и тома

```shell
docker stop my-postgres
docker rm my-postgres
docker rmi postgres:alpine
docker volume ls
docker volume prune -f
docker ps -a
docker images
```

После удаления контейнера и образа остался безымянный том на 41 МБ. В образе PostgreSQL папка с данными объявлена томом (`VOLUME`), поэтому Docker хранит её отдельно, и `docker rm` её не удаляет. Удалил том через `docker volume prune -f`:

![Удаление](img/stop_rm.png)

## Вывод

Запустил PostgreSQL из готового образа, задав пароль через переменную окружения, подключился через `psql`, посмотрел список баз и версию сервера, создал таблицу и заполнил её. Проверил, что после остановки и запуска контейнера данные сохраняются. Узнал, что данные PostgreSQL хранятся в отдельном томе, который остаётся после удаления контейнера, и его нужно чистить отдельно.
