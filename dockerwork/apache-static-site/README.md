# Лабораторная работа: Apache со статическим сайтом на хосте

**Выполнил:** Михаил

**Цель работы:** запустить веб-сервер **Apache** (`httpd:alpine`) в Docker так, чтобы файлы сайта лежали не внутри контейнера, а в папке на моём компьютере (монтирование папки через `-v`), и сделать свою страницу статического сайта.

---

## 1. Подготовка (чистый лист)

Проверил, что контейнеров нет, и почистил тома:

```shell
docker ps -a
docker container prune -f
docker volume prune -f
docker ps -a
docker images
```

Запущенных и остановленных контейнеров не было. Образы не удалял (`docker image prune -a` в лабе необязательный).

![Очистка Docker](img/prep_clean.png)

## 2. Проверка порта 8081

Работаю в Ubuntu (WSL). Команда ничего не вывела, значит порт 8081 свободен:

```shell
ss -tuln | grep :8081
```

![Проверка порта](img/port_check.png)

## 3. Создание папки проекта

Создал папку `my-site` с файлом `index.html` и записал в него короткий код:

```shell
cd ~ && mkdir my-site && cd my-site && touch index.html
echo '<h1>Hello Docker!</h1>' > index.html
cat index.html
```

Чтобы на странице нормально отображался русский язык, добавил в начало файла тег `<meta charset="UTF-8">`:

```shell
sed -i '1i <meta charset="UTF-8">' index.html
cat index.html
ls -la
```

![Создание папки проекта](img/create_site.png)

## 4. Запуск Apache с монтированием папки

Я работаю из WSL (Linux), поэтому настраивать File Sharing в Docker Desktop не пришлось.

Находясь в папке `my-site`, запустил контейнер. Ключ `-v $(pwd):/usr/local/apache2/htdocs` подключает текущую папку с хоста в папку, из которой Apache отдаёт сайт:

```shell
docker run -d \
  --name my-apache-site \
  -p 8081:80 \
  -v $(pwd):/usr/local/apache2/htdocs \
  httpd:alpine
docker ps
```

Образа `httpd:alpine` локально не было, `docker run` скачал его сам:

![Запуск контейнера](img/docker_run.png)

Открыл http://localhost:8081 в браузере, Apache отдаёт мой файл:

![Hello Docker в браузере](img/web_hello.png)

## 5. Своя страница сайта

Отредактировал `index.html` в VS Code прямо в папке `my-site` на компьютере, а не внутри контейнера. С помощью нейросети сделал страницу для автосервиса «АвтоДок»: шапка с меню, главный блок с кнопкой записи и карточки услуг с ценами. Готовый файл лежит рядом: [my-site/index.html](my-site/index.html).

Обновил страницу в браузере, и новая версия сразу открылась. Перезапускать контейнер не пришлось:

![Страница автосервиса](img/web_site.png)

Проверил, что контейнер видит тот же файл, что и хост. Размер файла совпадает (4396 байт), а `curl` показывает, что страницу отдаёт Apache:

```shell
ls -la
docker exec my-apache-site ls -la /usr/local/apache2/htdocs
docker exec my-apache-site head -6 /usr/local/apache2/htdocs/index.html
curl -sI http://localhost:8081/
```

![Проверка монтирования](img/mount_check.png)

## 6. Управление контейнером

### Мониторинг

Ресурсы контейнера и его лог. В логе видны запросы из браузера: сначала маленькая страница (46 байт), потом новая (4396 байт):

```shell
docker stats --no-stream
docker logs my-apache-site
```

![Мониторинг](img/monitoring.png)

### Работа внутри контейнера

Зашёл в контейнер. Образ на Alpine Linux, поэтому оболочка `sh`:

```shell
docker exec -it my-apache-site sh
uname -a
cat /etc/os-release
httpd -v
ls htdocs
ps aux
exit
```

Внутри работает Apache 2.4: главный процесс от `root` и рабочие процессы от `www-data`.

![Внутри контейнера](img/inside.png)

## Вывод

Запустил Apache в Docker с сайтом, который лежит в папке на хосте. Узнал, что при монтировании папки через `-v` файлы можно менять в обычном редакторе на компьютере, и сервер сразу отдаёт новую версию без пересборки и перезапуска контейнера.
