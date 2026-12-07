# Лабораторная работа: Portainer в Docker

**Выполнил:** Михаил

**Цель работы:** запустить **Portainer** — веб-панель для управления Docker, создать в ней администратора и посмотреть через браузер свои контейнеры, образы и тома.

Образ на Docker Hub: https://hub.docker.com/r/portainer/portainer-ce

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

## 2. Проверка портов 9000 и 9443

Команда ничего не вывела, значит оба порта свободны:

```shell
ss -tuln | grep -E ':(9000|9443)'
```

![Проверка портов](img/port_check.png)

## 3. Запуск Portainer (вариант с томом)

```shell
docker run -d \
  --name portainer \
  -p 9000:9000 \
  -p 9443:9443 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v portainer_data:/data \
  --restart unless-stopped \
  portainer/portainer-ce:latest
docker ps
docker images portainer/portainer-ce
docker volume ls
```

- `-p 9000:9000` — веб-интерфейс по HTTP, `-p 9443:9443` — по HTTPS;
- `-v /var/run/docker.sock:/var/run/docker.sock` — даёт Portainer доступ к Docker на компьютере, через этот сокет он видит и управляет контейнерами;
- `-v portainer_data:/data` — именованный том, в нём Portainer хранит пользователей и настройки;
- `--restart unless-stopped` — контейнер сам запустится после перезагрузки, если я не остановил его вручную.

Docker скачал образ (201 МБ) и сам создал том `portainer_data`:

![Запуск контейнера](img/docker_run.png)

## 4. Токен для первого входа

Для создания администратора нужен токен, он печатается в логе контейнера:

```shell
docker logs portainer
```

Токен — строка `setup_token=...` в рамке из знаков `=`. Ещё в логе видно, что Portainer 2.45.4 сам сгенерировал SSL-сертификат и запустил HTTP-сервер на 9000 и HTTPS на 9443.

![Логи с токеном](img/logs.png)

## 5. Portainer в браузере

### Создание администратора

Открыл http://localhost:9000. Ввёл имя `admin`, придумал пароль (не короче 12 символов, иначе кнопка неактивна) и вставил токен из лога. Нажал **Create user**:

![Создание администратора](img/web_setup.png)

> Создать администратора нужно в первые 5 минут после запуска, иначе Portainer заблокирует настройку и контейнер придётся перезапустить.

Дальше Portainer предложил включить Edge Compute — управление удалёнными машинами. Мне это не нужно, нажал **Skip**, а на следующем экране **Get Started**, чтобы работать с локальным Docker:

![Edge Compute](img/web_wizard.png)

### Главная страница (Home)

На странице **Home** появилось окружение `local`: это Docker на моём компьютере (Standalone 29.8.0, подключён через `/var/run/docker.sock`), видно 12 ядер и 16.5 ГБ памяти:

![Portainer Home](img/web_home.png)

### Dashboard и список контейнеров

Открыл окружение `local`. На **Dashboard** сводка: 1 запущенный контейнер, 7 образов, 1 том и 3 сети. Это то же самое, что показывают `docker ps`, `docker images` и `docker volume ls`, только в браузере:

![Dashboard](img/web_dashboard.png)

В разделе **Containers** виден сам Portainer с его IP-адресом и портами. Отсюда можно запускать, останавливать и удалять контейнеры кнопками, не набирая команды:

![Список контейнеров](img/web_containers.png)

## 6. Управление контейнером

### Мониторинг

```shell
docker stats --no-stream
docker inspect -f '{{.HostConfig.RestartPolicy.Name}}' portainer
```

Portainer занимает около 31 МБ памяти. `docker inspect` подтверждает политику перезапуска `unless-stopped`.

![docker stats](img/stats.png)

### Остановка и удаление

```shell
docker stop portainer
docker rm portainer
docker volume ls
docker volume rm portainer_data
docker rmi portainer/portainer-ce:latest
docker ps -a
docker images
```

Том `portainer_data` именованный, поэтому удалил его по имени через `docker volume rm`. Если бы я его оставил, при следующем запуске Portainer сразу попросил бы войти под уже созданным `admin`.

![Удаление](img/stop_rm.png)

## Вывод

Запустил Portainer с доступом к Docker через `docker.sock` и томом для настроек, взял токен из лога, создал администратора и посмотрел в браузере окружение, контейнеры, образы и тома. Понял, что Portainer — это графическая оболочка над теми же командами Docker. Доступ к `docker.sock` даёт ему полный контроль над Docker, поэтому пароль администратора должен быть надёжным.
