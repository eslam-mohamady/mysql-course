-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 12: المستخدمين والصلاحيات والنسخ الاحتياطي
-- Users, Privileges and Backup
-- ==============================================================
-- إنشاء مستخدم للتطبيق بأقل صلاحية، الأدوار في MySQL 8، ونسخ واسترجاع آمن.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- --------------------------------------------------------------
-- 1) مستخدم للتطبيق (مش root)
-- --------------------------------------------------------------

CREATE USER 'app'@'%' IDENTIFIED BY 'Strong_Pass_2026!';

GRANT SELECT, INSERT, UPDATE, DELETE
  ON company.* TO 'app'@'%';

REVOKE DELETE ON company.* FROM 'app'@'%';

SHOW GRANTS FOR 'app'@'%';

FLUSH PRIVILEGES;

-- ملاحظة: root للصيانة بس. التطبيق ياخد أقل صلاحية ممكنة، وعلى قاعدة البيانات بتاعته بس (company.*).

-- --------------------------------------------------------------
-- 2) مستويات الصلاحيات
-- --------------------------------------------------------------

GRANT ALL PRIVILEGES ON *.*            TO 'admin'@'localhost';  -- كل حاجة (خطر)
GRANT SELECT ON company.*               TO 'report'@'%';        -- قاعدة كاملة
GRANT SELECT ON company.employees       TO 'report'@'%';        -- جدول واحد
GRANT EXECUTE ON PROCEDURE company.add_employee TO 'app'@'%';   -- procedure

-- ملاحظة: أضيق مستوى يكفي هو الصح. و GRANT على *.* لشخص مش محتاج = باب مفتوح.

-- --------------------------------------------------------------
-- 3) Roles في MySQL 8
-- --------------------------------------------------------------

CREATE ROLE app_role;

GRANT SELECT, INSERT, UPDATE ON company.* TO app_role;

GRANT app_role TO 'app1'@'%';
GRANT app_role TO 'app2'@'%';

SET DEFAULT ROLE app_role TO 'app1'@'%';

SHOW GRANTS FOR 'app1'@'%' USING app_role;

-- ملاحظة: الـ role بيجمع الصلاحيات مرة واحدة وتوزّعها على مستخدمين كتير، وده أنضف من تكرار GRANT.

-- --------------------------------------------------------------
-- 4) كلمات السر والمصادقة
-- --------------------------------------------------------------

ALTER USER 'app'@'%' IDENTIFIED BY 'New_Strong_Pass_2026!';

-- سياسة كلمات السر
SHOW VARIABLES LIKE 'validate_password%';

-- قفل المستخدم
ALTER USER 'app'@'%' ACCOUNT LOCK;
ALTER USER 'app'@'%' ACCOUNT UNLOCK;

DROP USER 'app'@'%';

-- ملاحظة: غيّر الباسورد بشكل دوري، ومتخزنهوش في الكود: خليه في متغيرات بيئة أو secret manager.

-- --------------------------------------------------------------
-- 5) نسخ احتياطي بـ mysqldump
-- --------------------------------------------------------------

-- # نسخة كاملة متسقة من غير ما تقفل الجداول
-- mysqldump --single-transaction --routines --triggers \
-- -u root -p company > company_2026-11-27.sql

-- # كل قواعد البيانات
-- mysqldump --all-databases --single-transaction -u root -p > all.sql

-- # جدول واحد
-- mysqldump -u root -p company employees > employees.sql

-- # مضغوطة
-- mysqldump --single-transaction -u root -p company | gzip > company.sql.gz

-- ملاحظة: --single-transaction بيدّي نسخة متسقة من غير قفل الكتابة (InnoDB). --routines و --triggers مهمين عشان الإجراءات والـ triggers تتنقل معاك.

-- --------------------------------------------------------------
-- 6) الاسترجاع
-- --------------------------------------------------------------

-- # استرجاع كامل
-- mysql -u root -p company < company_2026-11-27.sql

-- # من ملف مضغوط
-- gunzip -c company.sql.gz | mysql -u root -p company

-- # تأكد بعد الاسترجاع
-- mysql -u root -p -e "SELECT COUNT(*) FROM company.employees;"

-- ملاحظة: جرّب الاسترجاع على قاعدة تجريبية قبل ما تحتاجه في يوم صعب.

-- --------------------------------------------------------------
-- 7) الـ Binlog و Point-in-Time Recovery
-- --------------------------------------------------------------

-- # في my.cnf
-- # [mysqld]
-- # log_bin = /var/log/mysql/mysql-bin
-- # binlog_format = ROW
-- # expire_logs_days = 7

SHOW VARIABLES LIKE 'log_bin';
SHOW BINARY LOGS;
FLUSH BINARY LOGS;

-- # استرجاع لحد لحظة معينة
-- mysqlbinlog --stop-datetime="2026-11-27 14:30:00" mysql-bin.000042 | mysql -u root -p

-- ملاحظة: الـ binlog بيسجل كل تغيير، فتقدر ترجع نسخة كاملة وتعيد تطبيق التغييرات لحد اللحظة اللي قبل المشكلة.

-- --------------------------------------------------------------
-- 8) تشيك ليست التشغيل
-- --------------------------------------------------------------

-- 1) نسخ يومية آلية + تخزين خارج السيرفر
-- 2) اختبار استرجاع شهري
-- 3) مستخدم مستقل لكل تطبيق، بأقل صلاحية
-- 4) مراقبة المساحة والاتصالات
SHOW PROCESSLIST;
SHOW STATUS LIKE 'Threads_connected';
SELECT table_schema, ROUND(SUM(data_length+index_length)/1024/1024,1) AS mb
FROM information_schema.tables
GROUP BY table_schema;

-- ملاحظة: النسخة اللي ماتمتجربتش استرجاعها مش نسخة احتياطية، هي أمل.

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * مستخدم لكل تطبيق، بأقل صلاحية، وعلى قاعدته بس.
-- * Roles في MySQL 8 بتجمع الصلاحيات وتوزّعها.
-- * mysqldump مع --single-transaction للنسخ المتسق، واختبر الاسترجاع.
-- * الـ binlog بيديك point-in-time recovery.

-- نهاية الدرس 12
