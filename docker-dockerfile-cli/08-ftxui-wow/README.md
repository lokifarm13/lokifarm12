# Анимированная шкала на C++ и FTXUI

Шкала движется от нуля до заполнения и обратно. При каждом кадре значение вычисляется по прошедшему времени. Кнопка `Exit` закрывает приложение; можно также нажать Ctrl+C.

```bash
docker build -t lokilab-ftxui-wow .
docker run --rm -it --network none lokilab-ftxui-wow
```

Для проверки проследите за шкалой несколько секунд, затем нажмите Enter на кнопке `Exit`.

### Проверка внутри контейнера

```bash
docker run --rm -it --network none --entrypoint bash lokilab-ftxui-wow
ls -l /usr/local/bin/ftxui_wow
exit
```

[Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/ftxui_wow.md)

[К списку лабораторных](../README.md)

<!-- dockerfile-verification:begin -->
## Результат проверки

В реальном терминале Ubuntu WSL проверены анимированный Gauge и выход через Exit, код 0. Запись TTY содержит 127 различных уровней заполнения.

![Вывод живого запуска в терминале](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команды и результат во вкладке Ubuntu](wsl-launch.png)
