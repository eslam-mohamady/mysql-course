-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 02: الترتيب و LIMIT ودوال MySQL
-- Ordering, LIMIT and Functions
-- ==============================================================
-- ORDER BY و LIMIT و OFFSET، دوال النصوص والأرقام والتواريخ، والتعامل مع NULL.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- --------------------------------------------------------------
-- 1) الترتيب بـ ORDER BY
-- --------------------------------------------------------------

SELECT name, salary
FROM employees
ORDER BY salary;          -- تصاعدي (ASC افتراضي)

SELECT name, salary
FROM employees
ORDER BY salary DESC;     -- تنازلي

-- --------------------------------------------------------------
-- 2) الترتيب بأكتر من عمود
-- --------------------------------------------------------------

SELECT name, dept_id, salary
FROM employees
ORDER BY dept_id, salary DESC;

-- ملاحظة: الترتيب بيبدأ بالعمود الأول، ولو فيه قيم متكررة بيروح للعمود اللي بعده.

-- --------------------------------------------------------------
-- 3) أول N صفوف بـ LIMIT
-- --------------------------------------------------------------

SELECT name, salary
FROM employees
ORDER BY salary DESC
LIMIT 3;

-- ملاحظة: أعلى 3 مرتبات: Ahmed 15000، Sara 12000، Laila 11000.

-- --------------------------------------------------------------
-- 4) الصفحات بـ LIMIT + OFFSET
-- --------------------------------------------------------------

SELECT *
FROM employees
ORDER BY emp_id
LIMIT 10 OFFSET 20;   -- تخطى 20 صف وهات 10

-- ملاحظة: الترتيب مهم جدًا مع LIMIT: من غير ORDER BY مفيش ضمان إن النتيجة ثابتة بين صفحة وصفحة.

-- --------------------------------------------------------------
-- 5) شيل التكرار بـ DISTINCT
-- --------------------------------------------------------------

SELECT city FROM customers;            -- Cairo, Giza, Cairo, Alexandria

SELECT DISTINCT city FROM customers;   -- Cairo, Giza, Alexandria

-- --------------------------------------------------------------
-- 6) دوال النصوص
-- --------------------------------------------------------------

SELECT UPPER(name)                  AS name_upper,
       LOWER(name)                  AS name_lower,
       LENGTH(name)                 AS name_len,
       CONCAT(name, ' - ', city)    AS label
FROM employees e
JOIN departments d ON d.dept_id = e.dept_id;

SELECT TRIM('  Ahmed  ')   AS trimmed,
       SUBSTRING('Ahmed Ali', 1, 5) AS first5,
       REPLACE('0100-111', '-', '') AS digits;

-- --------------------------------------------------------------
-- 7) دوال الأرقام
-- --------------------------------------------------------------

SELECT salary,
       ROUND(salary / 12, 2) AS monthly,
       CEIL(salary / 12)     AS monthly_ceil,
       FLOOR(salary / 12)    AS monthly_floor,
       ABS(salary - 10000)   AS diff_from_10k
FROM employees;

-- --------------------------------------------------------------
-- 8) دوال التواريخ
-- --------------------------------------------------------------

SELECT name, hire_date,
       YEAR(hire_date)                              AS hire_year,
       MONTH(hire_date)                             AS hire_month,
       DATEDIFF(CURDATE(), hire_date)               AS days_worked,
       DATE_FORMAT(hire_date, '%Y-%m')              AS year_month
FROM employees
ORDER BY hire_date;

SELECT NOW(), CURDATE(), CURTIME();

-- ملاحظة: CURDATE() تاريخ النهارده، و DATE_FORMAT بتنسّق التاريخ بالشكل اللي تحبه.

-- --------------------------------------------------------------
-- 9) التعامل مع NULL
-- --------------------------------------------------------------

SELECT name, dept_id
FROM employees
WHERE dept_id IS NULL;        -- صح

SELECT name, dept_id
FROM employees
WHERE dept_id = NULL;        -- غلط: مفيش نتيجة أبدًا

SELECT name, IFNULL(dept_id, 0)   AS dept_or_zero,
       COALESCE(manager_id, -1)  AS manager_or_minus1
FROM employees;

-- ملاحظة: أي مقارنة مع NULL بترجع NULL مش TRUE، فاستخدم IS NULL و IS NOT NULL على طول.

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * ORDER BY ASC/DESC، و LIMIT مع OFFSET للصفحات، والاتنين بيتكملوا.
-- * DISTINCT بتشيل الصفوف المكررة في النتيجة.
-- * دوال النصوص والأرقام والتواريخ بتوفر عليك شغل في الكود.
-- * NULL مش قيمة، فمقارنته محتاجة IS NULL / IS NOT NULL.

-- نهاية الدرس 02
