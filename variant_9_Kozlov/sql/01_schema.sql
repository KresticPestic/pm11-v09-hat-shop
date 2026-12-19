SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS category (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  CONSTRAINT uq_category_name UNIQUE (name),
  CONSTRAINT chk_category_name CHECK (TRIM(name) <> '')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS subcategory (
  subcategory_id INT AUTO_INCREMENT PRIMARY KEY,
  category_id INT NOT NULL,
  name VARCHAR(120) NOT NULL,
  CONSTRAINT uq_subcategory_cat_name UNIQUE (category_id, name),
  CONSTRAINT chk_subcategory_name CHECK (TRIM(name) <> ''),
  CONSTRAINT fk_subcategory_category FOREIGN KEY (category_id)
    REFERENCES category(category_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS manufacturer (
  manufacturer_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  CONSTRAINT uq_manufacturer_name UNIQUE (name),
  CONSTRAINT chk_manufacturer_name CHECK (TRIM(name) <> '')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS size (
  size_id INT AUTO_INCREMENT PRIMARY KEY,
  label VARCHAR(32) NOT NULL,
  CONSTRAINT uq_size_label UNIQUE (label),
  CONSTRAINT chk_size_label CHECK (TRIM(label) <> '')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS product (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  subcategory_id INT NOT NULL,
  manufacturer_id INT NOT NULL,
  name VARCHAR(200) NOT NULL,
  image_path VARCHAR(255) NOT NULL DEFAULT '',
  description TEXT NOT NULL,
  composition TEXT NOT NULL,
  price DECIMAL(12,2) NOT NULL,
  CONSTRAINT uq_product_name_mfr UNIQUE (name, manufacturer_id),
  CONSTRAINT chk_product_name CHECK (TRIM(name) <> ''),
  CONSTRAINT chk_product_price CHECK (price > 0),
  CONSTRAINT fk_product_subcategory FOREIGN KEY (subcategory_id)
    REFERENCES subcategory(subcategory_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_product_manufacturer FOREIGN KEY (manufacturer_id)
    REFERENCES manufacturer(manufacturer_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS stock_item (
  item_id INT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  size_id INT NOT NULL,
  available INT NOT NULL,
  CONSTRAINT uq_stock_product_size UNIQUE (product_id, size_id),
  CONSTRAINT chk_stock_available CHECK (available >= 0),
  CONSTRAINT fk_stock_product FOREIGN KEY (product_id)
    REFERENCES product(product_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_stock_size FOREIGN KEY (size_id)
    REFERENCES size(size_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS app_role (
  role_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  CONSTRAINT uq_app_role_name UNIQUE (name),
  CONSTRAINT chk_app_role_name CHECK (TRIM(name) <> '')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS customer (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  login VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  first_name VARCHAR(100) NOT NULL,
  patronymic VARCHAR(100) NOT NULL DEFAULT '',
  role_id INT NOT NULL,
  CONSTRAINT uq_customer_login UNIQUE (login),
  CONSTRAINT chk_customer_login CHECK (TRIM(login) <> ''),
  CONSTRAINT chk_customer_names CHECK (TRIM(last_name) <> '' AND TRIM(first_name) <> ''),
  CONSTRAINT fk_customer_role FOREIGN KEY (role_id)
    REFERENCES app_role(role_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS sales_order (
  order_id INT PRIMARY KEY,
  customer_id INT NOT NULL,
  ordered_at DATETIME NOT NULL,
  CONSTRAINT fk_order_customer FOREIGN KEY (customer_id)
    REFERENCES customer(customer_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

CREATE TABLE IF NOT EXISTS order_line (
  order_id INT NOT NULL,
  item_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (order_id, item_id),
  CONSTRAINT chk_order_line_qty CHECK (quantity > 0),
  CONSTRAINT chk_order_line_price CHECK (unit_price > 0),
  CONSTRAINT fk_line_order FOREIGN KEY (order_id)
    REFERENCES sales_order(order_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_line_item FOREIGN KEY (item_id)
    REFERENCES stock_item(item_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
