# Лабораторная работа: база данных MySQL в Docker

**Выполнил:** Михаил

**Цель работы:** запустить базу данных **MySQL 8** из официального образа Docker Hub, подключиться к ней консольным клиентом `mysql`, выполнить несколько SQL-запросов и поработать с контейнером.

Образ на Docker Hub: https://hub.docker.com/_/mysql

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

## 2. Проверка порта 3306

3306 — стандартный порт MySQL. Команда ничего не вывела, значит порт свободен:

```shell
ss -tuln | grep ':3306'
```

![Проверка порта](img/port_check.png)

## 3. Запуск MySQL

```shell
docker run -d \
  --name my-mysql \
  -p 3306:3306 \
  -e MYSQL_ROOT_PASSWORD=rootpassword \
  -e MYSQL_DATABASE=mydb \
  -e MYSQL_USER=user \
  -e MYSQL_PASSWORD=password \
  mysql:8
docker ps
docker images mysql
```

Через переменные окружения (`-e`) задал пароль администратора `root`, имя базы `mydb` и обычного пользователя `user`, которые создаются при первом запуске. Образ `mysql:8` весит 1.1 ГБ, скачивался дольше всего. Сервер MySQL 8.4.13 стартует около 20 секунд, готовность видно в логах по строке `ready for connections`.

![Запуск контейнера](img/docker_run.png)

## 4. Работа с MySQL

### Подключение под root

```shell
docker exec -it my-mysql mysql -u root -p
```

Пароль `rootpassword` при вводе не отображается. Выполнил запросы:

```sql
SHOW DATABASES;
SELECT version();
SELECT user, host FROM mysql.user;
exit
```

- `SHOW DATABASES;` показывает список баз: среди системных есть `mydb`, созданная из переменной `MYSQL_DATABASE`;
- `SELECT version();` — версия сервера, 8.4.13;
- в таблице `mysql.user` видны `root` и мой `user` с хостом `%`, то есть им можно подключаться с любого адреса.

> В задании для списка баз указана команда `sql`, но в MySQL такой команды нет, правильно `SHOW DATABASES;`.

![Подключение к MySQL](img/mysql_cli.png)

### Таблица под обычным пользователем

Подключился к базе `mydb` под пользователем `user`, создал таблицу студентов и заполнил её:

```shell
docker exec -it my-mysql mysql -u user -ppassword mydb
```

```sql
CREATE TABLE students (id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(50), grp VARCHAR(10), score INT);
INSERT INTO students (name, grp, score) VALUES ('Mikhail', 'IS-21', 92), ('Anna', 'IS-21', 88), ('Ivan', 'IS-22', 75);
SELECT * FROM students;
SELECT grp, COUNT(*) AS cnt, AVG(score) AS avg_score FROM students GROUP BY grp;
SHOW TABLES;
exit
```

Здесь пароль указан сразу после `-p` без пробела, поэтому MySQL не спрашивает его, но предупреждает, что так делать небезопасно: пароль виден в истории команд. `GROUP BY` посчитал количество студентов и средний балл по каждой группе.

![Таблица students](img/table.png)

## 5. Управление контейнером

### Мониторинг

```shell
docker stats --no-stream
docker logs my-mysql 2>&1 | tail -n 5
docker volume ls
```

MySQL занимает около 438 МБ памяти, намного больше, чем Redis. Образ сам создал анонимный том для папки с данными `/var/lib/mysql`, он виден в `docker volume ls`.

![docker stats и logs](img/stats_logs.png)

### Перезапуск

Проверил, что данные сохраняются после перезапуска контейнера:

```shell
docker restart my-mysql
sleep 10 && docker exec my-mysql mysql -u user -ppassword mydb -e 'SELECT * FROM students;'
```

`sleep 10` нужен, чтобы сервер успел запуститься. Флаг `-e` выполняет один запрос без входа в консоль. Таблица на месте:

![Перезапуск](img/restart.png)

### Удаление контейнера, тома и образа

```shell
docker stop my-mysql
docker rm my-mysql
docker volume ls
docker volume prune -f
docker rmi mysql:8
docker ps -a
docker images
```

После удаления контейнера его том остался: в нём лежали данные базы (205 МБ). Удалил его через `docker volume prune -f`.

![Удаление](img/stop_rm.png)

## Вывод

Запустил MySQL 8 в контейнере, задав пароли, базу и пользователя через переменные окружения. Подключился клиентом `mysql` под `root` и обычным пользователем, создал таблицу и выполнил запросы с выборкой и группировкой. Убедился, что данные хранятся в томе и переживают перезапуск контейнера, а после удаления контейнера том нужно удалять отдельно.
