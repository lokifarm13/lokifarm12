# Лабораторная работа: Node.js в Docker для JavaScript

**Выполнил:** Михаил

**Цель работы:** запустить консоль **Node.js** (REPL) в контейнере из официального образа, выполнить в ней JavaScript-код, а также запустить однострочную команду и свой скрипт, не устанавливая Node.js на компьютер.

Образ на Docker Hub: https://hub.docker.com/_/node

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

## 2. Node.js REPL

```shell
docker run -it --rm node:alpine node
```

Образа `node:alpine` локально не было, поэтому Docker сначала скачал его, а затем открыл консоль Node.js v26.14.0. Выполнил в ней несколько команд:

```js
console.log('Hello from Docker!');
process.version
const nums = [5, 3, 8, 1];
nums.map(n => n * 2)
nums.sort((a, b) => a - b)
`Привет, ${'Mikhail'}! Сегодня ${new Date().toLocaleDateString('ru-RU')}`
os.hostname()
.exit
```

- `console.log` печатает строку, а REPL дополнительно показывает `undefined`: это значение, которое возвращает сама функция;
- `map` и `sort` — методы массива, REPL сразу выводит результат;
- в шаблонной строке (обратные кавычки) работают подстановки `${...}` и русский текст;
- `os.hostname()` вернул ID контейнера: в REPL модуль `os` доступен без `require`.

После `.exit` контейнер удалился сам (флаг `--rm`).

![Node.js REPL](img/repl.png)

## 3. Однострочная команда

То же самое можно сделать одной командой, без входа в консоль:

```shell
docker run --rm node:alpine node -e "console.log('Hello')"
docker run --rm node:alpine node -e "console.log('Node', process.version, 'on', process.platform, process.arch)"
docker ps -a
```

Образ уже скачан, поэтому всё запускается сразу. Контейнер выполняет код, выводит результат и удаляется:

![Однострочная команда](img/one_liner.png)

## 4. Свой скрипт

Создал папку `my_node_script` со скриптом `hello.js` и запустил его, примонтировав папку в контейнер:

```shell
mkdir my_node_script && cd my_node_script
cat > hello.js << 'EOF'
const students = ['Mikhail', 'Anna', 'Ivan'];

console.log(`Node.js ${process.version} в контейнере ${require('os').hostname()}`);
students.forEach((name, i) => console.log(`${i + 1}. Привет, ${name}!`));
console.log('Всего студентов:', students.length);
EOF
docker run --rm -v "$(pwd)":/app -w /app node:alpine node hello.js
docker ps -a
```

`-v "$(pwd)":/app` монтирует текущую папку в контейнер, а `-w /app` делает её рабочей, поэтому `node hello.js` находит файл. Скрипт лежит в папке [my_node_script](my_node_script).

![Свой скрипт](img/script.png)

## 5. Удаление образа

```shell
docker rmi node:alpine
docker images
```

![Удаление образа](img/cleanup.png)

## Вывод

Запустил консоль Node.js в контейнере, выполнил в ней JavaScript-код, а также запустил код одной командой через `node -e` и свой скрипт через примонтированную папку. Понял, что для запуска JavaScript не обязательно ставить Node.js на компьютер: достаточно образа `node`, а флаг `--rm` убирает контейнер сразу после работы.
