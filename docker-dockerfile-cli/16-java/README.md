# 16. Консольное приложение на Java

[К списку лабораторных](../README.md) · [Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/java.md)

Maven собирает JAR под Java 17. Главный класс `com.example.MyApp` указан в манифесте, чтобы запускать приложение через `java -jar`. Во второй стадии остаются JRE и готовый JAR.

## Сборка и запуск

Команды выполняются из папки этой работы в WSL или Linux.

```bash
docker build -t dockerfile-lab-java .
docker run --rm dockerfile-lab-java
```

## Проверка

После запуска в терминале появляется `Hello, World! from Dockerized Java!`. Команда должна завершиться с кодом 0.

<!-- dockerfile-verification:begin -->
## Результат проверки

Сборка и запуск прошли в Ubuntu WSL 2.

![Вывод живого запуска в терминале](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команды и результат во вкладке Ubuntu](wsl-launch.png)
