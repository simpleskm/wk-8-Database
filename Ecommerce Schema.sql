-- ecommerce_schema.sql
-- Clean, ready-to-run MySQL script for the example E-commerce Store schema
-- Target: MySQL 8+ (InnoDB). Drop/replace database if exists.

-- 1. Drop database if exists (CAREFUL: this deletes existing data)
DROP DATABASE IF EXISTS ecommerce;
CREATE DATABASE ecommerce CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ecommerce;

-- Ensure InnoDB is default engine (optional)
SET default_storage_engine = 'InnoDB';

-- 2. Tables

-- Customers
CREATE TABLE customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(255) NOT NULL UNIQUE,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  phone VARCHAR(30),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Addresses (one-to-many from customers)
CREATE TABLE addresses (
  address_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  label VARCHAR(50) DEFAULT 'home',
  street VARCHAR(255) NOT NULL,
  city VARCHAR(100) NOT NULL,
  state VARCHAR(100),
  postal_code VARCHAR(20),
  country VARCHAR(100) NOT NULL,
  is_default BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Categories
CREATE TABLE categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT
) ENGINE=InnoDB;

-- Suppliers
CREATE TABLE suppliers (
  supplier_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  contact_email VARCHAR(255),
  phone VARCHAR(30),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Products
CREATE TABLE products (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  sku VARCHAR(64) NOT NULL UNIQUE,
  name VARCHAR(200) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
  active BOOLEAN NOT NULL DEFAULT TRUE,
  supplier_id INT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Product-Categories (many-to-many)
CREATE TABLE product_categories (
  product_id INT NOT NULL,
  category_id INT NOT NULL,
  PRIMARY KEY (product_id, category_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Inventory (one-row per product)
CREATE TABLE inventory (
  product_id INT PRIMARY KEY,
  quantity INT NOT NULL DEFAULT 0 CHECK (quantity >= 0),
  last_updated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Orders
CREATE TABLE orders (
  order_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  shipping_address_id INT NOT NULL,
  billing_address_id INT,
  order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status ENUM('PENDING','PAID','PROCESSING','SHIPPED','COMPLETED','CANCELLED') NOT NULL DEFAULT 'PENDING',
  total_amount DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (shipping_address_id) REFERENCES addresses(address_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (billing_address_id) REFERENCES addresses(address_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Order Items (composite PK)
CREATE TABLE order_items (
  order_id BIGINT NOT NULL,
  product_id INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
  quantity INT NOT NULL CHECK (quantity > 0),
  PRIMARY KEY (order_id, product_id),
  FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Payments (one-to-one-ish, order_id unique)
CREATE TABLE payments (
  payment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL UNIQUE,
  payment_method ENUM('CARD','PAYPAL','BANK_TRANSFER') NOT NULL,
  amount DECIMAL(12,2) NOT NULL CHECK (amount >= 0),
  paid_at TIMESTAMP NULL,
  status ENUM('INITIATED','COMPLETED','FAILED','REFUNDED') NOT NULL DEFAULT 'INITIATED',
  FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Shipments
CREATE TABLE shipments (
  shipment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL,
  shipped_at TIMESTAMP NULL,
  carrier VARCHAR(100),
  tracking_number VARCHAR(100) UNIQUE,
  status ENUM('PREPARING','IN_TRANSIT','DELIVERED','RETURNED') DEFAULT 'PREPARING',
  FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Product Reviews
CREATE TABLE product_reviews (
  review_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  customer_id INT,
  rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  review_text TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 3. Indexes
CREATE INDEX idx_products_name ON products(name);
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_inventory_quantity ON inventory(quantity);

-- 4. Sample data (small set). Remove or edit as needed.

INSERT INTO suppliers (name, contact_email, phone)
VALUES ('Acme Tech Supplies','sales@acmetech.example','+1-555-1000'),
       ('Global Peripherals','support@gperipherals.example','+1-555-2000');

INSERT INTO categories (name, description)
VALUES ('Laptops','Portable computers'),
       ('Accessories','Computer accessories'),
       ('Tablets','Tablet devices');

INSERT INTO products (sku, name, description, price, supplier_id)
VALUES
('SKU-0001','Ultra Laptop 14','Lightweight 14 inch laptop',999.00,1),
('SKU-0002','Ergo Wireless Mouse','Ergonomic wireless mouse',25.50,2),
('SKU-0003','TabPro 10','10 inch tablet',349.99,1);

INSERT INTO product_categories (product_id, category_id)
VALUES
(1, 1),
(2, 2),
(3, 3);

INSERT INTO inventory (product_id, quantity) VALUES (1, 10), (2, 200), (3, 50);

INSERT INTO customers (email, first_name, last_name, phone)
VALUES ('john.doe@example.com','John','Doe','+1-555-0101'),
       ('jane.smith@example.com','Jane','Smith','+1-555-0202');

INSERT INTO addresses (customer_id, label, street, city, state, postal_code, country, is_default)
VALUES
(1,'home','123 Main St','Springfield','IL','62701','USA', TRUE),
(2,'home','456 Market St','Oakland','CA','94607','USA', TRUE);

-- Create a sample order (customer 1)
INSERT INTO orders (customer_id, shipping_address_id, billing_address_id, total_amount, status)
VALUES (1, 1, 1, 2024.50, 'PENDING');

-- Use LAST_INSERT_ID() to get order id if running programmatically; here we assume order_id = 1
INSERT INTO order_items (order_id, product_id, unit_price, quantity)
VALUES (1, 1, 999.00, 2), (1, 2, 25.50, 1);

INSERT INTO payments (order_id, payment_method, amount, paid_at, status)
VALUES (1,'CARD', 2023.50, CURRENT_TIMESTAMP, 'COMPLETED');

INSERT INTO shipments (order_id, shipped_at, carrier, tracking_number, status)
VALUES (1, NULL, 'FastShip', NULL, 'PREPARING');

-- 5. Example transaction: place an order (template).
-- NOTE: This block is a template — inspect and run step-by-step or in a stored procedure in production.

-- START TRANSACTION;
-- INSERT INTO orders (customer_id, shipping_address_id, billing_address_id, total_amount, status)
-- VALUES (2, 2, 2, 375.49, 'PENDING');
-- SET @order_id = LAST_INSERT_ID();
-- INSERT INTO order_items (order_id, product_id, unit_price, quantity)
-- VALUES (@order_id, 3, 349.99, 1), (@order_id, 2, 25.50, 1);
-- -- decrement inventory (ensure sufficient stock)
-- UPDATE inventory SET quantity = quantity - 1 WHERE product_id = 3 AND quantity >= 1;
-- -- check affected rows and rollback in client code if needed
-- INSERT INTO payments (order_id, payment_method, amount, paid_at, status)
-- VALUES (@order_id, 'CARD', 375.49, CURRENT_TIMESTAMP, 'COMPLETED');
-- UPDATE orders SET total_amount = 375.49, status = 'PAID' WHERE order_id = @order_id;
-- COMMIT;

-- 6. Helpful queries (examples)
-- List order with items and customer
-- SELECT o.order_id, o.order_date, o.status, c.first_name, c.last_name, a.street, oi.product_id, p.name, oi.unit_price, oi.quantity
-- FROM orders o
-- JOIN customers c ON o.customer_id = c.customer_id
-- JOIN addresses a ON o.shipping_address_id = a.address_id
-- JOIN order_items oi ON oi.order_id = o.order_id
-- JOIN products p ON p.product_id = oi.product_id
-- WHERE o.order_id = 1;

-- Top-selling products
-- SELECT p.product_id, p.name, SUM(oi.quantity) AS total_sold
-- FROM order_items oi
-- JOIN products p ON p.product_id = oi.product_id
-- GROUP BY p.product_id, p.name
-- ORDER BY total_sold DESC
-- LIMIT 10;

-- Products low in stock
-- SELECT p.product_id, p.name, i.quantity
-- FROM inventory i
-- JOIN products p ON p.product_id = i.product_id
-- WHERE i.quantity <= 5
-- ORDER BY i.quantity ASC;

-- End of script
