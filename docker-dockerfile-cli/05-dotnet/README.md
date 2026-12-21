# 05. Веб-приложение на C# (.NET)

[К списку лабораторных](../README.md) · [Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/dotNet.md)

Первый этап Dockerfile публикует ASP.NET Core приложение, второй запускает его без SDK. Маршрут `/` возвращает текстовое приветствие.

## Сборка и запуск

Команды выполняются из папки этой работы в WSL или Linux.

```bash
docker build -t dockerfile-lab-dotnet .
docker run -d --rm --name dockerfile-lab-dotnet -p 127.0.0.1:18085:80 dockerfile-lab-dotnet
curl -fsS http://127.0.0.1:18085/
```

## Проверка

Открыть <http://127.0.0.1:18085/> в браузере: страница выводит `Hello from Docker! Привет из Docker!`. Внутри контейнера используется порт `80`, снаружи `18085` вместо `8081`, чтобы не конфликтовать с другими работами. Остановка: `docker stop dockerfile-lab-dotnet`.

<!-- dockerfile-verification:begin -->
## Результат проверки

ASP.NET Core ответил по HTTP; результат снят в Edge.

![Локальная страница Docker в обычном окне Edge с адресной строкой](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команда запуска и результат проверки в Ubuntu WSL 2](wsl-launch.png)
