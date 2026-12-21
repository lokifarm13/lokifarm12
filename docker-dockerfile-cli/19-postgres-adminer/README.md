# PostgreSQL и Adminer

Разложить книги по разделам библиотеки и посчитать, сколько книг попало в каждый раздел.

PostgreSQL собирается из `Dockerfile`. При первом старте на пустом томе он выполняет `01-seed.sql`; при обычном перезапуске данные сохраняются. Второй контейнер отвечает только за веб-интерфейс. Внутри сети Compose база доступна по имени `db`, порт базы на компьютере не публикуется.

## Запуск в WSL

Открыть Bash в этой папке. Нужны Docker с Compose и команда `openssl`. Один раз создать локальные пароли; файл `.env` не входит в Git и не попадает в контекст сборки.

```bash
if [ ! -e .env ]; then
  umask 077
  printf 'DB_PASSWORD=%s\n' "$(openssl rand -hex 20)" > .env
fi
docker compose up -d --build
docker compose ps
```

Открыть <http://127.0.0.1:18081>. В форме входа выбрать **PostgreSQL**, сервер `db`, пользователь `postgres`, база `college`. Ввести `DB_PASSWORD` из локального `.env`. Перейти в **SQL-команда** и вставить запрос из `check.sql`.

## Контрольный запрос

```sql
SELECT shelf, count(*) AS books
FROM books
GROUP BY shelf
ORDER BY books DESC, shelf;
```

Ожидаемый результат: «Сети» → 2; «Базы данных» → 1. Чтобы сверить его с ответом базы напрямую:

```bash
docker compose exec -T db psql -X -U postgres -d college -v ON_ERROR_STOP=1 < check.sql
```

Для отчёта подойдёт кадр с текстом запроса и таблицей результата в веб-интерфейсе. Пароли в кадр не включать. После проверки остановить оба контейнера:

```bash
docker compose down
```

[Документация интерфейса](https://github.com/docker-library/docs/blob/master/adminer/README.md) · [Образ PostgreSQL](https://github.com/docker-library/docs/blob/master/postgres/README.md)

<!-- dockerfile-verification:begin -->
## Результат проверки

PostgreSQL выполнил контрольный SQL в psql; результат запроса в браузере Adminer подтверждён снимком.

![Результат SQL-запроса в Adminer, окно Edge с адресной строкой](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команда запуска и результат проверки в Ubuntu WSL 2](wsl-launch.png)
