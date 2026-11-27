-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — ملف التمارين
-- Practice exercises with solutions
-- ==============================================================
-- 22 تمرين على كل أجزاء الكورس. جرّب تحل التمرين الأول بنفسك،
-- وبعدين نفّذ الحل اللي تحته عشان تتأكد من النتيجة.
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- تجهيز: جدولين مستخدمين في التمارين (لو مش موجودين)
CREATE TABLE IF NOT EXISTS monthly_sales (
  month DATE PRIMARY KEY,
  sales DECIMAL(10,2) NOT NULL
);

INSERT INTO monthly_sales (month, sales) VALUES
  ('2026-01-01', 10000), ('2026-02-01', 12000), ('2026-03-01',  9000),
  ('2026-04-01', 15000), ('2026-05-01', 11000), ('2026-06-01', 18000)
ON DUPLICATE KEY UPDATE sales = VALUES(sales);

CREATE TABLE IF NOT EXISTS accounts (
  id      INT PRIMARY KEY,
  owner   VARCHAR(100) NOT NULL,
  balance DECIMAL(12,2) NOT NULL
);

INSERT INTO accounts (id, owner, balance) VALUES
  (1, 'Ahmed', 1000), (2, 'Sara', 500)
ON DUPLICATE KEY UPDATE balance = VALUES(balance);

-- --------------------------------------------------------------
-- تمرين 1: هات كل الموظفين مرتبين من الأعلى للأقل في المرتب، وأعلى 3 بس
-- --------------------------------------------------------------

-- الحل:
SELECT name, salary
FROM employees
ORDER BY salary DESC
LIMIT 3;

-- --------------------------------------------------------------
-- تمرين 2: هات الموظفين اللي اتشغلوا بعد 2021-01-01 ومرتبهم أكتر من 8000
-- --------------------------------------------------------------

-- الحل:
SELECT name, hire_date, salary
FROM employees
WHERE hire_date > '2021-01-01'
  AND salary > 8000;

-- --------------------------------------------------------------
-- تمرين 3: هات عدد الموظفين ومتوسط المرتب لكل قسم، مرتبين بالمتوسط تنازليًا
-- --------------------------------------------------------------

-- الحل:
SELECT dept_id,
       COUNT(*)    AS employees,
       ROUND(AVG(salary)) AS avg_salary
FROM employees
GROUP BY dept_id
ORDER BY avg_salary DESC;

-- --------------------------------------------------------------
-- تمرين 4: هات الأقسام اللي فيها أكتر من موظفين، ومعاهم اسم القسم
-- --------------------------------------------------------------

-- الحل:
SELECT d.dept_name, COUNT(e.emp_id) AS employees
FROM departments d
JOIN employees e ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name
HAVING COUNT(e.emp_id) > 1;

-- --------------------------------------------------------------
-- تمرين 5: هات كل الأقسام حتى اللي مفيهاش موظفين
-- --------------------------------------------------------------

-- الحل:
SELECT d.dept_name, COUNT(e.emp_id) AS employees
FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name;

-- --------------------------------------------------------------
-- تمرين 6: هات العملاء اللي ماعملوش ولا طلب
-- --------------------------------------------------------------

-- الحل:
SELECT c.name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- --------------------------------------------------------------
-- تمرين 7: هات اسم كل موظف واسم مديره (لو ليه مدير)
-- --------------------------------------------------------------

-- الحل:
SELECT e.name AS employee, m.name AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- --------------------------------------------------------------
-- تمرين 8: هات الموظفين اللي مرتبهم أعلى من متوسط كل الشركة
-- --------------------------------------------------------------

-- الحل:
SELECT name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- --------------------------------------------------------------
-- تمرين 9: هات أعلى مرتب في كل قسم مع اسم صاحبه
-- --------------------------------------------------------------

-- الحل:
SELECT e.name, e.dept_id, e.salary
FROM employees e
WHERE e.salary = (
  SELECT MAX(salary) FROM employees x WHERE x.dept_id = e.dept_id
);

-- --------------------------------------------------------------
-- تمرين 10: هات إجمالي مبيعات كل عميل (بما فيهم اللي ماعملش طلبات)
-- --------------------------------------------------------------

