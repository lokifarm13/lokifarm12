# 10. Консольное приложение на Rust

[К списку лабораторных](../README.md) · [Методичка](https://github.com/rurewa/imfua/blob/main/content/Docker/Dockerfile/Rust.md)

Cargo компилирует программу в режиме release. Во второй слой попадает только бинарник, а запуск идёт от обычного пользователя. Обе стадии на Debian Bookworm, чтобы версии системных библиотек совпадали.

## Сборка и запуск

Команды выполняются из папки этой работы в WSL или Linux.

```bash
docker build -t dockerfile-lab-rust .
docker run --rm dockerfile-lab-rust

docker run -it --rm --entrypoint sh dockerfile-lab-rust
./rust-app
exit
```

## Проверка

Отдельно проверить обычный запуск и запуск бинарника внутри оболочки. В обоих случаях должны появиться две строки приветствия. Для проверки оболочки без интерактивного терминала: `docker run --rm --entrypoint sh dockerfile-lab-rust -c './rust-app'`.

<!-- dockerfile-verification:begin -->
## Результат проверки

Проверены обычный запуск и повторный запуск rust-app из shell контейнера под непривилегированным пользователем.

![Вывод живого запуска в терминале](result.png)
<!-- dockerfile-verification:end -->

### Запуск из Ubuntu WSL 2

![Команды и результат во вкладке Ubuntu](wsl-launch.png)
