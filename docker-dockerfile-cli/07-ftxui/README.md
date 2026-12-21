# Консольное меню на C++ и FTXUI

Приложение на C++17 показывает четыре пункта меню. Стрелками можно выбрать строку, Enter закрывает меню и выводит номер выбранного пункта.

```bash
docker build -t lokilab-ftxui .
docker run --rm -it --network none lokilab-ftxui
```

Для проверки выберите «Правка». После Enter должна появиться строка `Вы выбрали пункт 2`.

### Проверка внутри контейнера

```bash
docker run --rm -it --network none --entrypoint bash lokilab-ftxui
ls -l /usr/local/bin/ftxui_demo
exit
```

[Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/ftxui.md)

[К списку лабораторных](../README.md)

<!-- dockerfile-verification:begin -->
## Результат проверки

В реальном терминале Ubuntu WSL стрелкой выбрана «Правка», Enter вывел «Вы выбрали пункт 2». Код выхода 0.

![Вывод живого запуска в терминале](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команды и результат во вкладке Ubuntu](wsl-launch.png)
