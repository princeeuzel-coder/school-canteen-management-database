-- ============================================================
-- SCHOOL CANTEEN MANAGEMENT DATABASE
-- Database: school_canteen_db
-- MySQL / MariaDB compatible (XAMPP phpMyAdmin)
-- Contains 15 tables and sample data for 43 students.
-- ============================================================

CREATE DATABASE IF NOT EXISTS school_canteen_db
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE school_canteen_db;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS order_discounts;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS stock_movements;
DROP TABLE IF EXISTS inventory;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS discounts;
DROP TABLE IF EXISTS payment_methods;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS suppliers;
DROP TABLE IF EXISTS staff;
DROP TABLE IF EXISTS departments;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. DEPARTMENTS
CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(50) NOT NULL,
    year_level TINYINT UNSIGNED NOT NULL,
    section VARCHAR(20) NOT NULL UNIQUE,
    adviser VARCHAR(100),
    created_at DATE NOT NULL DEFAULT (CURRENT_DATE)
) ENGINE=InnoDB;

-- 2. STUDENTS
CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    department_id INT NOT NULL,
    student_number VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    gender ENUM('Male','Female') NOT NULL,
    status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
    created_at DATE NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT fk_students_department
        FOREIGN KEY (department_id) REFERENCES departments(department_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 3. STAFF
CREATE TABLE staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    position VARCHAR(50) NOT NULL,
    contact_number VARCHAR(20),
    status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB;

-- 4. SUPPLIERS
CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_person VARCHAR(100),
    contact_number VARCHAR(20),
    address VARCHAR(150),
    status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB;

-- 5. CATEGORIES
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(150),
    status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
    created_at DATE NOT NULL DEFAULT (CURRENT_DATE)
) ENGINE=InnoDB;

-- 6. PRODUCTS
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    unit VARCHAR(20) NOT NULL DEFAULT 'piece',
    status ENUM('Available','Unavailable') NOT NULL DEFAULT 'Available',
    CONSTRAINT fk_products_category
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_products_supplier
        FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 7. INVENTORY (one stock record per product)
