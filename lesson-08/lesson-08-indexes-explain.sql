-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 08: الـ Indexes و EXPLAIN
-- Indexes and EXPLAIN
-- ==============================================================
-- إزاي الـ index بيخلي القراءة أسرع، إمتى مابيساعدش، وإزاي تقرأ خطة التنفيذ.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- --------------------------------------------------------------
-- 1) قبل أي حاجة: شوف الخطة
-- --------------------------------------------------------------

EXPLAIN
SELECT * FROM employees WHERE name = 'Ahmed';

EXPLAIN ANALYZE
SELECT * FROM employees WHERE name = 'Ahmed';   -- MySQL 8.0.18+

-- ملاحظة: EXPLAIN بتقولك الخطة (مش بتنفذ)، و EXPLAIN ANALYZE بتنفذ فعلاً وتديك الوقت الحقيقي. ركّز على type و key و rows و Extra.

-- --------------------------------------------------------------
-- 2) إنشاء index ومقارنة
-- --------------------------------------------------------------

-- من غير index: type = ALL (full table scan)
EXPLAIN SELECT * FROM employees WHERE name = 'Ahmed';

CREATE INDEX idx_emp_name ON employees (name);

-- بعد الـ index: type = ref
EXPLAIN SELECT * FROM employees WHERE name = 'Ahmed';

SHOW INDEX FROM employees;
DROP INDEX idx_emp_name ON employees;

-- ملاحظة: type = ALL معناها قراءة الجدول كله. ref أو range معناها الـ index اشتغل.

-- --------------------------------------------------------------
-- 3) Composite index و leftmost prefix
-- --------------------------------------------------------------

CREATE INDEX idx_dept_salary ON employees (dept_id, salary);

-- الـ index ده بيخدم:
-- WHERE dept_id = 1
-- WHERE dept_id = 1 AND salary > 10000
-- WHERE dept_id = 1 ORDER BY salary

-- ومابيخدمش:
-- WHERE salary > 10000            -- بدأ بالعمود التاني

-- ملاحظة: القاعدة: ترتيب الأعمدة في الـ index مهم. ابدأ بالعمود اللي بتفلتر بيه أكتر، والعمود اللي بتفلتر بيه بمساواة قبل اللي بمدى.

-- --------------------------------------------------------------
-- 4) Covering index: من غير ما يلمس الجدول
-- --------------------------------------------------------------

-- CREATE INDEX idx_dept_salary ON employees (dept_id, salary);   -- اتعمل فوق في نفس الملف

EXPLAIN
SELECT dept_id, AVG(salary)
FROM employees
GROUP BY dept_id;

-- ملاحظة: لو كل الأعمدة اللي في الاستعلام موجودة في الـ index، Extra بيقول Using index والقراءة بتيجي من الـ index نفسه.

-- --------------------------------------------------------------
-- 5) Selectivity: إمتى الـ index مش هيساعد
-- --------------------------------------------------------------

-- عمود بقيمتين بس (flag): الـ optimizer بيتجاهل الـ index وده صح
EXPLAIN SELECT * FROM employees WHERE dept_id = 1;

-- دالة على العمود = مفيش index
EXPLAIN SELECT * FROM employees WHERE YEAR(hire_date) = 2021;   -- بطيء

-- استخدم مدى صريح بدل الدالة
EXPLAIN SELECT * FROM employees
WHERE hire_date >= '2021-01-01' AND hire_date < '2022-01-01';

-- ملاحظة: أي عملية على العمود نفسه (دالة، حساب، CAST) بتلغي الـ index. ولو الاستعلام هيرجع معظم الجدول، المرور على الكل أرخص.

-- --------------------------------------------------------------
-- 6) ثمن الـ indexes على الكتابة
-- --------------------------------------------------------------

-- كل INSERT / UPDATE / DELETE بيحدّث indexes كمان
-- index على عمود مش بتفلتر بيه = تكلفة بلا فايدة

SELECT * FROM information_schema.statistics
WHERE table_schema = 'company' AND table_name = 'employees';

-- ملاحظة: متكترش indexes. راقب الاستعلامات البطيئة وأضف اللي بيخدم استعلام حقيقي.

-- --------------------------------------------------------------
-- 7) JOIN و ORDER BY
-- --------------------------------------------------------------

EXPLAIN
SELECT e.name, d.dept_name
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE d.city = 'Cairo';

EXPLAIN
SELECT * FROM employees ORDER BY emp_id DESC LIMIT 10;

-- ملاحظة: المفتاح الأجنبي لازم عليه index (MySQL بيعمله تلقائيًا للـ FK). ولو ترتيب ORDER BY متوافق مع index، بيقرأ أول الصفوف على طول من غير filesort.

-- --------------------------------------------------------------
-- 8) أنماط من الواقع
-- --------------------------------------------------------------

-- 1) بحث بالبادئة: بيستخدم الـ index
-- WHERE name LIKE 'Ah%'

-- 2) بحث بأي مكان: مابيستخدمهوش
-- WHERE name LIKE '%Ahmed%'

-- 3) OR على عمودين مختلفين: ممكن يتقسم لـ UNION
-- WHERE dept_id = 1 OR salary > 12000

-- 4) استعلام تقرير ثقيل: شغّله على read replica أو جدول ملخص

-- ملاحظة: قِس دايمًا قبل وبعد: EXPLAIN + وقت التنفيذ على بيانات قريبة من الحقيقي.

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * الـ index بيقلل القراءة وبيكبّر تكلفة الكتابة، فاختار بعناية.
-- * type و key و rows و Extra هما أهم أعمدة EXPLAIN.
-- * ترتيب أعمدة الـ composite index بيفرق، والـ leftmost prefix شرط.
-- * دالة على العمود بتلغي الـ index.

-- نهاية الدرس 08
