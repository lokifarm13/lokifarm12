# PostgreSQL и pgAdmin

Связать оценки с дисциплинами и вывести средний балл по каждой дисциплине.

PostgreSQL собирается из `Dockerfile`. При первом старте на пустом томе он выполняет `01-seed.sql`; при обычном перезапуске данные сохраняются. Второй контейнер отвечает только за веб-интерфейс. Внутри сети Compose база доступна по имени `db`, порт базы на компьютере не публикуется.

## Запуск в WSL

Открыть Bash в этой папке. Нужны Docker с Compose и команда `openssl`. Один раз создать локальные пароли; файл `.env` не входит в Git и не попадает в контекст сборки.

```bash
if [ ! -e .env ]; then
  umask 077
  printf 'DB_PASSWORD=%s\n' "$(openssl rand -hex 20)" > .env
  printf 'UI_PASSWORD=%s\n' "$(openssl rand -hex 20)" >> .env
fi
docker compose up -d --build
docker compose ps
```

Открыть <http://127.0.0.1:18082>. Войти в pgAdmin с `student@example.org` и `UI_PASSWORD` из `.env`. Выбрать **Register → Server**, имя `Колледж`. На вкладке **Connection**: Host `db`, Port `5432`, Maintenance database `college`, Username `postgres`, Password = `DB_PASSWORD` (это не пароль pgAdmin). Открыть **Databases → college → Query Tool**, вставить запрос из `check.sql`, нажать Execute.

## Контрольный запрос

```sql
SELECT c.title, round(avg(m.points), 1) AS average
FROM courses AS c
JOIN marks AS m ON m.course_id = c.id
GROUP BY c.id, c.title
ORDER BY average DESC, c.title;
```

Ожидаемый результат: SQL → 90.0; Linux → 75.0. Чтобы сверить его с ответом базы напрямую:

```bash
docker compose exec -T db psql -X -U postgres -d college -v ON_ERROR_STOP=1 < check.sql
```

Для отчёта подойдёт кадр с текстом запроса и таблицей результата в веб-интерфейсе. Пароли в кадр не включать. После проверки остановить оба контейнера:

```bash
docker compose down
```

[Документация интерфейса](https://www.pgadmin.org/docs/pgadmin4/latest/container_deployment.html) · [Образ PostgreSQL](https://github.com/docker-library/docs/blob/master/postgres/README.md)

<!-- dockerfile-verification:begin -->
## Результат проверки

PostgreSQL выполнил контрольный SQL в psql; результат запроса в браузере pgAdmin подтверждён снимком.

![Результат SQL-запроса в pgAdmin, окно Edge с адресной строкой](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команда запуска и результат проверки в Ubuntu WSL 2](wsl-launch.png)
