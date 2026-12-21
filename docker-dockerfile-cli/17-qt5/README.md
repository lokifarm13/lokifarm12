# Окно на C++ и Qt 5

Программа открывает окно 400 × 200 и показывает по центру надпись «Привет из Docker + Qt!».

### Запуск в WSLg

Из Ubuntu в WSL:

```bash
docker build -t lokilab-qt5 .
bash run.sh
```

Скрипт передаёт контейнеру локальный сокет X11. Менять разрешения X-сервера не требуется. Если WSLg недоступен, окно можно проверить на изолированном дисплее.

### Скриншот без WSLg

```bash
docker build --target evidence -t lokilab-qt5-evidence .
container=$(docker create --init --network none lokilab-qt5-evidence)
docker start -a "$container" && docker cp "$container:/tmp/window.png" window.png
docker rm "$container"
```

В этом режиме программа запускается в контейнере и окно снимается с виртуального экрана Xvfb.

[Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/cppQt5.md)

[К списку лабораторных](../README.md)

<!-- dockerfile-verification:begin -->
## Результат проверки

Сборка и запуск прошли в Ubuntu WSL 2.

![Окно приложения из Docker на рабочем столе Windows (WSLg)](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команда запуска и результат проверки в Ubuntu WSL 2](wsl-launch.png)
