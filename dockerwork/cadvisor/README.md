# Лабораторная работа: мониторинг Docker-контейнеров с cAdvisor

**Выполнил:** Михаил

**Цель работы:** запустить **cAdvisor** (Container Advisor от Google) — веб-панель, которая собирает статистику использования процессора, памяти и дисков, и посмотреть её в браузере.

Образ из задания: https://hub.docker.com/r/lagoudocker/cadvisor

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

```shell
netstat -tuln | grep :8082
ss -tuln | grep :8082
```

В моей Ubuntu нет `netstat` (он входит в старый пакет `net-tools`, который больше не ставится по умолчанию), поэтому проверил тем же способом через `ss`. Команда ничего не вывела, значит порт свободен:

![Проверка порта](img/port_check.png)

## 3. Запуск cAdvisor из задания (v0.37.0)

```shell
docker run -d \
  --volume=//:/rootfs:ro \
  --volume=//var/run:/var/run:ro \
  --volume=//sys:/sys:ro \
  --volume=//var/lib/docker/:/var/lib/docker:ro \
  --volume=//dev/disk/:/dev/disk:ro \
  --publish=8082:8080 \
  --name=cadvisor \
  --privileged \
  --device=//dev/kmsg \
  lagoudocker/cadvisor:v0.37.0
sleep 5; docker ps
docker images lagoudocker/cadvisor
```

- папки `/`, `/var/run`, `/sys`, `/var/lib/docker` и `/dev/disk` монтируются только для чтения (`:ro`): из них cAdvisor читает статистику системы и контейнеров;
- `--privileged` и `--device=/dev/kmsg` дают доступ к системным данным ядра;
- двойной слэш `//` в путях нужен для Git Bash на Windows, чтобы он не переделывал пути. В WSL `//` работает как обычный `/`.

![Запуск контейнера](img/docker_run.png)

### cAdvisor 0.37 в браузере

Открыл http://localhost:8082, cAdvisor сам перешёл на страницу `/containers/`. Видны ядра процессора (12 штук) и лимит памяти (15.39 ГБ):

![cAdvisor](img/web_root_old.png)

Но ниже, в разделе **Usage**, все стрелки на нуле и процессов нет:

![Пустая статистика](img/web_usage_old.png)

На странице **Docker Containers** cAdvisor видит Docker 29.8.0, 7 образов и 1 контейнер, но списка контейнеров со статистикой нет:

![Docker Containers](img/web_docker_old.png)

### Почему нет данных

Посмотрел логи:

```shell
docker logs cadvisor
docker stop cadvisor && docker rm cadvisor
```

Причина в первой строке: `Cannot detect current cgroup on cgroup v2`. Статистику контейнеров Linux хранит в **cgroups**, а WSL2 и современные дистрибутивы используют новую версию cgroup v2. cAdvisor 0.37.0 вышел в 2020 году и с ней не работает. Поэтому остановил и удалил этот контейнер.

![Логи старой версии](img/logs_old.png)

## 4. Актуальная версия cAdvisor (v0.55.1)

Запустил ту же команду с актуальным официальным образом из реестра Google `gcr.io`. Чтобы было что мониторить, заранее запустил тестовый Nginx:

```shell
docker run -d --name test-nginx -p 8083:80 nginx:latest
docker run -d \
  --volume=//:/rootfs:ro \
  --volume=//var/run:/var/run:ro \
  --volume=//sys:/sys:ro \
  --volume=//var/lib/docker/:/var/lib/docker:ro \
  --volume=//dev/disk/:/dev/disk:ro \
  --publish=8082:8080 \
  --name=cadvisor \
  --privileged \
  --device=//dev/kmsg \
  gcr.io/cadvisor/cadvisor:v0.55.1
```

![Запуск новой версии](img/docker_run_new.png)

```shell
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}'
docker logs cadvisor 2>&1 | grep -E 'Version:|docker container factory|Starting cAdvisor'
docker images | grep -E 'IMAGE|cadvisor'
```

Новый cAdvisor запустился (`healthy`) и весит в 2 раза меньше старого. В логе видно, что подключиться к Docker напрямую он не смог: `docker container factory failed ... containerd.sock`. В Docker Desktop контейнеры работают в отдельной служебной системе `docker-desktop`, и её сокета `containerd` нет в моей Ubuntu.

![Статус новой версии](img/status_new.png)

### Статистика в браузере

Обновил http://localhost:8082. Теперь в разделе **Usage** стрелка памяти показывает 3%:

![Usage](img/web_usage_new.png)

Ниже графики загрузки процессора, отдельно для пользовательских процессов и ядра, и график памяти (около 420 МБ). Это статистика всей виртуальной машины WSL2. Отдельные контейнеры по именам cAdvisor в Docker Desktop не показывает из-за той же проблемы с `containerd`. На обычном Linux с Docker Engine список контейнеров со своими графиками появился бы на странице **Docker Containers**.

![Графики CPU и памяти](img/web_cpu_new.png)

## 5. Остановка и удаление

```shell
docker stop cadvisor test-nginx
docker rm cadvisor test-nginx
docker rmi lagoudocker/cadvisor:v0.37.0 gcr.io/cadvisor/cadvisor:v0.55.1
docker ps -a
docker images
```

![Удаление](img/stop_rm.png)

## Вывод

Запустил cAdvisor и открыл его в браузере. Версия 0.37.0 из задания открывается, но не показывает статистику: она не поддерживает cgroup v2, который используется в WSL2. Это видно в логах контейнера. Актуальная версия 0.55.1 рисует графики процессора и памяти. Понял, что старые образы могут не работать на новых системах и что первым делом нужно смотреть `docker logs`.
