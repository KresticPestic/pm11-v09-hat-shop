SET NAMES utf8mb4;

START TRANSACTION;

INSERT IGNORE INTO category (name)
SELECT DISTINCT TRIM(category) FROM stg_products WHERE TRIM(category) <> '';

INSERT IGNORE INTO subcategory (category_id, name)
SELECT DISTINCT c.category_id, TRIM(p.subcategory)
FROM stg_products p
JOIN category c ON c.name = TRIM(p.category)
WHERE TRIM(p.subcategory) <> '';

INSERT IGNORE INTO manufacturer (name)
SELECT DISTINCT TRIM(manufacturer) FROM stg_products WHERE TRIM(manufacturer) <> '';

INSERT IGNORE INTO size (label)
SELECT DISTINCT TRIM(label) FROM stg_sizes WHERE TRIM(label) <> '';

INSERT IGNORE INTO app_role (name)
SELECT DISTINCT TRIM(role) FROM stg_users WHERE TRIM(role) <> '';

INSERT INTO product (subcategory_id, manufacturer_id, name, image_path, description, composition, price)
SELECT
  sc.subcategory_id,
  m.manufacturer_id,
  TRIM(p.name),
  TRIM(p.image_path),
  TRIM(p.description),
  TRIM(p.composition),
  CAST(REPLACE(TRIM(p.price), ',', '.') AS DECIMAL(12,2))
FROM stg_products p
JOIN category c ON c.name = TRIM(p.category)
JOIN subcategory sc ON sc.category_id = c.category_id AND sc.name = TRIM(p.subcategory)
JOIN manufacturer m ON m.name = TRIM(p.manufacturer)
ON DUPLICATE KEY UPDATE
  subcategory_id = VALUES(subcategory_id),
  image_path = VALUES(image_path),
  description = VALUES(description),
  composition = VALUES(composition),
  price = VALUES(price);

INSERT INTO stock_item (product_id, size_id, available)
SELECT
  pr.product_id,
  sz.size_id,
  CAST(TRIM(s.available) AS SIGNED)
FROM stg_stock s
JOIN manufacturer m ON m.name = TRIM(s.manufacturer)
JOIN product pr ON pr.name = TRIM(s.name) AND pr.manufacturer_id = m.manufacturer_id
JOIN size sz ON sz.label = TRIM(s.size)
ON DUPLICATE KEY UPDATE
  available = VALUES(available);

INSERT INTO customer (login, last_name, first_name, patronymic, role_id)
SELECT
  TRIM(u.login),
  TRIM(u.last_name),
  TRIM(u.first_name),
  TRIM(u.patronymic),
  r.role_id
FROM stg_users u
JOIN app_role r ON r.name = TRIM(u.role)
ON DUPLICATE KEY UPDATE
  last_name = VALUES(last_name),
  first_name = VALUES(first_name),
  patronymic = VALUES(patronymic),
  role_id = VALUES(role_id);

INSERT IGNORE INTO sales_order (order_id, customer_id, ordered_at)
SELECT DISTINCT
  CAST(TRIM(o.order_id) AS UNSIGNED),
  cu.customer_id,
  STR_TO_DATE(TRIM(o.ordered_at), '%Y-%m-%d %H:%i:%s')
FROM stg_orders o
JOIN customer cu
  ON TRIM(CONCAT_WS(' ', cu.last_name, cu.first_name, NULLIF(cu.patronymic, ''))) = TRIM(o.full_name);

INSERT INTO order_line (order_id, item_id, quantity, unit_price)
SELECT
  CAST(TRIM(o.order_id) AS UNSIGNED),
  si.item_id,
  CAST(TRIM(o.quantity) AS UNSIGNED),
  CAST(REPLACE(TRIM(o.unit_price), ',', '.') AS DECIMAL(12,2))
FROM stg_orders o
JOIN manufacturer m ON m.name = TRIM(o.manufacturer)
JOIN product pr ON pr.name = TRIM(o.name) AND pr.manufacturer_id = m.manufacturer_id
JOIN size sz ON sz.label = TRIM(o.size)
JOIN stock_item si ON si.product_id = pr.product_id AND si.size_id = sz.size_id
ON DUPLICATE KEY UPDATE
  quantity = VALUES(quantity),
  unit_price = VALUES(unit_price);

COMMIT;
