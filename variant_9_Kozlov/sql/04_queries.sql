SET NAMES utf8mb4;

-- 1. Проверка неизменности исторической цены при изменении цены в каталоге + ROLLBACK
START TRANSACTION;

SELECT
  p.name AS product_name,
  p.price AS price_before,
  (SELECT SUM(quantity * unit_price) FROM order_line) AS history_before
FROM product p
WHERE p.name = 'Шапка шерстяная';

UPDATE product
SET price = ROUND(price * 1.20, 2)
WHERE name = 'Шапка шерстяная';

SELECT
  p.name AS product_name,
  p.price AS price_after_update,
  (SELECT SUM(quantity * unit_price) FROM order_line) AS history_after_update
FROM product p
WHERE p.name = 'Шапка шерстяная';

ROLLBACK;

SELECT
  p.name AS product_name,
  p.price AS price_after_rollback,
  (SELECT SUM(quantity * unit_price) FROM order_line) AS history_after_rollback
FROM product p
WHERE p.name = 'Шапка шерстяная';

-- 2. Три проверки ограничений целостности (каждый запрос при запуске должен завершаться отказом СУБД):
-- Тест 1 (UNIQUE): отказ повторной пары модель и маркировка
-- INSERT INTO stock_item (product_id, size_id, available) VALUES (1, 1, 5);

-- Тест 2 (CHECK available >= 0): отказ отрицательного остатка
-- UPDATE stock_item SET available = -1 WHERE item_id = 1;

-- Тест 3 (FOREIGN KEY RESTRICT): отказ несуществующего внешнего ключа
-- INSERT INTO stock_item (product_id, size_id, available) VALUES (999, 1, 5);
