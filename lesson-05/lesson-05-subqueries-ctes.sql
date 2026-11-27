-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 05: الـ Subqueries والـ CTEs
-- Subqueries and CTEs
-- ==============================================================
-- استعلام جوه استعلام: scalar و derived table و IN و EXISTS و correlated، وبعدها WITH للقراءة الأسهل.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- --------------------------------------------------------------
-- 1) scalar subquery: قيمة واحدة
-- --------------------------------------------------------------

SELECT name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- ملاحظة: المتوسط 9750، والنتيجة 4 صفوف. الـ subquery لازم ترجع قيمة واحدة (صف واحد وعمود واحد).

-- --------------------------------------------------------------
-- 2) subquery في FROM: derived table
-- --------------------------------------------------------------

SELECT e.name, e.salary, d.avg_salary
FROM employees e
JOIN (
  SELECT dept_id, ROUND(AVG(salary)) AS avg_salary
  FROM employees
  GROUP BY dept_id
) d ON e.dept_id = d.dept_id
WHERE e.salary > d.avg_salary;

-- ملاحظة: الجدول المؤقت لازم يكون له alias (هنا d)، وده أهم استخدام: تجميع وبعدين فلترة على النتيجة.

-- --------------------------------------------------------------
-- 3) IN مع subquery
-- --------------------------------------------------------------

SELECT name
FROM customers
WHERE customer_id IN (SELECT customer_id FROM orders);

-- ملاحظة: العملاء اللي عندهم طلبات على الأقل: Hany و Dina و Tarek.

-- --------------------------------------------------------------
-- 4) فخ الـ NULL في NOT IN
-- --------------------------------------------------------------

SELECT name
FROM employees
WHERE dept_id NOT IN (SELECT dept_id FROM departments);

-- ملاحظة: النتيجة صفر صفوف، مع إن Youssef فعلاً من غير قسم. السبب: قائمة الـ departments فيها NULL؟ لأ، لكن لو أي قيمة NULL دخلت القائمة، NULL NOT IN (...) بترجع NULL ومش TRUE. الحل: أضف WHERE dept_id IS NOT NULL جوه الـ subquery، أو استخدم NOT EXISTS.

-- --------------------------------------------------------------
-- 5) EXISTS و NOT EXISTS
-- --------------------------------------------------------------

SELECT c.name
FROM customers c
WHERE EXISTS (
  SELECT 1 FROM orders o
  WHERE o.customer_id = c.customer_id
);

SELECT c.name
FROM customers c
WHERE NOT EXISTS (
  SELECT 1 FROM orders o
  WHERE o.customer_id = c.customer_id
);

-- ملاحظة: EXISTS بتتوقف أول ما تلاقي صف، ومش بتتأثر بالـ NULL زي NOT IN.

-- --------------------------------------------------------------
-- 6) correlated subquery: الأعلى في كل قسم
-- --------------------------------------------------------------

SELECT e.name, e.dept_id, e.salary
FROM employees e
WHERE e.salary = (
  SELECT MAX(salary)
  FROM employees x
  WHERE x.dept_id = e.dept_id
);

-- ملاحظة: النتيجة 3 صفوف: Ahmed و Laila و Nour. الـ subquery بتتنفذ لكل صف من الاستعلام الخارجي.

-- --------------------------------------------------------------
-- 7) CTE: WITH للقراءة الأوضح
-- --------------------------------------------------------------

WITH dept_avg AS (
  SELECT dept_id, ROUND(AVG(salary)) AS avg_salary
  FROM employees
  GROUP BY dept_id
)
SELECT e.name, e.salary, d.avg_salary
FROM employees e
JOIN dept_avg d ON e.dept_id = d.dept_id
WHERE e.salary > d.avg_salary;

-- ملاحظة: نفس نتيجة الـ derived table، لكن الاسم بيبقى في الأول والاستعلام بيبقى مقروء. CTE ممكن تتكرر أكتر من مرة في نفس الاستعلام.

-- --------------------------------------------------------------
-- 8) إمتى تستخدم إيه
-- --------------------------------------------------------------

-- قيمة واحدة؟ scalar subquery
-- WHERE salary > (SELECT AVG(salary) FROM employees)

-- جدول مؤقت للربط؟ derived table أو CTE
-- JOIN (SELECT dept_id, AVG(salary) AS avg_salary FROM employees GROUP BY dept_id) d

-- منطق طويل ومتكرر؟ CTE
-- WITH a AS (...), b AS (...) SELECT ...

-- ملاحظة: القاعدة العملية: CTE لو الاستعلام بقى طويل أو هتستخدم نفس الجزء مرتين، و EXISTS لو بتسأل "فيه ولا مفيش".

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * subquery في WHERE أو SELECT أو FROM، وكل واحد له استخدام.
-- * derived table و CTE بيخلّوا الاستعلام المعقد مقروء.
-- * NOT IN مع NULL فخ، و EXISTS بديل آمن.
-- * correlated subquery قوية لكن أغلى، فاختبر الأداء على بيانات كبيرة.

-- نهاية الدرس 05
