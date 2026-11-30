-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 16: آخر درس: خريطة اللي بعد الكورس
-- Closing and Next Steps
-- ==============================================================
-- ملخص اللي اتعلمته، مشروع بورتفوليو، الفرق بين MySQL و PostgreSQL، والخطوة الجاية.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- --------------------------------------------------------------
-- 1) خريطة اللي اتعلمته
-- --------------------------------------------------------------

-- SELECT / WHERE / ORDER BY / LIMIT
-- أنواع البيانات و NULL
-- JOINs: INNER, LEFT, RIGHT, SELF, CROSS
-- GROUP BY / HAVING / الدوال التجميعية
-- Subqueries / EXISTS / CTEs
-- DML / DDL / القيود
-- Transactions / Isolation / FOR UPDATE
-- Indexes / EXPLAIN / Selectivity
-- Window Functions
-- Views / Procedures / Triggers
-- Users / Privileges / Backup
-- MySQL من كود التطبيق

-- ملاحظة: لو فهمت البنود دي وكتبتها بإيدك، انت جاهز تشتغل على قاعدة بيانات Laravel حقيقية.

-- --------------------------------------------------------------
-- 2) مشروع البورتفوليو
-- --------------------------------------------------------------

-- نظام صغير كامل: عملاء، طلبات، منتجات، فواتير
CREATE TABLE invoices (
  invoice_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id   INT NOT NULL,
  issued_at  DATE NOT NULL,
  total      DECIMAL(12,2) NOT NULL,
  CONSTRAINT fk_invoice_order FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- + 5 تقارير: مبيعات شهرية، أعلى 10 عملاء، متوسط الفاتورة،
--   منتجات مش بتتباع، ونمو الشهر عن الشهر (LAG)
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
       SUM(amount) AS total,
       SUM(amount) - LAG(SUM(amount)) OVER (ORDER BY DATE_FORMAT(order_date,'%Y-%m')) AS growth
FROM orders
GROUP BY month;

-- ملاحظة: مشروع واحد كامل بأكواد على GitHub أقوى من عشر شهادات.

-- --------------------------------------------------------------
-- 3) إزاي تتمرن
-- --------------------------------------------------------------

-- 1) تمرين يومي على نفس قاعدة company
-- 2) أعد كتابة استعلام من غير ما تبص
-- 3) اكسر البيانات (NULL، تعادلات، صفوف كبيرة) وشوف النتيجة
-- 4) قِس بـ EXPLAIN قبل وبعد الـ index

-- تمارين سريعة:
-- هات كل قسم فيه أكتر من موظفين مرتبهم فوق 8000
-- هات العملاء اللي صرفوا أكتر من متوسط كل العملاء
-- هات الشهر اللي فيه أعلى مبيعات وفرقه عن اللي قبله

-- --------------------------------------------------------------
-- 4) MySQL و PostgreSQL
-- --------------------------------------------------------------

-- MySQL                              -- PostgreSQL
-- SELECT ... LIMIT 10;                   SELECT ... LIMIT 10;
-- IFNULL(x, 0)                           COALESCE(x, 0)
-- NOW()                                  NOW()
-- AUTO_INCREMENT                         GENERATED ... AS IDENTITY / SERIAL
-- لا يوجد RETURNING                    INSERT ... RETURNING *
-- لا يوجد ON CONFLICT                  INSERT ... ON CONFLICT DO NOTHING
-- LIKE (case-insensitive حسب collation)  ILIKE
-- JSON                                   JSONB (أقوى بكتير)
-- materialized view مفيش              MATERIALIZED VIEW موجود

-- ملاحظة: المفاهيم نفسها: joins، transactions، indexes، window functions. الفرق في التفاصيل والأدوات.

-- --------------------------------------------------------------
-- 5) الأداء في الإنتاج
-- --------------------------------------------------------------

SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 1;

SHOW FULL PROCESSLIST;
SHOW STATUS LIKE 'Threads_connected';
SHOW ENGINE INNODB STATUS;        -- deadlocks الأخيرة

-- إعدادات مهمة
-- innodb_buffer_pool_size = 70% من رام السيرفر
-- max_connections = مناسب للـ pool، مش رقم ضخم

-- ملاحظة: راقب: الاستعلامات البطيئة، عدد الاتصالات، والـ deadlocks. الإعدادات الافتراضية مش للإنترنت.

-- --------------------------------------------------------------
-- 6) النسخ الاحتياطي والاسترجاع
-- --------------------------------------------------------------

-- mysqldump --single-transaction --routines --triggers \
-- -u root -p company | gzip > /backup/company_$(date +%F).sql.gz

-- # اختبار شهري على قاعدة تجريبية
-- mysql -u root -p -e "CREATE DATABASE company_test;"
-- gunzip -c /backup/company_2026-11-27.sql.gz | mysql -u root -p company_test

-- ملاحظة: نسخة مش متجربة = مش نسخة.

-- --------------------------------------------------------------
-- 7) الشغل مع التطبيقات
-- --------------------------------------------------------------

-- // Laravel: كل استعلام بbindings، والمعاملات صريحة
-- DB::transaction(function () use ($data) {
-- $order = Order::create($data);
-- $order->items()->createMany($data['items']);
-- });

-- // ومراقبة الاستعلامات في التطوير
-- DB::listen(function ($query) {
--     if ($query->time > 200) { logger($query->sql, $query->bindings); }
-- });

-- ملاحظة: أي استعلام بطيء في التطوير هيبقى كارثة في الإنتاج مع بيانات أكتر.

-- --------------------------------------------------------------
-- 8) إزاي تفضل متقدم
-- --------------------------------------------------------------

-- 1) اقرأ documentation الرسمي (dev.mysql.com/doc)
-- 2) اشتغل على مشروع حقيقي ببيانات كبيرة
-- 3) اتعلم EXPLAIN ANALYZE بعمق
-- 4) اقرأ عن InnoDB: الأقفال، MVCC، الـ redo log
-- 5) بعدها: replication، partitioning، و query optimization المتقدم

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * الأساسيات + JOINs + التجميع + transactions + indexes = 80% من الشغل اليومي.
-- * مشروع بورتفوليو واحد كامل بيساوي أكتر من كورسات كتير.
-- * المفاهيم بتنقل بين MySQL و PostgreSQL، التفاصيل هي اللي بتختلف.
-- * القياس قبل التحسين: EXPLAIN و slow query log.

-- نهاية الدرس 16
