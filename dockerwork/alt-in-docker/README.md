# Лабораторная работа: Alt Linux в Docker

**Выполнил:** Михаил

**Цель работы:** скачать готовый образ российского дистрибутива **Alt Linux** (ветка Sisyphus), запустить его в контейнере, установить приложение через пакетный менеджер `apt-get` и запустить его.

---

## 1. Подготовка (чистый лист)

Остановил запущенный контейнер от прошлой работы, удалил остановленные контейнеры и почистил тома:

```shell
docker ps -a
docker stop $(docker ps -q)
docker container prune -f
docker volume prune -f
docker ps -a
docker images
```

Контейнеров не осталось. Образы не удалял (`docker image prune -a` в лабе необязательный).

![Очистка Docker](img/prep_clean.png)

## 2. Загрузка образа Alt

Скачал образ `alt:sisyphus` с Docker Hub и проверил, что он появился в списке образов:

```shell
docker pull alt:sisyphus
docker images
```

![Загрузка образа](img/docker_pull.png)

## 3. Запуск контейнера

Запустил контейнер в интерактивном режиме. Флаг `--rm` значит, что после выхода контейнер удалится сам:

```shell
docker run -ti --rm --name alt alt:sisyphus /bin/bash
```

Посмотрел информацию о системе:

```shell
cat /etc/os-release
uname -a
```

Система: ALT Regular (Sisyphus), ядро общее с WSL2, на котором работает Docker.

![Информация о системе](img/inside.png)

## 4. Установка Fastfetch

Сначала попробовал обновить списки пакетов со стандартного сервера `ftp.altlinux.org`, но он отдавал файлы очень медленно (около 30 КБ/с, а списки пакетов весят около 60 МБ). В образе уже есть готовые файлы с зеркалами, только закомментированные. Я отключил стандартный сервер и включил зеркало Яндекса:

```shell
sed -i 's/^rpm/#rpm/' /etc/apt/sources.list.d/alt.list
sed -i 's|^#rpm \[alt\] http|rpm [alt] http|' /etc/apt/sources.list.d/yandex.list
grep -h '^rpm' /etc/apt/sources.list.d/*.list
```

![Переключение на зеркало Яндекса](img/mirror.png)

Обновил списки пакетов и установил Fastfetch. Добавил ключ `-y`, чтобы `apt-get` не спрашивал подтверждение:

```shell
apt-get update && apt-get install -y fastfetch
```

С зеркала всё скачалось за 18 секунд:

![Установка fastfetch](img/apt_install.png)

## 5. Запуск Fastfetch и выход

```shell
fastfetch
exit
docker ps -a
```

Fastfetch показал логотип Alt и сводку о системе. После `exit` контейнер удалился сам (из-за `--rm`), поэтому `docker ps -a` пустой:

![fastfetch](img/fastfetch.png)

## Вывод

Скачал и запустил Alt Linux в Docker, посмотрел информацию о системе, поменял зеркало репозитория на более быстрое, установил Fastfetch через `apt-get` и запустил его. Узнал, что флаг `--rm` удаляет контейнер сразу после выхода, а всё, что было установлено внутри, при этом пропадает.
