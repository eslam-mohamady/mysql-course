-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 06: DML و DDL: تعديل البيانات وهيكل الجداول
-- DML and DDL
-- ==============================================================
-- INSERT و UPDATE و DELETE، وبعدها CREATE و ALTER و DROP، والقيود وأنواع البيانات.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
--
-- ملاحظة أمان: الدرس ده بيشرح أوامر الحذف والإسقاط (DELETE / TRUNCATE / DROP).
-- عشان الداتا الأصلية بتاعة جدول orders محتاجاها دروس جاية (10 و 14 و 15 و 16
-- والتمارين)، كل التجارب الخطيرة هنا بتتعمل على نسخة تجريبية اسمها orders_demo،
-- مش على الجدول الأصلي. جدول orders بيفضل زي ما هو.
-- ==============================================================

-- --------------------------------------------------------------
-- 1) الفرق بين DML و DDL
-- --------------------------------------------------------------

-- DML: بيانات جوه الجدول (INSERT / UPDATE / DELETE)
-- DDL: هيكل الجدول نفسه (CREATE / ALTER / DROP)

-- ملاحظة: الـ DML ممكن تتراجع عنه بـ ROLLBACK لو جوه transaction. الـ DDL في MySQL بيعمل commit ضمني، يعني مفيش رجوع.

-- --------------------------------------------------------------
-- 2) INSERT: إضافة صف
-- --------------------------------------------------------------

INSERT INTO employees (name, salary, hire_date, dept_id)
VALUES ('Hala', 9500, '2026-05-01', 2);

-- ملاحظة: حدد الأعمدة دايمًا؛ لو الجدول اتغيّر بعد كده الكود مش هيبوظ.

-- --------------------------------------------------------------
-- 3) INSERT متعدد و INSERT ... SELECT
-- --------------------------------------------------------------

INSERT INTO employees (name, salary, dept_id) VALUES
  ('Adel',  7200, 3),
  ('Nada',  8800, 2);

-- الأول نعمل جدول الأرشيف (لازم الجدول يكون موجود قبل ما ندخّل فيه):
CREATE TABLE employees_archive (
  emp_id INT PRIMARY KEY,
  name   VARCHAR(100) NOT NULL,
  salary DECIMAL(10,2)
);

INSERT INTO employees_archive (emp_id, name, salary)
SELECT emp_id, name, salary
FROM employees
WHERE dept_id = 3;

-- ملاحظة: الإدخال المتعدد أسرع من أمر لكل صف. INSERT ... SELECT بياخد نتيجة استعلام جاهزة.
-- ملاحظة: لو نفّذت INSERT ... SELECT قبل CREATE TABLE هيطلع Error 1146: Table doesn't exist.

-- --------------------------------------------------------------
-- 4) UPDATE: أخطر أمر
-- --------------------------------------------------------------

-- غلط: من غير WHERE = كل الصفوف
UPDATE employees SET salary = salary * 1.1;

-- صح: حدد الصفوف
UPDATE employees
SET salary = salary * 1.1
WHERE dept_id = 1;

-- شوف الأول وبعدين عدّل
SELECT * FROM employees WHERE dept_id = 1;

-- ملاحظة: قبل أي UPDATE أو DELETE نفّذ SELECT بنفس شرط WHERE، واتأكد من عدد الصفوف. لو العميل مفعّل Safe Updates هيرفض UPDATE من غير WHERE.

-- --------------------------------------------------------------
-- 5) DELETE و TRUNCATE و DROP (على نسخة تجريبية)
-- --------------------------------------------------------------

-- نعمل نسخة تجريبية من orders عشان نجرب عليها براحتنا.
-- CREATE TABLE ... AS SELECT بينسخ البيانات بس، من غير القيود والفهارس.
CREATE TABLE orders_demo AS SELECT * FROM orders;

SELECT COUNT(*) FROM orders_demo;   -- 6 صفوف زي الأصلي

DELETE FROM orders_demo
WHERE order_date < '2026-02-01';   -- صفوف محددة، ممكن ROLLBACK

TRUNCATE TABLE orders_demo;        -- كل الصفوف، أسرع، بيعمل reset للـ AUTO_INCREMENT

DROP TABLE orders_demo;            -- الجدول التجريبي نفسه بيختفي

