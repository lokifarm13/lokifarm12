# Приложение на TypeScript

[Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/TypeScript.md)

На первом этапе `tsc` компилирует исходник в `dist/index.js`. В финальный образ попадает только JavaScript: для запуска нужен Node.js, но не компилятор TypeScript.

## Сборка и запуск

Команды выполняются из папки этой работы, в терминале WSL.

```bash
docker build -t lokifarm-lab14 .
docker run --rm lokifarm-lab14
```

## Проверка

Ожидаемый вывод: `Hello, Developer! Welcome to TypeScript in Docker! 🐳`. Это консольная программа: пробрасывать порт и открывать браузер не нужно.

<!-- dockerfile-verification:begin -->
## Результат проверки

Приложение вывело приветствие. В финальном образе есть dist/index.js, компилятор TypeScript не установлен.

![Вывод живого запуска в терминале](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команды и результат во вкладке Ubuntu](wsl-launch.png)
