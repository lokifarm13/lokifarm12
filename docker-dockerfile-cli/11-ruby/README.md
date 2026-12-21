# 11. Консольное приложение на Ruby

[К списку лабораторных](../README.md) · [Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/Ruby.md)

Скрипт загружает случайный факт о котах из открытого API `catfact.ninja` через HTTParty. Для проверки нужен доступ к интернету из контейнера.

## Сборка и запуск

Команды выполняются из папки этой работы в WSL или Linux.

```bash
docker build -t dockerfile-lab-ruby .
docker run --rm dockerfile-lab-ruby
```

## Проверка

Успешный запуск выводит непустой факт из ответа API. Текст может меняться от запуска к запуску. При ошибке сети или сервиса скрипт печатает причину и завершает работу с ненулевым кодом.

<!-- dockerfile-verification:begin -->
## Результат проверки

Сборка и запуск прошли в Ubuntu WSL 2.

![Вывод живого запуска в терминале](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команды и результат во вкладке Ubuntu](wsl-launch.png)
