# Лабораторная работа: Metasploitable2 в Docker

**Выполнил:** Михаил

**Цель работы:** скачать и запустить образ **Metasploitable2**. Это специально уязвимая Linux-система от проекта Metasploit, на которой учатся тестированию на проникновение (пентесту). Нужно посмотреть, какие сервисы в ней работают, и научиться управлять контейнером и образом.

> **Важно:** Metasploitable2 специально сделана уязвимой. Её нельзя открывать в локальную сеть или в интернет, поэтому все порты я пробрасываю только на `127.0.0.1`.

Образ на Docker Hub: https://hub.docker.com/r/tleemcjr/metasploitable2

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

Запущенных контейнеров не было, поэтому `docker stop $(docker ps -q)` не понадобился. Контейнеров не осталось. Образы не удалял (`docker image prune -a` и `docker builder prune -a` в лабе необязательные).

![Очистка Docker](img/prep_clean.png)

## 2. Проверка порта 8086

Позже открою веб-страницу Metasploitable2 на порту 8086, поэтому проверил, что он свободен. Команда ничего не вывела, значит порт свободен:

```shell
ss -tuln | grep ':8086'
```

![Проверка порта](img/port_check.png)

## 3. Загрузка образа

Скачал образ с Docker Hub и проверил, что он появился в списке:

```shell
docker pull tleemcjr/metasploitable2
docker images
```

Образ большой: около 2,3 ГБ на диске (632 МБ в сжатом виде).

![Загрузка образа](img/docker_pull.png)

## 4. Запуск контейнера

Запустил контейнер в интерактивном режиме. Внутри сначала выполняется скрипт `/bin/services.sh`, который запускает все уязвимые сервисы, потом открывается `bash`:

```shell
docker run --name metasploitable2 -it tleemcjr/metasploitable2:latest sh -c "/bin/services.sh && bash"
```

Сервисы запускаются по очереди: Apache, MySQL, PostgreSQL, FTP, Samba, SSH, Tomcat и другие, почти у всех `[ OK ]`. Пара предупреждений (`snmpd`, `Wacom`) появляется потому, что в контейнере нет настоящего железа, на работу это не влияет. После запуска открылась командная строка `root@...:/#`:

![Запуск контейнера](img/docker_run.png)

### Информация о системе

```shell
whoami
cat /etc/lsb-release
uname -a
```

Внутри Ubuntu 8.04 (Hardy) 2008 года. Работаю от `root`. Ядро общее с WSL2, на котором работает Docker:

![Информация о системе](img/inside.png)

### Какие сервисы запущены

Посмотрел, какие порты слушает система, и что лежит в папке веб-сервера:

```shell
netstat -tlnp
ls /var/www
```

Открыто больше 20 портов: FTP (21), SSH (22), Telnet (23), SMTP (25), HTTP (80), Samba (139, 445), MySQL (3306), PostgreSQL (5432), VNC (5900), IRC (6667), Tomcat (8180) и другие. В `/var/www` лежат учебные уязвимые веб-приложения: DVWA, Mutillidae, phpMyAdmin, TWiki:

![Открытые порты](img/services.png)

## 5. Веб-интерфейс

У контейнера из пункта 4 порты не проброшены, поэтому из браузера он недоступен. Вышел из него (`exit`), контейнер остановился с кодом 0. Затем запустил второй контейнер в фоне с портом 80 на 8086, только для `127.0.0.1`:

```shell
exit
docker run -dit --name metasploitable2-web \
  -p 127.0.0.1:8086:80 \
  tleemcjr/metasploitable2:latest sh -c "/bin/services.sh && bash"
docker ps -a
```

> Флаги `-it` нужны и здесь. Без них `bash` сразу завершается, потому что у него нет ввода, и контейнер останавливается сразу после запуска. С `-dit` контейнер работает в фоне, а `bash` ждёт ввода.

![Запуск в фоне](img/docker_run_web.png)

Открыл http://localhost:8086 в браузере. Появилась главная страница Metasploitable2 со ссылками на TWiki, phpMyAdmin, Mutillidae, DVWA и WebDAV:

![Metasploitable2 в браузере](img/web_metasploitable.png)

### Мониторинг

```shell
docker stats --no-stream
docker logs metasploitable2-web | tail -n 25
```

Контейнер занимает около 130 МБ памяти, внутри больше 100 процессов. В логе (последние 25 строк) виден тот же вывод запуска сервисов, что и в пункте 4:

![docker stats и logs](img/stats_logs.png)

## 6. Удаление контейнеров и образа

Остановил и удалил оба контейнера, затем удалил образ:

```shell
docker stop metasploitable2-web
docker rm metasploitable2 metasploitable2-web
docker rmi tleemcjr/metasploitable2
docker ps -a
docker images
```

![Удаление](img/stop_rm.png)

## Вывод

Скачал и запустил Metasploitable2 в Docker. Посмотрел, что внутри старая Ubuntu 8.04 с десятками открытых сервисов, и открыл её веб-страницу с уязвимыми приложениями в браузере. Узнал, что контейнер с `bash` без флагов `-it` сразу останавливается. Понял, что уязвимую систему нужно пробрасывать только на `127.0.0.1`, чтобы она не была доступна из сети.
