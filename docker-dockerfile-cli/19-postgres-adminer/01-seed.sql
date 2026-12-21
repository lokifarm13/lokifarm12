BEGIN;
CREATE TABLE books (
    title text PRIMARY KEY,
    shelf text NOT NULL
);
INSERT INTO books (title, shelf) VALUES
    ('Введение в Docker', 'Сети'),
    ('Основы TCP/IP', 'Сети'),
    ('Практика SQL', 'Базы данных');
COMMIT;