BEGIN;
CREATE TABLE stock (
    item text PRIMARY KEY,
    quantity integer NOT NULL CHECK (quantity >= 0),
    price numeric(8, 2) NOT NULL CHECK (price >= 0)
);
INSERT INTO stock (item, quantity, price) VALUES
    ('Кабель', 4, 125.00),
    ('Хаб', 2, 800.00);
COMMIT;