-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 14: مشروع كامل: من التصميم للتقرير
-- Full Practical Project
-- ==============================================================
-- نبني من الصفر: تصميم، schema، بيانات، أربع استعلامات حقيقية، وتقرير نهائي بـ view.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- --------------------------------------------------------------
-- 1) التصميم: الكيانات والعلاقات
-- --------------------------------------------------------------

-- departments(dept_id PK, dept_name, city)        1 ───< N employees
-- employees(emp_id PK, name, salary, dept_id FK)  1 ───< N orders
-- customers(customer_id PK, name, city)
-- orders(order_id PK, customer_id FK, order_date, amount, status)

-- ملاحظة: قبل ما تكتب SQL: ارسم الكيانات، حدد المفاتيح، وحدد نوع كل علاقة. ده بيوفر ساعات تصليح بعدين.

-- --------------------------------------------------------------
-- 2) من التصميم لـ schema
-- --------------------------------------------------------------

CREATE TABLE IF NOT EXISTS departments (
  dept_id   INT AUTO_INCREMENT PRIMARY KEY,
  dept_name VARCHAR(50) NOT NULL,
  city      VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS employees (
  emp_id  INT AUTO_INCREMENT PRIMARY KEY,
  name    VARCHAR(100) NOT NULL,
  salary  DECIMAL(10,2),
  dept_id INT NULL,
  CONSTRAINT fk_emp_dept FOREIGN KEY (dept_id)
    REFERENCES departments(dept_id)
);

CREATE TABLE IF NOT EXISTS customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(100) NOT NULL,
  city        VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS orders (
  order_id    INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  order_date  DATE NOT NULL,
  amount      DECIMAL(10,2) NOT NULL,
  status      VARCHAR(20) NOT NULL DEFAULT 'pending',
  CONSTRAINT fk_order_customer FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);

-- ملاحظة: نفس الـ schema اللي في قسم التجهيز في أول الملف.

-- --------------------------------------------------------------
-- 3) الداتا والتأكد منها
-- --------------------------------------------------------------

INSERT IGNORE INTO departments (dept_name, city) VALUES
  ('IT','Cairo'), ('HR','Giza'), ('Sales','Alexandria'), ('Marketing','Cairo');

INSERT IGNORE INTO employees (name, salary, dept_id) VALUES
  ('Ahmed',15000,1), ('Sara',12000,1), ('Omar',9000,1),
  ('Mona',8000,2), ('Khaled',7000,3), ('Laila',11000,3),
  ('Youssef',6000,NULL), ('Nour',10000,2);

SELECT d.dept_name, COUNT(e.emp_id) AS employees
FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name;

-- ملاحظة: LEFT JOIN عشان قسم Marketing يظهر بصفر موظفين. لو استخدمت INNER هيختفي.

-- --------------------------------------------------------------
-- 4) استعلام 1: أعلى مرتب في كل قسم
-- --------------------------------------------------------------

SELECT dept_id, MAX(salary) AS top_salary
FROM employees
GROUP BY dept_id;

-- ملاحظة: ملاحظة: الاستعلام ده بيجيب الرقم، مش اسم صاحب الرقم. عشان تجيب الاسم استخدم ROW_NUMBER أو correlated subquery.

-- --------------------------------------------------------------
-- 5) استعلام 2: متوسط المرتبات مرتب
-- --------------------------------------------------------------

SELECT dept_id,
       ROUND(AVG(salary)) AS avg_salary
FROM employees
GROUP BY dept_id
ORDER BY avg_salary DESC;

-- ملاحظة: dept1 = 12000، dept2 = 9000، dept3 = 9000، والمجموعة NULL = 6000.

-- --------------------------------------------------------------
-- 6) استعلام 3: كل عميل وطلباته
-- --------------------------------------------------------------

SELECT c.name,
       COUNT(o.order_id)        AS orders_count,
       IFNULL(SUM(o.amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_spent DESC;

-- ملاحظة: النتيجة: Tarek 3 طلبات / 2950، Hany 2 / 1700، Dina 1 / 300، Rania 0 / 0.

-- --------------------------------------------------------------
-- 7) استعلام 4: أعلى من متوسط قسمه
-- --------------------------------------------------------------

SELECT name, dept_id, salary, dept_avg
FROM (
  SELECT name, dept_id, salary,
         AVG(salary) OVER (PARTITION BY dept_id) AS dept_avg
  FROM employees
  WHERE dept_id IS NOT NULL
) t
WHERE salary > dept_avg;

-- ملاحظة: النتيجة: Ahmed و Nour و Laila. لو استخدمت JOIN على subquery بتجميع، نفس النتيجة بقراءة أوضح.

-- --------------------------------------------------------------
-- 8) التقرير النهائي: view
-- --------------------------------------------------------------

CREATE VIEW v_dept_report AS
SELECT d.dept_name,
       COUNT(e.emp_id)      AS employees,
       MAX(e.salary)        AS top_salary,
       ROUND(AVG(e.salary)) AS avg_salary,
       SUM(e.salary)        AS total_salary
FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name;

SELECT * FROM v_dept_report ORDER BY avg_salary DESC;

-- --------------------------------------------------------------
-- 9) التسليم: تشيك ليست
-- --------------------------------------------------------------

EXPLAIN SELECT * FROM v_dept_report;           -- الخطة معقولة؟
SHOW CREATE TABLE employees;                   -- القيود موجودة؟
SELECT COUNT(*) FROM employees WHERE dept_id NOT IN
  (SELECT dept_id FROM departments);           -- بيانات يتيمة؟

-- أداء: index على أعمدة الفلترة والربط
CREATE INDEX idx_emp_dept ON employees (dept_id, salary);

-- ملاحظة: أي مشروع: اختبر الأرقام، شوف الخطة، وتأكد إن مفيش بيانات يتيمة. وبعدها احفظ الأكواد في git.

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * ابدأ بالتصميم والقيود قبل البيانات.
-- * LEFT JOIN عشان الكيانات اللي مفيش لها أبناء تظهر.
-- * استعلامات التقرير: تجميع + ترتيب + view.
-- * التسليم محتاج EXPLAIN وتشيك على البيانات اليتيمة.

-- نهاية الدرس 14
