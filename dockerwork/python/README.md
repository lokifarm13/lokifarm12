# Лабораторная работа: Python в Docker для запуска скриптов

**Выполнил:** Михаил

**Цель работы:** запустить свой Python-скрипт в контейнере из официального образа **Python**, не устанавливая Python на компьютер, и поработать с интерактивной консолью Python в контейнере.

Образ на Docker Hub: https://hub.docker.com/_/python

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

## 2. Создание проекта

Создал папку `my_python_script` и в ней два скрипта: `script.py` из задания и свой `info.py`, который выводит версию Python, систему и имя компьютера:

```shell
mkdir my_python_script && cd my_python_script
echo "print('Hello from Python in Docker')" > script.py
cat > info.py << 'EOF'
import platform
import sys

print("Python:", sys.version.split()[0])
print("System:", platform.system(), platform.release())
print("Host:", platform.node())
print("Sum 1..100 =", sum(range(1, 101)))
EOF
ls -l
cat script.py
```

![Создание проекта](img/project.png)

Скрипты лежат в папке [my_python_script](my_python_script).

## 3. Запуск скрипта в контейнере

```shell
docker run --rm -v "$(pwd)":/app python:alpine python /app/script.py
docker run --rm -v "$(pwd)":/app python:alpine python /app/info.py
docker ps -a
docker images python
```

- `-v "$(pwd)":/app` — монтирует текущую папку с компьютера в папку `/app` внутри контейнера, поэтому Python в контейнере видит мои скрипты;
- `--rm` — контейнер удаляется сразу после того, как скрипт отработал;
- `python /app/script.py` — команда, которая выполняется в контейнере.

Образа `python:alpine` локально не было, поэтому при первом запуске Docker скачал его. Второй скрипт запустился сразу. `info.py` показал Python 3.15.2 и ядро WSL2: ядро у контейнера общее с хостом. В строке `Host` не имя моего компьютера, а ID контейнера. После выполнения контейнеров не осталось, `docker ps -a` пустой:

![Запуск скрипта](img/run_script.png)

## 4. Интерактивный Python

```shell
docker run -it --rm python:alpine python
```

Флаг `-it` открывает консоль Python (REPL) внутри контейнера. Выполнил несколько выражений:

```python
2 ** 100
name = 'Mikhail'
f'Привет, {name}!'
[x * x for x in range(1, 11)]
import sys, platform
sys.version
platform.platform()
exit()
```

Python считает большие числа без переполнения, русский текст работает. По `platform.platform()` видно, что образ собран на Alpine Linux с библиотекой `musl`. После `exit()` контейнер удалился, и я вернулся в свою командную строку.

![Интерактивный Python](img/repl.png)

## 5. Удаление образа

```shell
docker rmi python:alpine
docker images
ls
```

Образ удалён, а скрипты остались в папке на компьютере, потому что они не хранились в контейнере.

![Удаление образа](img/cleanup.png)

## Вывод

Запустил свои Python-скрипты в контейнере, примонтировав папку с ними через `-v`, и поработал в интерактивной консоли Python. Понял, что так можно запускать скрипты в нужной версии Python, не устанавливая его на компьютер, а флаг `--rm` не оставляет после себя лишних контейнеров.
