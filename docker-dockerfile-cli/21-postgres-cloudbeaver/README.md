# PostgreSQL и CloudBeaver

Посчитать стоимость всей партии компьютерных комплектующих: количество каждого товара умножается на его цену.

PostgreSQL собирается из `Dockerfile`. При первом старте на пустом томе он выполняет `01-seed.sql`; при обычном перезапуске данные сохраняются. Второй контейнер отвечает только за веб-интерфейс. Внутри сети Compose база доступна по имени `db`, порт базы на компьютере не публикуется.

## Запуск в WSL

Открыть Bash в этой папке. Нужны Docker с Compose и команда `openssl`. Один раз создать локальные пароли; файл `.env` не входит в Git и не попадает в контекст сборки.

```bash
if [ ! -e .env ]; then
  umask 077
  printf 'DB_PASSWORD=%s\n' "$(openssl rand -hex 20)" > .env
  printf 'UI_PASSWORD=Aa1-%s\n' "$(openssl rand -hex 20)" >> .env
fi
docker compose up -d --build
docker compose ps
```

Открыть <http://127.0.0.1:18083>. Войти в CloudBeaver как `student` с `UI_PASSWORD` из `.env`. Если при первом старте открыт мастер настройки, завершить его с этой локальной учётной записью, не включая анонимный доступ. В списке подключений добавить **PostgreSQL**: Host `db`, Port `5432`, Database `college`, User `postgres`, Password = `DB_PASSWORD`. Проверить соединение (Test), открыть SQL Editor для базы `college`, выполнить `check.sql`.

## Контрольный запрос

```sql
SELECT sum(quantity * price) AS total_cost
FROM stock;
```

Ожидаемый результат: 2100.00 (4 × 125 + 2 × 800). Чтобы сверить его с ответом базы напрямую:

```bash
docker compose exec -T db psql -X -U postgres -d college -v ON_ERROR_STOP=1 < check.sql
```

Для отчёта подойдёт кадр с текстом запроса и таблицей результата в веб-интерфейсе. Пароли в кадр не включать. После проверки остановить оба контейнера:

```bash
docker compose down
```

[Документация интерфейса](https://dbeaver.com/docs/cloudbeaver/Server-configuration/) · [Образ PostgreSQL](https://github.com/docker-library/docs/blob/master/postgres/README.md)

<!-- dockerfile-verification:begin -->
## Результат проверки

PostgreSQL выполнил контрольный SQL в psql; результат запроса в браузере CloudBeaver подтверждён снимком.

![Результат SQL-запроса в CloudBeaver, окно Edge с адресной строкой](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команда запуска и результат проверки в Ubuntu WSL 2](wsl-launch.png)
