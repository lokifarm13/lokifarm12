# Лабораторная работа: Jira в Docker

**Выполнил:** Михаил

**Цель работы:** запустить **Jira Software** от Atlassian — систему для отслеживания задач, которую используют в DevOps и при разработке, понаблюдать за её запуском в логах и открыть мастер настройки в браузере.

Образ на Docker Hub: https://hub.docker.com/r/atlassian/jira-software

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

## 2. Проверка порта 2990

Команда ничего не вывела, значит порт свободен:

```shell
ss -tuln | grep ':2990'
```

![Проверка порта](img/port_check.png)

## 3. Запуск Jira

```shell
docker run -d --name jira -p 2990:8080 atlassian/jira-software:latest
docker ps
docker images atlassian/jira-software
```

Jira внутри контейнера работает на порту 8080, я пробросил его на 2990. Это самый большой образ из всех моих работ: 2.21 ГБ, скачивался несколько минут.

![Запуск контейнера](img/docker_run.png)

## 4. Наблюдение за запуском в логах

```shell
docker logs -f jira
```

Флаг `-f` (follow) не завершает команду, а продолжает выводить новые строки лога по мере появления. Видно, как Jira читает настройки базы данных из `dbconfig.xml`, шифрует пароли и запускает систему плагинов (`Starting the JIRA Plugin System`). Вышел из просмотра по `Ctrl+C`: это останавливает только `docker logs`, а сам контейнер продолжает работать.

![docker logs -f](img/logs_f.png)

## 5. Jira в браузере

Примерно через минуту открыл http://localhost:2990. Jira сама перешла на первый шаг мастера настройки — **Database setup**, подключение к базе данных:

![Мастер настройки Jira](img/web_setup.png)

По заданию данные в форму не вводил. Для настоящей работы Jira нужна отдельная база данных, например PostgreSQL в соседнем контейнере, и лицензия Atlassian.

## 6. Управление контейнером

### Мониторинг

```shell
docker stats --no-stream
docker logs jira 2>&1 | grep -E 'Server startup in|Jira Software|Starting the JIRA|You can now access' | cut -c 1-136
docker volume ls
```

Jira уже без нагрузки занимает около 750 МБ памяти. Встроенный веб-сервер Tomcat стартовал всего за 4 секунды (`Server startup in [4144] milliseconds`), а дольше всего грузится система плагинов. Образ создал анонимный том для папки данных Jira.

![docker stats и logs](img/stats_logs.png)

### Что внутри

```shell
docker exec jira cat /etc/os-release | head -2
docker exec jira java -version
docker exec jira ps -eo user,pid,rss,cmd --sort=-rss | head -3 | cut -c 1-120
```

Образ собран на Ubuntu 24.04, Jira написана на Java и работает на OpenJDK 21. Самый большой процесс — `java` от пользователя `jira`, он и есть сервер Jira (около 750 МБ, столбец `RSS` в килобайтах).

![Внутри контейнера](img/inside.png)

### Остановка и удаление

```shell
docker stop jira
docker rm jira
docker volume prune -f
docker rmi atlassian/jira-software:latest
docker ps -a
docker images
```

![Удаление](img/stop_rm.png)

## Вывод

Запустил Jira Software в Docker, проследил за её запуском через `docker logs -f` и открыл мастер настройки в браузере. Понял, что большие Java-приложения скачиваются и запускаются долго, занимают много памяти, а для полноценной работы им нужна отдельная база данных.
