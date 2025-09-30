# E-commerce Store Database Schema

This project provides a **MySQL relational database schema** for an E-commerce Store. It is designed to handle customers, products, categories, orders, and payments with proper relationships and constraints.

---

## 📂 Schema Overview

The database includes the following tables:

1. **Customers** – Stores customer details.
2. **Categories** – Groups products into categories.
3. **Products** – Stores product information, linked to categories.
4. **Orders** – Stores order records, linked to customers.
5. **OrderItems** – Stores details of products within each order.
6. **Payments** – Records payment information for orders.

---

## 🔑 Key Features

- **Primary Keys (PK)** – Ensure uniqueness of rows.
- **Foreign Keys (FK)** – Maintain relationships across tables.
- **NOT NULL & UNIQUE Constraints** – Enforce data integrity.
- **Relationships:**
  - One-to-Many: Customers → Orders
  - One-to-Many: Orders → OrderItems
  - Many-to-Many: Orders ↔ Products (via OrderItems)
  - One-to-Many: Categories → Products

---

## ▶️ How to Run

1. Open your MySQL client (Workbench, CLI, or phpMyAdmin).
2. Copy and run the script from **`ecommerce_schema.sql`**.
3. Verify that the schema and tables are created:
   ```sql
   SHOW DATABASES;
   USE ecommerceDB;
   SHOW TABLES;
   ```

---

## 📊 Example Queries

- Insert a customer:
  ```sql
  INSERT INTO Customers (firstName, lastName, email, phone) 
  VALUES ('John', 'Doe', 'john.doe@example.com', '1234567890');
  ```

- Fetch all orders for a customer:
  ```sql
  SELECT o.orderID, o.orderDate, o.status, p.productName, oi.quantity
  FROM Orders o
  JOIN OrderItems oi ON o.orderID = oi.orderID
  JOIN Products p ON oi.productID = p.productID
  WHERE o.customerID = 1;
  ```

---

## 🛠️ Requirements

- MySQL 5.7+ or MySQL 8.0+
- A MySQL client (Workbench, CLI, or equivalent)

---

## 📌 Notes

- The schema can be extended with features such as shipping details, inventory management, or user authentication.
- Ensure correct indexing for large datasets to improve performance.

---

🚀 Ready to use for building an **E-commerce Store Backend**.