-- الجدول الأصلي orders سليم 100% — الدروس الجاية هتستخدمه:
SELECT COUNT(*) FROM orders;       -- لسه 6 صفوف

-- ملاحظة: DELETE بيقدر يتراجع عنه جوه transaction، TRUNCATE و DROP لأ.

-- --------------------------------------------------------------
-- 6) CREATE TABLE كامل بكل القيود
-- --------------------------------------------------------------

-- نعيد إنشاء الجدول التجريبي orders_demo بس المرة دي بالتعريف الكامل:
CREATE TABLE orders_demo (
  order_id    INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  amount      DECIMAL(10,2) NOT NULL,
  status      VARCHAR(20) NOT NULL DEFAULT 'pending',
  order_date  DATE NOT NULL,
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_demo_customer FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id),
  CONSTRAINT chk_demo_amount CHECK (amount > 0)
);

-- ملاحظة: AUTO_INCREMENT للترقيم، PRIMARY KEY للتمييز، NOT NULL للزم، DEFAULT للقيمة الافتراضية، CHECK لقاعدة على القيمة.

-- --------------------------------------------------------------
-- 7) اختيار أنواع البيانات
-- --------------------------------------------------------------

-- INT            -- أرقام صحيحة (للمفاتيح: INT أو BIGINT)
-- DECIMAL(10,2)  -- فلوس: بالظبط، مش FLOAT
-- VARCHAR(100)   -- نص متغير الطول
-- TEXT           -- نص طويل
-- DATE           -- تاريخ فقط
-- DATETIME       -- تاريخ ووقت
-- TIMESTAMP      -- تاريخ ووقت + تحويل للمنطقة الزمنية
-- TINYINT(1)     -- بوليـن (0/1)
-- ENUM('a','b')  -- قيم محدودة

-- ملاحظة: الفلوس بـ DECIMAL مش FLOAT: FLOAT بيعمل أخطاء تقريب. و VARCHAR بطول واقعي، مش 255 لكل حاجة.

-- --------------------------------------------------------------
-- 8) ALTER TABLE: تعديل جدول موجود
-- --------------------------------------------------------------

ALTER TABLE employees
  ADD COLUMN email VARCHAR(120) NULL;

-- مثال إضافة قيد على جدول موجود: نربط manager_id بـ emp_id في نفس الجدول
-- (جدول employees عنده أصلًا قيد fk_emp_dept على dept_id من 00-setup.sql،
--  فمش هنضيف قيد مكرر على نفس العمود):
ALTER TABLE employees
  ADD CONSTRAINT fk_emp_manager
  FOREIGN KEY (manager_id) REFERENCES employees(emp_id);

ALTER TABLE employees
  RENAME COLUMN email TO work_email;

ALTER TABLE employees
  DROP COLUMN work_email;

-- ملاحظة: قبل أي ALTER على جدول كبير: خد نسخة احتياطية، ونفّذ في وقت هادي، وشوف SHOW CREATE TABLE قبل وبعد.

-- --------------------------------------------------------------
-- 9) ON DELETE: سلوك الربط
-- --------------------------------------------------------------

-- مثال على شكل القيد (للقراءة بس، مش للتنفيذ):
--
-- CONSTRAINT fk_order_customer FOREIGN KEY (customer_id)
--   REFERENCES customers(customer_id)
--   ON DELETE RESTRICT     -- يمنع الحذف (الافتراضي)
--   ON UPDATE CASCADE;     -- لو المفتاح اتغيّر، اتبع
--
-- بدائل ON DELETE: CASCADE (امسح الأبناء)، SET NULL (خليها NULL)

-- ملاحظة: RESTRICT أأمن في أغلب الحالات. CASCADE مريح لكن ممكن يمسح بيانات مش متوقعة.

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * DML على البيانات (وممكن يتراجع)، DDL على الهيكل (commit ضمني).
-- * UPDATE و DELETE دايمًا بـ WHERE، وبعد SELECT للتأكد.
-- * جرّب أوامر الحذف والإسقاط على نسخة تجريبية، مش على الجداول الأصلية.
-- * القيم المالية DECIMAL، والتواريخ DATE/DATETIME، والنصوص VARCHAR بطول منطقي.
-- * القيود (PK, FK, NOT NULL, UNIQUE, CHECK) هي اللي بتحمي البيانات من الكود الغلط.

-- نهاية الدرس 06