-- الحل:
SELECT c.name,
       COUNT(o.order_id)        AS orders_count,
       IFNULL(SUM(o.amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_spent DESC;

-- --------------------------------------------------------------
-- تمرين 11: هات الشهور اللي مبيعاتها أعلى من الشهر اللي قبله
-- --------------------------------------------------------------

-- الحل:
SELECT month, sales, prev_sales
FROM (
  SELECT month, sales,
         LAG(sales) OVER (ORDER BY month) AS prev_sales
  FROM monthly_sales
) t
WHERE sales > prev_sales;

-- --------------------------------------------------------------
-- تمرين 12: هات أعلى موظفين اتنين في كل قسم (Top 2 per department)
-- --------------------------------------------------------------

-- الحل:
WITH ranked AS (
  SELECT name, dept_id, salary,
         ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rn
  FROM employees
  WHERE dept_id IS NOT NULL
)
SELECT name, dept_id, salary
FROM ranked
WHERE rn <= 2
ORDER BY dept_id, rn;

-- --------------------------------------------------------------
-- تمرين 13: هات متوسط المرتب لكل قسم كنسبة من متوسط الشركة
-- --------------------------------------------------------------

-- الحل:
SELECT dept_id,
       ROUND(AVG(salary)) AS dept_avg,
       ROUND((SELECT AVG(salary) FROM employees)) AS company_avg,
       ROUND(AVG(salary) / (SELECT AVG(salary) FROM employees) * 100, 1) AS pct
FROM employees
GROUP BY dept_id;

-- --------------------------------------------------------------
-- تمرين 14: هات أكتر 3 عملاء صرفوا فلوس (بالاسم والمجموع)
-- --------------------------------------------------------------

-- الحل:
SELECT c.name, SUM(o.amount) AS total_spent
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_spent DESC
LIMIT 3;

-- --------------------------------------------------------------
-- تمرين 15: هات عدد الطلبات لكل شهر في 2026
-- --------------------------------------------------------------

-- الحل:
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
       COUNT(*)    AS orders,
       SUM(amount) AS total
FROM orders
GROUP BY month
ORDER BY month;

-- --------------------------------------------------------------
-- تمرين 16: هات الموظفين اللي ماعندهمش قسم مسجل (NULL)
-- --------------------------------------------------------------

-- الحل:
SELECT name, dept_id
FROM employees
WHERE dept_id IS NULL;

-- --------------------------------------------------------------
-- تمرين 17: أضف موظف جديد بقسم HR ومرتب 9500، وبعدين اتأكد إنه اتضاف
-- --------------------------------------------------------------

-- الحل:
INSERT INTO employees (name, salary, hire_date, dept_id)
VALUES ('Hala', 9500, CURDATE(), 2);

SELECT emp_id, name, salary, dept_id
FROM employees
WHERE name = 'Hala';

-- --------------------------------------------------------------
-- تمرين 18: زوّد مرتبات قسم IT بنسبة 10% واتأكد من النتيجة
-- --------------------------------------------------------------

-- الحل:
UPDATE employees
SET salary = salary * 1.10
WHERE dept_id = 1;

SELECT name, salary FROM employees WHERE dept_id = 1;

-- --------------------------------------------------------------
-- تمرين 19: اعمل view اسمه v_customer_totals فيه كل عميل ومجموع طلباته
-- --------------------------------------------------------------

-- الحل:
CREATE OR REPLACE VIEW v_customer_totals AS
SELECT c.customer_id, c.name,
       COUNT(o.order_id)        AS orders_count,
       IFNULL(SUM(o.amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.name;

SELECT * FROM v_customer_totals ORDER BY total_spent DESC;

-- --------------------------------------------------------------
-- تمرين 20: اعمل index على orders(order_date) وشوف الخطة قبل وبعد
-- --------------------------------------------------------------

-- الحل:
EXPLAIN SELECT * FROM orders WHERE order_date >= '2026-02-01';

CREATE INDEX idx_orders_date ON orders (order_date);

EXPLAIN SELECT * FROM orders WHERE order_date >= '2026-02-01';

-- --------------------------------------------------------------
-- تمرين 21: هات الأقسام اللي متوسط مرتبها أعلى من متوسط الشركة
-- --------------------------------------------------------------

-- الحل:
SELECT dept_id, ROUND(AVG(salary)) AS avg_salary
FROM employees
GROUP BY dept_id
HAVING AVG(salary) > (SELECT AVG(salary) FROM employees);

-- --------------------------------------------------------------
-- تمرين 22: عملية تحويل فلوس بين حسابين بشكل آمن (transaction + قفل)
-- --------------------------------------------------------------

-- الحل:
START TRANSACTION;

SELECT balance FROM accounts WHERE id = 1 FOR UPDATE;
SELECT balance FROM accounts WHERE id = 2 FOR UPDATE;

UPDATE accounts SET balance = balance - 200 WHERE id = 1 AND balance >= 200;
UPDATE accounts SET balance = balance + 200 WHERE id = 2;

COMMIT;

-- نهاية التمارين
