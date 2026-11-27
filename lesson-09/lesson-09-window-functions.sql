-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 09: دوال النوافذ Window Functions
-- Window Functions
-- ==============================================================
-- حسابات على مجموعة صفوف من غير ما تضيّع الصفوف نفسها: ROW_NUMBER و RANK و SUM OVER و LAG و LEAD.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- --------------------------------------------------------------
-- 1) تجهيز جدول المبيعات الشهرية
-- --------------------------------------------------------------

CREATE TABLE monthly_sales (
  month DATE PRIMARY KEY,
  sales DECIMAL(10,2) NOT NULL
);

INSERT INTO monthly_sales (month, sales) VALUES
  ('2026-01-01', 10000),
  ('2026-02-01', 12000),
  ('2026-03-01',  9000),
  ('2026-04-01', 15000),
  ('2026-05-01', 11000),
  ('2026-06-01', 18000);

-- ملاحظة: الجدول ده مستخدم في أمثلة LAG و moving average.

-- --------------------------------------------------------------
-- 2) GROUP BY بيجمّع، OVER بيحسب ويحافظ على الصفوف
-- --------------------------------------------------------------

-- GROUP BY: صف واحد لكل قسم
SELECT dept_id, AVG(salary) AS avg_salary
FROM employees
GROUP BY dept_id;

-- OVER: كل صف موجود + المتوسط بتاع قسمه
SELECT name, dept_id, salary,
       AVG(salary) OVER (PARTITION BY dept_id) AS dept_avg
FROM employees;

-- ملاحظة: ده أهم فرق: الـ window function بتضيف عمود حسابي على كل صف من غير ما تدمج الصفوف.

-- --------------------------------------------------------------
-- 3) OVER و PARTITION BY و ORDER BY
-- --------------------------------------------------------------

SELECT name, dept_id, salary,
       ROW_NUMBER() OVER (
         PARTITION BY dept_id
         ORDER BY salary DESC
       ) AS rn
FROM employees;

-- ملاحظة: PARTITION BY = التقسيم (زي GROUP BY)، ORDER BY = ترتيب الصفوف جوه التقسيم.

-- --------------------------------------------------------------
-- 4) ROW_NUMBER و RANK و DENSE_RANK
-- --------------------------------------------------------------

SELECT name, salary,
       ROW_NUMBER() OVER (ORDER BY salary DESC) AS row_num,   -- 1,2,3,4
       RANK()       OVER (ORDER BY salary DESC) AS rank_no,    -- 1,2,2,4
       DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_no    -- 1,2,2,3
FROM employees;

-- ملاحظة: RANK بتسيب فراغ بعد التعادل، DENSE_RANK لأ، ROW_NUMBER بتدّي رقم مختلف لكل صف.

-- --------------------------------------------------------------
-- 5) Running total: مجموع تراكمي
-- --------------------------------------------------------------

SELECT emp_id, salary,
       SUM(salary) OVER (
         ORDER BY emp_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total
FROM employees;

-- --------------------------------------------------------------
-- 6) LAG و LEAD: الصف اللي قبله واللي بعده
-- --------------------------------------------------------------

SELECT month, sales,
       LAG(sales, 1)  OVER (ORDER BY month) AS prev_month,
       LEAD(sales, 1) OVER (ORDER BY month) AS next_month,
       sales - LAG(sales, 1) OVER (ORDER BY month) AS diff
FROM monthly_sales;

-- ملاحظة: LAG مفيدة جدًا في مقارنة الشهر بالشهر اللي قبله، وفي حساب نسب النمو.

-- --------------------------------------------------------------
-- 7) الإطارات: ROWS و RANGE
-- --------------------------------------------------------------

-- إطار متحرك: 3 صفوف (الحالي واتنين قبله)
SELECT month, sales,
       AVG(sales) OVER (
         ORDER BY month
         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ) AS moving_avg_3
FROM monthly_sales;

-- من بداية التقسيم لحد الصف الحالي
-- SUM(x) OVER (PARTITION BY dept_id ORDER BY emp_id
-- ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)

-- التقسيم كله
-- SUM(x) OVER (PARTITION BY dept_id)

-- ملاحظة: ROWS بتعد صفوف فعليًا، RANGE بتعد حسب القيمة. من غير إطار، الافتراضي RANGE من البداية للصف الحالي.

-- --------------------------------------------------------------
-- 8) Top-N لكل مجموعة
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

-- ملاحظة: أعلى اتنين في كل قسم: dept1 (Ahmed, Sara)، dept2 (Nour, Mona)، dept3 (Laila, Khaled). النمط ده بيتسأل في المقابلات كتير.

-- --------------------------------------------------------------
-- 9) Moving average و NTILE
-- --------------------------------------------------------------

SELECT month, sales,
       AVG(sales) OVER (ORDER BY month
         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS ma_3,
       NTILE(4) OVER (ORDER BY sales DESC)        AS quartile
FROM monthly_sales;

-- ملاحظة: NTILE(n) بتقسّم الصفوف لمجموعات متساوية تقريبًا، مفيدة للتقسيم لأرباع أو عُشرات (percentiles).

-- --------------------------------------------------------------
-- 10) إمتى تستخدم إيه
-- --------------------------------------------------------------

-- تجميع فقط؟ GROUP BY
SELECT dept_id, AVG(salary) FROM employees GROUP BY dept_id;

-- محتاج الصف + حساب مجموعته؟ window function
SELECT name, salary, AVG(salary) OVER (PARTITION BY dept_id) FROM employees;

-- محتاج ترتيب جوه مجموعة؟ ROW_NUMBER/RANK
-- محتاج مقارنة بالصف السابق؟ LAG/LEAD

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * OVER بتحسب على مجموعة صفوف وتحافظ على الصفوف.
-- * PARTITION BY تقسيم، ORDER BY ترتيب، والإطار يحدد الصفوف الداخلة في الحساب.
-- * ROW_NUMBER / RANK / DENSE_RANK للترتيب، LAG / LEAD للمقارنة.
-- * Top-N لكل مجموعة = CTE + ROW_NUMBER + فلترة على rn.

-- نهاية الدرس 09
