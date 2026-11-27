-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 10: تصميم قواعد البيانات والـ Normalization
-- Database Design and Normalization
-- ==============================================================
-- 1NF و 2NF و 3NF بأمثلة عملية، المفاتيح والعلاقات والقيود، وأنماط تصميم بتشوفها في الشغل.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- --------------------------------------------------------------
-- 1) المشكلة: بيانات مكررة
-- --------------------------------------------------------------

-- تصميم وحش: اسم القسم متكرر في كل صف
-- emp_id | name   | dept_name
-- 1      | Ahmed  | Sales
-- 2      | Sara   | Sales
-- 3      | Omar   | IT

-- ملاحظة: لو اسم القسم اتغيّر، هتعدّل كل صف. ولو غلطت في صف واحد، البيانات بتبقى متناقضة.

-- --------------------------------------------------------------
-- 2) 1NF: قيم ذرية (خلية واحدة = قيمة واحدة)
-- --------------------------------------------------------------

-- غلط: أكتر من رقم في خلية
-- emp_id | phones
-- 1      | '0100, 0111'

-- صح: جدول منفصل
CREATE TABLE employee_phones (
  emp_id INT NOT NULL,
  phone  VARCHAR(20) NOT NULL,
  PRIMARY KEY (emp_id, phone),
  FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

-- ملاحظة: وكذلك تكرار أعمدة (phone1, phone2, phone3) مرفوض: ده مجموعة متكررة، مكانها جدول تاني.

-- --------------------------------------------------------------
-- 3) 2NF: مفيش اعتماد جزئي على المفتاح
-- --------------------------------------------------------------

-- غلط: product_name بيعتمد على product_id بس
-- order_items(order_id, product_id, product_name, quantity)

-- صح: نفصل المنتجات
CREATE TABLE products (
  product_id   INT AUTO_INCREMENT PRIMARY KEY,
  product_name VARCHAR(100) NOT NULL,
  price        DECIMAL(10,2) NOT NULL
);

CREATE TABLE order_items (
  order_id   INT NOT NULL,
  product_id INT NOT NULL,
  quantity   INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (order_id, product_id),
  FOREIGN KEY (order_id)   REFERENCES orders(order_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- ملاحظة: 2NF بتهم لما المفتاح مركّب: كل عمود لازم يعتمد على المفتاح كله، مش على جزء منه. لاحظ unit_price: بنسجل سعر البيع وقت الطلب، مش سعر المنتج الحالي.

-- --------------------------------------------------------------
-- 4) 3NF: مفيش اعتماد متعدي
-- --------------------------------------------------------------

-- غلط: dept_name بيعتمد على dept_id مش على emp_id
-- employees(emp_id, name, dept_id, dept_name)

-- صح
-- employees(emp_id, name, dept_id)
-- departments(dept_id, dept_name, city)

-- ملاحظة: 3NF: مفيش عمود غير مفتاح بيعتمد على عمود غير مفتاح. ده التصميم اللي الكورس كله مبني عليه.

-- --------------------------------------------------------------
-- 5) المفاتيح: natural و surrogate
-- --------------------------------------------------------------

-- natural key: قيمة من الواقع
-- national_id VARCHAR(14) PRIMARY KEY

-- surrogate key: رقم مولّد
-- emp_id INT AUTO_INCREMENT PRIMARY KEY

-- قيد التميز منفصل عن المفتاح
-- email VARCHAR(120) NOT NULL UNIQUE

-- ملاحظة: في أغلب الأنظمة الـ surrogate key أسهل في الربط. الـ UNIQUE بيمنع التكرار من غير ما يبقى مفتاح.

-- --------------------------------------------------------------
-- 6) العلاقات
-- --------------------------------------------------------------

-- 1:N — قسم واحد فيه موظفين كتير
-- employees.dept_id → departments.dept_id

-- M:N — طالب في كورسات كتير والكورس فيه طلاب كتير
CREATE TABLE students (
  student_id INT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL
);

CREATE TABLE courses (
  course_id INT AUTO_INCREMENT PRIMARY KEY,
  title     VARCHAR(100) NOT NULL
);

CREATE TABLE enrollments (
  student_id INT NOT NULL,
  course_id  INT NOT NULL,
  enrolled_at DATE NOT NULL,
  PRIMARY KEY (student_id, course_id),
  FOREIGN KEY (student_id) REFERENCES students(student_id),
  FOREIGN KEY (course_id)  REFERENCES courses(course_id)
);

-- 1:1 — بيانات إضافية لنفس الكيان
CREATE TABLE employee_details (
  emp_id INT PRIMARY KEY,
  address VARCHAR(200),
  FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

-- ملاحظة: علاقة M:N مبتتنفذش بجدولين، لازم جدول ربط في النص.

-- --------------------------------------------------------------
-- 7) القيود وسلامة البيانات
-- --------------------------------------------------------------

ALTER TABLE employees
  ADD COLUMN email VARCHAR(120) NULL;

ALTER TABLE employees
  ADD CONSTRAINT uq_emp_email UNIQUE (email),
  ADD CONSTRAINT chk_salary   CHECK (salary >= 0);

-- قيود على مستوى قاعدة البيانات = حماية حتى لو الكود غلط
-- NOT NULL / UNIQUE / PRIMARY KEY / FOREIGN KEY / CHECK / DEFAULT

-- ملاحظة: القيود مش رفاهية: هي آخر خط دفاع لو التطبيق فيه bug أو حد عدّل من التيرمنال.

-- --------------------------------------------------------------
-- 8) أنماط عملية
-- --------------------------------------------------------------

-- soft delete بدل الحذف النهائي
ALTER TABLE employees ADD COLUMN deleted_at DATETIME NULL;
SELECT * FROM employees WHERE deleted_at IS NULL;

-- تواريخ التتبع
-- created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
-- updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP

-- ENUM لقيم محدودة، أو جدول lookup لو القيم هتتغير
-- status ENUM('pending','paid','cancelled') NOT NULL DEFAULT 'pending'

-- ملاحظة: Denormalization (زي تكرار اسم القسم أو تخزين مجموع) مسموحة لما تكون مقصودة وبتتحسب — للتقارير السريعة، مش للبيانات الأساسية.

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * 1NF: خلية واحدة = قيمة واحدة، ومفيش مجموعات متكررة.
-- * 2NF: كل عمود يعتمد على المفتاح كله.
-- * 3NF: مفيش اعتماد بين أعمدة غير المفاتيح.
-- * القيود والعلاقات بتتحمي البيانات، والـ denormalization قرار واعي مش إهمال.

-- نهاية الدرس 10
