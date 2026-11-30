-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 15: أسئلة مقابلات Senior
-- Senior Interview Questions
-- ==============================================================
-- تمانية أسئلة بتتسأل فعلاً، مع الإجابة والكود اللي بيوضحها.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- تجهيز بسيط للأمثلة: جدول الحسابات المستخدم في سؤال التحويل
CREATE TABLE IF NOT EXISTS accounts (
  id      INT PRIMARY KEY,
  owner   VARCHAR(100) NOT NULL,
  balance DECIMAL(12,2) NOT NULL
);

INSERT INTO accounts (id, owner, balance) VALUES
  (1, 'Ahmed', 1000),
  (2, 'Sara',   500)
ON DUPLICATE KEY UPDATE balance = VALUES(balance);

-- --------------------------------------------------------------
-- 1) سؤال 1: هات الموظفين اللي مرتبهم أعلى من متوسط قسمهم
-- --------------------------------------------------------------

-- بـ correlated subquery
SELECT e.name
FROM employees e
WHERE e.salary > (
  SELECT AVG(salary) FROM employees x
  WHERE x.dept_id = e.dept_id
);

-- بـ window function (أسرع في العادة)
SELECT name, salary
FROM (
  SELECT name, salary,
         AVG(salary) OVER (PARTITION BY dept_id) AS dept_avg
  FROM employees
  WHERE dept_id IS NOT NULL
) t
WHERE salary > dept_avg;

-- ملاحظة: قول الاتنين: الأول أوضح، والتاني بمرور واحد على الجدول. ده اللي بيفرق في المقابلة.

-- --------------------------------------------------------------
-- 2) سؤال 2: الاستعلام بقى بطيء، تعمل إيه؟
-- --------------------------------------------------------------

EXPLAIN ANALYZE
SELECT c.name, SUM(o.amount)
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_date >= '2026-01-01'
GROUP BY c.name;

-- الخطوات: type = ALL؟ مفيش index على order_date؟
CREATE INDEX idx_orders_date ON orders (order_date, customer_id);

-- ملاحظة: الترتيب: EXPLAIN → هل فيه full scan → index مناسب → تبسيط الاستعلام → قياس تاني. متضيفش indexes عشوائي.

-- --------------------------------------------------------------
-- 3) سؤال 3: إمتى الـ index مش هيساعد؟
-- --------------------------------------------------------------

-- 1) دالة على العمود
-- WHERE YEAR(order_date) = 2026

-- 2) بادئة wildcard
-- WHERE name LIKE '%Ahmed'

-- 3) عمود بقيم قليلة جدًا (low cardinality)
-- WHERE status = 'paid'      -- 90% من الصفوف

-- 4) الاستعلام بيرجع معظم الجدول
SELECT * FROM orders;

-- ملاحظة: الفكرة: الـ index بيفيد لما بيقلل عدد الصفوف المقروءة بجد.

-- --------------------------------------------------------------
-- 4) سؤال 4: composite index والترتيب
-- --------------------------------------------------------------

CREATE INDEX idx_dept_salary ON employees (dept_id, salary);

-- مستخدم:
-- WHERE dept_id = 1 AND salary > 10000
-- WHERE dept_id = 1 ORDER BY salary DESC

-- مش مستخدم بكفاءة:
-- WHERE salary > 10000

-- ملاحظة: leftmost prefix: الـ index بيتقرأ من الشمال. ترتيب الأعمدة: المساواة الأول، وبعدين المدى والترتيب.

-- --------------------------------------------------------------
-- 5) سؤال 5: أعلى N في كل قسم
-- --------------------------------------------------------------

WITH ranked AS (
  SELECT name, dept_id, salary,
         ROW_NUMBER() OVER (PARTITION BY dept_id
                            ORDER BY salary DESC) AS rn
  FROM employees
  WHERE dept_id IS NOT NULL
)
SELECT name, dept_id, salary
FROM ranked
WHERE rn <= 2;

-- ملاحظة: لو عايز التعادلات كلها تظهر، استخدم RANK بدل ROW_NUMBER.

-- --------------------------------------------------------------
-- 6) سؤال 6: N+1 query
-- --------------------------------------------------------------

-- غلط: استعلام للأقسام + استعلام لكل قسم
-- $depts = DB::table('departments')->get();
-- foreach ($depts as $d) {
-- $count = DB::table('employees')->where('dept_id', $d->dept_id)->count();
-- }

-- صح: استعلام واحد
-- $rows = DB::table('departments as d')
-- ->leftJoin('employees as e', 'e.dept_id', '=', 'd.dept_id')
-- ->select('d.dept_name', DB::raw('COUNT(e.emp_id) AS employees'))
-- ->groupBy('d.dept_id', 'd.dept_name')
-- ->get();

-- ملاحظة: N+1 هو أشهر سبب لبطء التطبيقات: 1 استعلام للقائمة + N للأبناء. الحل join أو eager loading.

-- --------------------------------------------------------------
-- 7) سؤال 7: تقرير بأرقام متسقة عبر صفحات
-- --------------------------------------------------------------

START TRANSACTION WITH CONSISTENT SNAPSHOT;

SELECT COUNT(*) FROM orders;                       -- 6
SELECT * FROM orders ORDER BY order_id LIMIT 10;   -- نفس اللقطة

COMMIT;

-- ملاحظة: لو التقرير بيقرأ أكتر من مرة، اعمله في لقطة واحدة (REPEATABLE READ / consistent snapshot) عشان الأرقام ماتتغيّرش في النص.

-- --------------------------------------------------------------
-- 8) سؤال 8: منع الخصم المزدوج
-- --------------------------------------------------------------

-- غلط: اقرأ وبعدين اكتب
SELECT balance FROM accounts WHERE id = 1;   -- 1000
-- التطبيق يشيك 1000 >= 200 وبعدين:
UPDATE accounts SET balance = balance - 200 WHERE id = 1;

-- صح 1: قفل الصف
START TRANSACTION;
SELECT balance FROM accounts WHERE id = 1 FOR UPDATE;
UPDATE accounts SET balance = balance - 200 WHERE id = 1;
COMMIT;

-- صح 2: شرط في نفس الأمر (atomic)
UPDATE accounts
SET balance = balance - 200
WHERE id = 1 AND balance >= 200;

-- ملاحظة: لو عدد الصفوف المتأثرة = 0، يبقى الرصيد مش كافي. الطريقة التانية أسرع وأأمن لأنها أمر واحد.

-- --------------------------------------------------------------
-- 9) إزاي تجاوب في المقابلة
-- --------------------------------------------------------------

-- 1) اسأل عن حجم البيانات والـ access pattern
-- 2) اكتب الحل البسيط الصح
-- 3) اذكر البديل والأداء (index / window / CTE)
-- 4) اتكلم عن الـ transaction والـ concurrency لو الرقم بيتغيّر
-- 5) اذكر إزاي هتقيس (EXPLAIN / slow log)

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * الإجابة القوية = حل صح + بديل + كلام عن الأداء.
-- * الـ index مش سحر: الشروط اللي بتخليه يفيد معروفة.
-- * N+1 و deadlock و double spend أسئلة تزامن وأداء متكررة.
-- * اتكلم عن القياس: EXPLAIN و slow query log.

-- نهاية الدرس 15
