# Лабораторная работа: MongoDB (NoSQL) в Docker

**Выполнил:** Михаил

**Цель работы:** запустить документную базу данных **MongoDB** из официального образа Docker Hub, подключиться к ней через оболочку `mongosh` и выполнить основные операции с документами: добавление, поиск, изменение и удаление.

MongoDB — NoSQL-база: данные хранятся не в таблицах, а в коллекциях документов, похожих на JSON. У документов в одной коллекции не обязательно одинаковые поля.

Образ на Docker Hub: https://hub.docker.com/_/mongo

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

## 2. Проверка порта 27017

27017 — стандартный порт MongoDB. Команда ничего не вывела, значит порт свободен:

```shell
ss -tuln | grep ':27017'
```

![Проверка порта](img/port_check.png)

## 3. Запуск MongoDB

```shell
docker run -d \
  --name my-mongo \
  -p 27017:27017 \
  mongo:latest
docker ps
docker images mongo
```

Образ `mongo:latest` весит 1.54 ГБ. Сервер запустился за несколько секунд:

![Запуск контейнера](img/docker_run.png)

## 4. Работа в mongosh

### Подключение и первый документ

```shell
docker exec -it my-mongo mongosh
```

```js
show dbs
use myapp
db.users.insertOne({ name: "Иван", age: 30, city: "Москва" })
db.users.find()
```

`mongosh` показал версии (MongoDB 9.0.8, mongosh 2.14.3) и предупреждения сервера. Главное из них: `Access control is not enabled` — база запущена без пароля, для учебной работы это нормально. Базы `myapp` в списке сначала нет: команда `use myapp` только переключается на неё, а создаётся база вместе с первым документом. Коллекция `users` тоже создалась сама. MongoDB добавила документу уникальный `_id`.

![mongosh](img/mongosh.png)

### Поиск, изменение и удаление

Подключился ещё раз сразу к базе `myapp`. Флаг `--quiet` убирает приветствие и предупреждения:

```shell
docker exec -it my-mongo mongosh myapp --quiet
```

```js
db.users.insertMany([{ name: "Михаил", age: 20, city: "Казань" }, { name: "Анна", age: 22, city: "Москва" }])
db.users.find({ age: { $gt: 25 } })
db.users.updateOne({ name: "Иван" }, { $set: { age: 31 } })
db.users.find({ city: "Москва" }, { _id: 0, name: 1, age: 1 })
db.users.deleteOne({ name: "Иван" })
db.users.countDocuments()
show collections
show dbs
exit
```

- `insertMany` добавил сразу два документа;
- `find({ age: { $gt: 25 } })` нашёл только Ивана: `$gt` значит «больше чем»;
- `updateOne` с `$set` изменил возраст Ивана на 31 (`modifiedCount: 1`);
- второй аргумент `find` выбирает, какие поля показать: здесь только имя и возраст, без `_id`;
- `deleteOne` удалил Ивана, после чего в коллекции осталось 2 документа;
- база `myapp` теперь есть в `show dbs`.

![Операции с документами](img/crud.png)

## 5. Управление контейнером

### Мониторинг

```shell
docker stats --no-stream
docker logs my-mongo | wc -l
docker logs my-mongo | tail -n 1 | cut -c 1-130
docker volume ls
```

MongoDB занимает около 270 МБ памяти. Логи пишутся в формате JSON, по одной записи на строку, их уже 165, поэтому посмотрел только последнюю. Образ создал два анонимных тома: для данных `/data/db` и для настроек `/data/configdb`.

![docker stats и logs](img/stats_logs.png)

### Работа внутри контейнера

```shell
docker exec -it my-mongo bash
cat /etc/os-release | head -2
mongod --version | head -1
ls /data/db | head
ps aux
exit
```

Образ собран на Ubuntu 26.04. Сервер `mongod` работает от отдельного пользователя `mongodb`. В `/data/db` лежат файлы движка хранения WiredTiger: каждая коллекция и индекс — отдельный файл `.wt`. В списке процессов остался `mongosh` от первого подключения: то окно терминала я закрыл без `exit`, и процесс продолжил работать в контейнере.

![Внутри контейнера](img/inside.png)

### Удаление контейнера, томов и образа

```shell
docker stop my-mongo
docker rm my-mongo
docker volume ls
docker volume prune -f
docker rmi mongo:latest
docker ps -a
docker images
```

После удаления контейнера тома остались, удалил их через `docker volume prune -f`.

![Удаление](img/stop_rm.png)

## Вывод

Запустил MongoDB в контейнере, подключился через `mongosh`, создал базу и коллекцию, добавил документы и выполнил поиск с фильтром, изменение и удаление. Понял, что в MongoDB база и коллекция создаются автоматически при первой записи, а данные хранятся в томах, которые после удаления контейнера нужно удалять отдельно.