CREATE TABLE inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL UNIQUE,
    quantity INT NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    reorder_level INT NOT NULL DEFAULT 10 CHECK (reorder_level >= 0),
    last_updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_inventory_product
        FOREIGN KEY (product_id) REFERENCES products(product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 8. STOCK MOVEMENTS (IN/OUT stock history)
CREATE TABLE stock_movements (
    movement_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    staff_id INT NOT NULL,
    movement_type ENUM('IN','OUT') NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    remarks VARCHAR(150),
    movement_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_movements_product
        FOREIGN KEY (product_id) REFERENCES products(product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_movements_staff
        FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 9. CUSTOMERS (student customers or walk-in)
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT UNIQUE NULL,
    customer_type ENUM('Student','Staff','Walk-in') NOT NULL DEFAULT 'Student',
    customer_name VARCHAR(100) NOT NULL,
    contact_number VARCHAR(20),
    registered_at DATE NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT fk_customers_student
        FOREIGN KEY (student_id) REFERENCES students(student_id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- 10. ORDERS
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    staff_id INT NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
    order_status ENUM('Pending','Completed','Cancelled') NOT NULL DEFAULT 'Completed',
    remarks VARCHAR(150),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_orders_staff
        FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 11. ORDER ITEMS
CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    subtotal DECIMAL(10,2) NOT NULL CHECK (subtotal >= 0),
    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_order_items_product
        FOREIGN KEY (product_id) REFERENCES products(product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 12. PAYMENT METHODS (create before payments)
CREATE TABLE payment_methods (
    payment_method_id INT AUTO_INCREMENT PRIMARY KEY,
    method_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(100),
    status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
    created_at DATE NOT NULL DEFAULT (CURRENT_DATE)
) ENGINE=InnoDB;

-- 13. PAYMENTS
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_method_id INT NOT NULL,
    amount_paid DECIMAL(10,2) NOT NULL CHECK (amount_paid >= 0),
    payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_status ENUM('Pending','Paid','Refunded') NOT NULL DEFAULT 'Paid',
    reference_number VARCHAR(50),
    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_payments_method
        FOREIGN KEY (payment_method_id) REFERENCES payment_methods(payment_method_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 14. DISCOUNTS
CREATE TABLE discounts (
    discount_id INT AUTO_INCREMENT PRIMARY KEY,
    discount_name VARCHAR(100) NOT NULL,
    discount_type ENUM('Percentage','Fixed') NOT NULL,
    discount_value DECIMAL(10,2) NOT NULL CHECK (discount_value >= 0),
    start_date DATE,
    end_date DATE,
    status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB;

-- 15. ORDER DISCOUNTS
CREATE TABLE order_discounts (
    order_discount_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    discount_id INT NOT NULL,
    discount_amount DECIMAL(10,2) NOT NULL CHECK (discount_amount >= 0),
    applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_order_discounts_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_order_discounts_discount
        FOREIGN KEY (discount_id) REFERENCES discounts(discount_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================
-- SAMPLE DATA
-- ============================================================

-- Departments / sections
INSERT INTO departments (department_name, year_level, section, adviser) VALUES
('DIT',1,'DIT 1','Adviser - DIT 1'),
('DIT',2,'DIT 2','Adviser - DIT 2'),
('DIT',3,'DIT 3','Adviser - DIT 3'),
('BSIS',1,'BSIS 1','Adviser - BSIS 1'),
('BSIS',2,'BSIS 2','Adviser - BSIS 2'),
('BSIS',3,'BSIS 3','Adviser - BSIS 3'),
('BSIS',4,'BSIS 4','Adviser - BSIS 4');

-- All 43 students (names kept as supplied; first/last name fields)
INSERT INTO students (department_id, student_number, first_name, last_name, gender) VALUES
-- DIT 1
(1,'DIT1-001','Stefen Quio A.','Abuyabor','Male'),
(1,'DIT1-002','Jeff Ryan','Amora','Male'),
(1,'DIT1-003','Darel','Bagtong','Male'),
(1,'DIT1-004','Mark Jepfil R.','Bagtong','Male'),
(1,'DIT1-005','Jassen Monique Y.','Anor-os','Female'),
(1,'DIT1-006','Shellia Mae','Auxtero','Female'),
-- DIT 2
(2,'DIT2-001','Jhon Jason P.','Balondo','Male'),
(2,'DIT2-002','San Rexel A.','Bellones','Male'),
(2,'DIT2-003','Denver','Borja','Male'),
(2,'DIT2-004','Reymark V.','Burburan','Male'),
(2,'DIT2-005','Phea Jean A.','Auza','Female'),
(2,'DIT2-006','Saralyn','Capus','Female'),
-- DIT 3
(3,'DIT3-001','Julius','Butal','Male'),
(3,'DIT3-002','Vernie','Cajes','Male'),
(3,'DIT3-003','Mc Laren','Crescencio','Male'),
(3,'DIT3-004','Joric','Dabasol','Male'),
(3,'DIT3-005','Christine Joy','Casqueijo','Female'),
(3,'DIT3-006','Shiela Mae','Coquilla','Female'),
-- BSIS 1
(4,'BSIS1-001','Prince Euzel','Dairacoa','Male'),
(4,'BSIS1-002','Rocky','Estoce','Male'),
(4,'BSIS1-003','Cyrus Jake','Falar','Male'),
(4,'BSIS1-004','Lourbel Marcos','Fiel','Male'),
(4,'BSIS1-005','Stephanie','Cuerbo','Female'),
(4,'BSIS1-006','Christy P.','Espina','Female'),
-- BSIS 2
(5,'BSIS2-001','Kenneth','Garcia','Male'),
(5,'BSIS2-002','Angelo','Gurrea','Male'),
(5,'BSIS2-003','Romeo Alcher','Gurrea','Male'),
(5,'BSIS2-004','Marcenjay','Hagiara','Male'),
(5,'BSIS2-005','Ana Jessa','Laroga','Female'),
(5,'BSIS2-006','Jeraldine','Mondaga','Female'),
-- BSIS 3
(6,'BSIS3-001','Aj Rienze L.','Josol','Male'),
(6,'BSIS3-002','Lyndon Clarence S.','Lawagon','Male'),
(6,'BSIS3-003','Juzen','Macalandag','Male'),
(6,'BSIS3-004','Hyacinth','Mesina','Male'),
(6,'BSIS3-005','Kate Lorene','Obēña','Female'),
(6,'BSIS3-006','Julian Joy','Padla','Female'),
-- BSIS 4
(7,'BSIS4-001','Niño Jay','Pangandoyon','Male'),
(7,'BSIS4-002','Phasell','Rivera','Male'),
(7,'BSIS4-003','Christian Jay','Rosales','Male'),
(7,'BSIS4-004','George Jr. Y.','Torcino','Male'),
(7,'BSIS4-005','Ryzeline','Petalcorin','Female'),
(7,'BSIS4-006','Janna','Sevilleta','Female'),
(7,'BSIS4-007','Mel Danica A.','Toretta','Female');

-- Staff
INSERT INTO staff (first_name,last_name,position,contact_number) VALUES
('Maria','Santos','Cashier','09170000001'),
('Juan','Reyes','Cook','09170000002'),
('Ana','Garcia','Manager','09170000003'),
('Pedro','Cruz','Inventory Clerk','09170000004'),
('Linda','Flores','Cashier','09170000005');

-- Suppliers
INSERT INTO suppliers (supplier_name,contact_person,contact_number,address) VALUES
('Bohol Food Supply','Ramon Flores','09170000011','Tagbilaran City, Bohol'),
('Fresh Market Supplier','Ana Lim','09170000012','Bohol'),
('Beverage Distributor','Carlo Reyes','09170000013','Tagbilaran City, Bohol'),
('Bakery Supplier','Maria Cruz','09170000014','Bohol'),
('Grocery Wholesale','Pedro Santos','09170000015','Tagbilaran City, Bohol');

-- Categories
INSERT INTO categories (category_name,description) VALUES
('Meals','Rice meals and viands'),
('Snacks','Light food and snacks'),
('Drinks','Beverages'),
('Desserts','Sweet foods'),
('Bread','Bakery products');

-- Products
INSERT INTO products (category_id,supplier_id,product_name,price,unit,status) VALUES
(1,1,'Chicken Rice',55.00,'plate','Available'),
(1,1,'Pork Adobo Rice',60.00,'plate','Available'),
(2,2,'Siomai',25.00,'piece','Available'),
(3,3,'Bottled Water',15.00,'bottle','Available'),
(3,3,'Iced Tea',20.00,'cup','Available'),
(4,2,'Banana',12.00,'piece','Available');

-- Inventory counts are starting stock BEFORE sample orders below
INSERT INTO inventory (product_id,quantity,reorder_level) VALUES
(1,30,10),
(2,25,10),
(3,100,20),
(4,50,15),
(5,40,10),
(6,35,10);

-- Initial stock receipt movements
INSERT INTO stock_movements (product_id,staff_id,movement_type,quantity,remarks) VALUES
(1,4,'IN',30,'Initial stock / morning preparation'),
(2,4,'IN',25,'Initial stock / morning preparation'),
(3,4,'IN',100,'Supplier delivery'),
(4,4,'IN',50,'New stock delivery'),
(5,4,'IN',40,'New stock delivery'),
(6,4,'IN',35,'New stock delivery');

-- Customers; student IDs correspond to insertion order above
INSERT INTO customers (student_id,customer_type,customer_name,contact_number) VALUES
(1,'Student','Stefen Quio A. Abuyabor',NULL),
(2,'Student','Jeff Ryan Amora',NULL),
(3,'Student','Darel Bagtong',NULL),
(5,'Student','Jassen Monique Y. Anor-os',NULL),
(29,'Student','Ana Jessa Laroga',NULL),
(NULL,'Walk-in','Walk-in Customer',NULL);

-- Payment methods (before payment records)
INSERT INTO payment_methods (method_name,description) VALUES
('Cash','Cash payment'),
('GCash','E-wallet payment'),
('Maya','E-wallet payment'),
('Student Wallet','Prepaid canteen wallet'),
('Bank Transfer','Electronic bank transfer');

-- Discounts
INSERT INTO discounts (discount_name,discount_type,discount_value,start_date,end_date,status) VALUES
('Student Discount','Percentage',5.00,'2026-11-01','2026-12-31','Active'),
('Meal Promo','Fixed',5.00,'2026-11-01','2026-12-31','Active'),
('Buy 5 Get 1','Fixed',10.00,'2026-11-01','2026-12-31','Active'),
('Opening Promo','Percentage',10.00,'2026-11-01','2026-11-30','Active'),
('Afternoon Promo','Fixed',3.00,'2026-11-01','2026-12-31','Active');

-- Orders: total_amount is NET amount after the discount (where applicable)
INSERT INTO orders (customer_id,staff_id,order_date,total_amount,order_status,remarks) VALUES
(1,1,'2026-11-23 07:30:00',66.50,'Completed','Breakfast; gross 70.00 less 3.50 discount'),
(2,1,'2026-11-23 07:45:00',52.25,'Completed','Breakfast; gross 55.00 less 2.75 discount'),
(3,5,'2026-11-23 08:00:00',35.00,'Completed','Snack; gross 40.00 less 5.00 discount'),
(4,5,'2026-11-23 08:15:00',34.00,'Completed','Snack; gross 37.00 less 3.00 discount'),
(5,1,'2026-11-23 08:30:00',57.00,'Completed','Lunch; gross 60.00 less 3.00 discount'),
(6,5,'2026-11-23 08:45:00',35.00,'Completed','Walk-in order');

-- Order items: subtotal is the item gross before order discount
INSERT INTO order_items (order_id,product_id,quantity,unit_price,subtotal) VALUES
(1,1,1,55.00,55.00),
(1,4,1,15.00,15.00),
(2,1,1,55.00,55.00),
(3,3,1,25.00,25.00),
(3,4,1,15.00,15.00),
(4,3,1,25.00,25.00),
(4,6,1,12.00,12.00),
(5,2,1,60.00,60.00),
(6,4,1,15.00,15.00),
(6,5,1,20.00,20.00);

-- Payments match order totals after discounts
INSERT INTO payments (order_id,payment_method_id,amount_paid,payment_status,reference_number) VALUES
(1,1,66.50,'Paid','CASH-0001'),
(2,1,52.25,'Paid','CASH-0002'),
(3,1,35.00,'Paid','CASH-0003'),
(4,1,34.00,'Paid','CASH-0004'),
(5,1,57.00,'Paid','CASH-0005'),
(6,1,35.00,'Paid','CASH-0006');

-- Discounts attached to sample orders
INSERT INTO order_discounts (order_id,discount_id,discount_amount) VALUES
(1,1,3.50),
(2,1,2.75),
(3,2,5.00),
(4,5,3.00),
(5,1,3.00);

-- Update stock to reflect the sample completed sales above.
-- These OUT movements are sample sales deductions (no automatic trigger is used).
UPDATE inventory SET quantity = quantity - 2 WHERE product_id = 1; -- Chicken Rice
UPDATE inventory SET quantity = quantity - 2 WHERE product_id = 3; -- Siomai
UPDATE inventory SET quantity = quantity - 3 WHERE product_id = 4; -- Bottled Water
UPDATE inventory SET quantity = quantity - 1 WHERE product_id = 5; -- Iced Tea
UPDATE inventory SET quantity = quantity - 1 WHERE product_id = 6; -- Banana

INSERT INTO stock_movements (product_id,staff_id,movement_type,quantity,remarks) VALUES
(1,4,'OUT',2,'Sample sales: chicken rice'),
(3,4,'OUT',2,'Sample sales: siomai'),
(4,4,'OUT',3,'Sample sales: bottled water'),
(5,4,'OUT',1,'Sample sales: iced tea'),
(6,4,'OUT',1,'Sample sales: banana');

-- ============================================================
-- CHECK QUERIES (run these after import)
-- ============================================================

-- Verify all 15 tables:
SHOW TABLES;

-- Verify student count (expected: 43):
SELECT COUNT(*) AS total_students FROM students;

-- Count students per section:
SELECT d.section, COUNT(s.student_id) AS student_count
FROM departments d
LEFT JOIN students s ON s.department_id = d.department_id
GROUP BY d.department_id, d.section
ORDER BY d.department_id;

-- Product stock:
SELECT p.product_name, p.price, i.quantity, i.reorder_level
FROM products p
JOIN inventory i ON i.product_id = p.product_id
ORDER BY p.product_id;

-- Sample sales total (expected: 279.75):
SELECT SUM(amount_paid) AS total_paid_sales
FROM payments
WHERE payment_status = 'Paid';

-- Low stock products:
SELECT p.product_name, i.quantity, i.reorder_level
FROM products p
JOIN inventory i ON i.product_id = p.product_id
WHERE i.quantity <= i.reorder_level;

-- Student purchase history:
SELECT c.customer_name, o.order_date, p.product_name,
       oi.quantity, oi.subtotal, o.total_amount
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
ORDER BY o.order_date DESC, o.order_id;

-- Daily sales summary:
SELECT DATE(order_date) AS sales_date,
       COUNT(*) AS completed_orders,
       SUM(total_amount) AS sales_total
FROM orders
WHERE order_status = 'Completed'
GROUP BY DATE(order_date)
ORDER BY sales_date;
