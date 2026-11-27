-- ==============================================================
-- كورس MySQL من الصفر للاحتراف
-- ملف التجهيز: إنشاء قاعدة البيانات company وكل جداولها
-- Setup and sample database
-- ==============================================================
--
-- نفّذ الملف ده مرة واحدة قبل أي درس:
--   mysql -u root -p < 00-setup.sql
--   أو من داخل mysql:  SOURCE 00-setup.sql;
-- ==============================================================

-- --------------------------------------------------------------
-- 1) تثبيت MySQL والدخول من التيرمنال
-- --------------------------------------------------------------

-- # Ubuntu / Debian
-- sudo apt update
-- sudo apt install mysql-server
-- sudo systemctl status mysql

-- # الدخول كـ root
-- sudo mysql
-- # أو
-- mysql -u root -p

-- ملاحظة: لو بتستخدم XAMPP أو Laragon، MySQL بيكون شغال خلاص وتقدر تدخل من phpMyAdmin أو من التيرمنال.

-- --------------------------------------------------------------
-- 2) إنشاء قاعدة البيانات واستخدامها
-- --------------------------------------------------------------

CREATE DATABASE company CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE company;
SELECT DATABASE();

-- ملاحظة: من هنا ورايح، أي أمر هتنفذه لازم تكون جوه company (أو تكتب company.اسم_الجدول).

-- --------------------------------------------------------------
-- 3) جدول الأقسام departments
-- --------------------------------------------------------------

CREATE TABLE departments (
  dept_id   INT AUTO_INCREMENT PRIMARY KEY,
  dept_name VARCHAR(50) NOT NULL,
  city      VARCHAR(50) NOT NULL
);

INSERT INTO departments (dept_name, city) VALUES
  ('IT',        'Cairo'),
  ('HR',        'Giza'),
  ('Sales',     'Alexandria'),
  ('Marketing', 'Cairo');

-- --------------------------------------------------------------
-- 4) جدول الموظفين employees
-- --------------------------------------------------------------

CREATE TABLE employees (
  emp_id     INT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  salary     DECIMAL(10,2),
  hire_date  DATE,
  dept_id    INT NULL,
  manager_id INT NULL,
  CONSTRAINT fk_emp_dept FOREIGN KEY (dept_id)
    REFERENCES departments(dept_id)
);

INSERT INTO employees (name, salary, hire_date, dept_id, manager_id) VALUES
  ('Ahmed',   15000, '2020-03-01', 1, NULL),
  ('Sara',    12000, '2021-06-15', 1, 1),
  ('Omar',     9000, '2022-01-10', 1, 1),
  ('Mona',     8000, '2019-09-20', 2, NULL),
  ('Khaled',   7000, '2023-02-05', 3, 6),
  ('Laila',   11000, '2018-11-30', 3, NULL),
  ('Youssef',  6000, '2023-07-01', NULL, 6),
  ('Nour',    10000, '2021-04-12', 2, 4);

-- ملاحظة: Youssef متعمد من غير قسم (dept_id = NULL) عشان تشوف تأثير الـ NULL في الدروس الجاية.

-- --------------------------------------------------------------
-- 5) جدول العملاء customers وجدول الطلبات orders
-- --------------------------------------------------------------

CREATE TABLE customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(100) NOT NULL,
  city        VARCHAR(50)
);

INSERT INTO customers (name, city) VALUES
  ('Hany',   'Cairo'),
  ('Dina',   'Giza'),
  ('Tarek',  'Cairo'),
  ('Rania',  'Alexandria');

CREATE TABLE orders (
  order_id    INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  order_date  DATE NOT NULL,
  amount      DECIMAL(10,2) NOT NULL,
  status      VARCHAR(20) NOT NULL DEFAULT 'pending',
  CONSTRAINT fk_order_customer FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);

INSERT INTO orders (customer_id, order_date, amount, status) VALUES
  (1, '2026-01-05',  500,  'paid'),
  (1, '2026-02-10', 1200,  'paid'),
  (2, '2026-02-15',  300,  'pending'),
  (3, '2026-03-01',  800,  'paid'),
  (3, '2026-03-20',  150,  'cancelled'),
  (3, '2026-04-02', 2000,  'paid');

-- ملاحظة: Rania (customer_id = 4) مفيش ليها طلبات خالص، وهنستخدمها في أمثلة LEFT JOIN و anti-join.

-- --------------------------------------------------------------
-- 6) التأكد إن كل حاجة تمام
-- --------------------------------------------------------------

SELECT COUNT(*) AS departments FROM departments;  -- 4
SELECT COUNT(*) AS employees   FROM employees;    -- 8
SELECT COUNT(*) AS customers   FROM customers;    -- 4
SELECT COUNT(*) AS orders      FROM orders;       -- 6

-- --------------------------------------------------------------
-- 7) أوامر مفيدة هتحتاجها طول الوقت
-- --------------------------------------------------------------

SHOW DATABASES;              -- قائمة قواعد البيانات
SHOW TABLES;                 -- جداول قاعدة البيانات الحالية
DESCRIBE employees;          -- أعمدة الجدول وأنواعها
SHOW CREATE TABLE orders;    -- الـ DDL الكامل للجدول
SELECT VERSION();            -- إصدار MySQL
-- \s                           -- معلومات الاتصال (جوه الـ mysql client)
-- EXIT;                        -- خروج

-- ملاحظة: أوامر زي SHOW و DESCRIBE بتتكتب من غير فاصلة منقوطة في بعض العملاء، لكن الأفضل تحطها عادي.

-- نهاية الدرس 00
