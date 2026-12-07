# Лабораторная работа: LibreDB Studio в Docker

**Выполнил:** Михаил

**Цель работы:** запустить **LibreDB Studio** — веб-среду для работы с базами данных (SQL IDE в браузере), войти в неё и выполнить SQL-запрос к встроенной демонстрационной базе.

Образ: `ghcr.io/libredb/libredb-studio` (GitHub Container Registry), проект: https://github.com/libredb/libredb-studio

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

## 2. Проверка порта 3000

Команда ничего не вывела, значит порт свободен:

```shell
ss -tuln | grep ':3000'
```

![Проверка порта](img/port_check.png)

## 3. Первый запуск (в консоли)

```shell
docker run -p 3000:3000 ghcr.io/libredb/libredb-studio:latest
```

Образ скачивается не с Docker Hub, а из реестра GitHub (`ghcr.io`). Без `-d` контейнер работает прямо в терминале, и весь его вывод виден сразу. LibreDB Studio 1.3.0 написан на Next.js. При первом запуске он сам сгенерировал логин и пароль администратора (`Email` и `Password` в рамке) и создал демонстрационную базу SQLite `sample-employees.db`. Остановил его по `Ctrl+C` (в конце видно `^C`).

![Запуск в консоли](img/run_fg.png)

После `Ctrl+C` контейнер не удалился, а остановился (`Exited (130)` — код выхода после `Ctrl+C`). Имя `thirsty_edison` Docker придумал сам, потому что я не указал `--name`:

```shell
docker ps -a
```

![Остановленный контейнер](img/ps_after_fg.png)

Удалил его и проверил, что порт 3000 освободился:

```shell
docker rm thirsty_edison
ss -tuln | grep ':3000'
```

![Удаление первого контейнера](img/rm_fg.png)

## 4. Запуск в фоне со своим логином и паролем

```shell
docker run -d \
  --name libredb-studio \
  -p 3000:3000 \
  -e ADMIN_EMAIL=admin@example.com \
  -e ADMIN_PASSWORD=YourStrongPassword \
  -e JWT_SECRET=your-random-32-char-secret-string \
  ghcr.io/libredb/libredb-studio:latest
sleep 5; docker ps
docker logs libredb-studio | grep -v '^$'
```

- `ADMIN_EMAIL` и `ADMIN_PASSWORD` — логин и пароль администратора, теперь они заданы заранее, поэтому в логе их больше нет;
- `JWT_SECRET` — секретная строка, которой сервер подписывает токены входа;
- `grep -v '^$'` убирает из лога пустые строки.

Образ уже скачан, поэтому контейнер запустился сразу.

![Запуск в фоне](img/docker_run.png)

> Пароли из задания подходят только для учебной работы. В реальном проекте пароль и `JWT_SECRET` должны быть длинными и случайными, например `openssl rand -hex 32`.

## 5. LibreDB Studio в браузере

### Вход

Открыл http://localhost:3000. Слева описание: LibreDB Studio умеет подключаться к 42 видам баз данных. Справа форма входа **Sign in**:

![Страница входа](img/web_login.png)

### Панель администратора

Вошёл как `admin@example.com`. Открылась панель **Admin Dashboard**: два подключения к встроенным демонстрационным базам (`Sample (Employees)` и `Sample (LibreDB)`), обе работают, запросов пока 0. В **Recent Activity** записан мой вход.

![Панель администратора](img/web_main.png)

### SQL-запрос

Нажал **Editor** и выбрал базу `Sample (Employees)`. Слева 6 таблиц учебной базы сотрудников. Написал запрос, который считает количество сотрудников в каждом отделе, и нажал **RUN**:

```sql
SELECT d.dept_name, COUNT(*) AS employees
FROM dept_emp de
JOIN department d ON d.dept_no = de.dept_no
GROUP BY d.dept_name
ORDER BY employees DESC;
```

Запрос выполнился за 3 мс и вернул 9 отделов. Больше всего сотрудников в отделе Development (289).

![Результат запроса](img/web_query.png)

## 6. Удаление проекта

```shell
docker ps -a
docker stop libredb-studio
docker rm libredb-studio
docker images
docker image rm ghcr.io/libredb/libredb-studio:latest
docker ps -a
```

Образ весит 1.06 ГБ, удалил его командой `docker image rm` (это то же, что `docker rmi`).

![Удаление](img/stop_rm.png)

## Вывод

Запустил LibreDB Studio двумя способами: в консоли, где пароль генерируется автоматически, и в фоне с логином и паролем из переменных окружения. Вошёл в веб-интерфейс и выполнил SQL-запрос с `JOIN` и `GROUP BY` к демонстрационной базе. Понял, что контейнер без `-d` занимает терминал и после `Ctrl+C` не удаляется сам, а только останавливается.
