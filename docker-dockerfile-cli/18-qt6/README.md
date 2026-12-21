# Окно на C++ и Qt 6

В окне фиксированного размера 400 × 200 отображаются надпись и кнопка «Нажми меня». Компоненты расположены вертикально; кнопка выровнена по центру.

### Запуск в WSLg

Из Ubuntu в WSL:

```bash
docker build -t lokilab-qt6 .
bash run.sh
```

Скрипт передаёт контейнеру локальный сокет X11. Менять разрешения X-сервера не требуется. Если WSLg недоступен, окно можно проверить на изолированном дисплее.

### Скриншот без WSLg

```bash
docker build --target evidence -t lokilab-qt6-evidence .
container=$(docker create --init --network none lokilab-qt6-evidence)
docker start -a "$container" && docker cp "$container:/tmp/window.png" window.png
docker rm "$container"
```

В этом режиме программа запускается в контейнере и окно снимается с виртуального экрана Xvfb.

[Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/cppQt6.md)

[К списку лабораторных](../README.md)

<!-- dockerfile-verification:begin -->
## Результат проверки

Сборка и запуск прошли в Ubuntu WSL 2.

![Окно приложения из Docker на рабочем столе Windows (WSLg)](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команда запуска и результат проверки в Ubuntu WSL 2](wsl-launch.png)
