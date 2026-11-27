-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 04: الـ JOINs و UNION
-- JOINs and UNION
-- ==============================================================
-- تجميع بيانات من أكتر من جدول: INNER و LEFT و RIGHT و SELF و CROSS JOIN، والفرق بين UNION و UNION ALL.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- --------------------------------------------------------------
-- 1) ليه محتاجين JOIN
-- --------------------------------------------------------------

SELECT * FROM employees;    -- فيه dept_id بس، مفيش اسم القسم
SELECT * FROM departments;  -- أسماء الأقسام

-- ملاحظة: البيانات متقسمة على جداول عشان مفيش تكرار، والـ JOIN بيرجّعها مع بعض في نتيجة واحدة.

-- --------------------------------------------------------------
-- 2) INNER JOIN: المتطابق بس
-- --------------------------------------------------------------

SELECT e.name, d.dept_name, d.city
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id;

-- ملاحظة: النتيجة 7 صفوف: Youssef مستبعد لأن dept_id عنده NULL.

-- --------------------------------------------------------------
-- 3) Aliases و ON و WHERE
-- --------------------------------------------------------------

SELECT e.name, d.dept_name
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE d.city = 'Cairo';

-- ملاحظة: e و d أسماء مختصرة للجداول. JOIN من غير INNER = INNER JOIN.

-- --------------------------------------------------------------
-- 4) LEFT JOIN: كل صفوف الشمال
-- --------------------------------------------------------------

SELECT e.name, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id;

-- ملاحظة: 8 صفوف: Youssef ظاهر و dept_name عنده NULL.

-- --------------------------------------------------------------
-- 5) RIGHT JOIN و anti-join
-- --------------------------------------------------------------

SELECT d.dept_name, COUNT(e.emp_id) AS employees
FROM employees e
RIGHT JOIN departments d
  ON e.dept_id = d.dept_id
GROUP BY d.dept_name;

-- عملاء من غير طلبات (anti-join)
SELECT c.name
FROM customers c
LEFT JOIN orders o
  ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- ملاحظة: النتيجة: Rania. النمط ده (LEFT JOIN + IS NULL) هو الطريقة المعتادة للسؤال عن "اللي مش موجود".

-- --------------------------------------------------------------
-- 6) SELF JOIN: الموظف ومديره
-- --------------------------------------------------------------

SELECT e.name  AS employee,
       m.name  AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- ملاحظة: نفس الجدول بدورين مختلفين، و LEFT عشان المدير بتاع المدير ممكن يكون NULL.

-- --------------------------------------------------------------
-- 7) CROSS JOIN: كل التوليفات
-- --------------------------------------------------------------

SELECT COUNT(*) AS pairs
FROM employees
CROSS JOIN departments;   -- النتيجة 32 صف (8 × 4)

-- ملاحظة: مفيد في توليد التوليفات، وخطر على الجداول الكبيرة لأنه بيكبّر النتيجة بسرعة.

-- --------------------------------------------------------------
-- 8) UNION و UNION ALL
-- --------------------------------------------------------------

SELECT city FROM customers
UNION
SELECT city FROM departments;      -- بدون تكرار

SELECT city FROM customers
UNION ALL
SELECT city FROM departments;      -- بكل التكرار

-- ملاحظة: شروط UNION: نفس عدد الأعمدة ونفس الترتيب وأنواع متوافقة. UNION بيشيل التكرار (أبطأ)، UNION ALL أسرع.

-- --------------------------------------------------------------
-- 9) تلات أخطاء شائعة
-- --------------------------------------------------------------

-- 1) join ضمني ونسيان شرط الربط = cartesian
SELECT * FROM employees, departments;

-- 2) LEFT JOIN وبعدين WHERE على جدول اليمين = بيرجع INNER
SELECT c.name, o.amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.amount > 500;

-- 3) تجميع بعد join من غير ما تحسب التكرار
SELECT c.name, SUM(o.amount)
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name;

-- ملاحظة: في رقم 2: الشرط على o.amount بيرمي الصفوف اللي مفيش لها طلب، فلو محتاج كل العملاء حط الشرط في ON مش في WHERE.

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * INNER = المتطابق بس، LEFT = كل الشمال، RIGHT = كل اليمين.
-- * anti-join = LEFT JOIN + WHERE المفتاح IS NULL.
-- * SELF JOIN بيربط الجدول بنفسه بأسماء مختلفة.
-- * UNION بيشيل التكرار، UNION ALL أسرع وبيحافظ عليه.

-- نهاية الدرس 04
