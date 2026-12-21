# 15. Консольное приложение на Pascal

[К списку лабораторных](../README.md) · [Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/Pascal.md)

Программу компилирует Free Pascal 3.2.2. Вместо стороннего образа из методички используется [пакет Debian](https://packages.debian.org/bookworm/fp-compiler) с той же версией компилятора. Финальный образ содержит бинарник без компилятора.

## Сборка и запуск

Команды выполняются из папки этой работы в WSL или Linux.

```bash
docker build -t dockerfile-lab-pascal .
docker run --rm dockerfile-lab-pascal
```

## Проверка

Команда выводит `Hello from Pascal in Docker!` и завершается с кодом 0. В логе сборки Free Pascal показывает свою версию.

<!-- dockerfile-verification:begin -->
## Результат проверки

Сборка и запуск прошли в Ubuntu WSL 2.

![Вывод живого запуска в терминале](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команды и результат во вкладке Ubuntu](wsl-launch.png)
