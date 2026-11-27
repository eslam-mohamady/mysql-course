-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 07: الـ Transactions ومستويات العزل
-- Transactions and Isolation
-- ==============================================================
-- COMMIT و ROLLBACK و SAVEPOINT، ومشاكل القراءة المتزامنة: dirty read و non-repeatable read و phantom.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- --------------------------------------------------------------
-- 1) START TRANSACTION / COMMIT / ROLLBACK
-- --------------------------------------------------------------

START TRANSACTION;

UPDATE employees SET salary = 18000 WHERE emp_id = 1;

SELECT salary FROM employees WHERE emp_id = 1;   -- 18000 (لسه مش متثبت)

ROLLBACK;   -- أو COMMIT;

SELECT salary FROM employees WHERE emp_id = 1;   -- رجع 15000

-- ملاحظة: جوه الـ transaction التغيير ظاهر لك بس. COMMIT بيثبته للكل، ROLLBACK بيمسحه.

-- --------------------------------------------------------------
-- 2) autocommit
-- --------------------------------------------------------------

SELECT @@autocommit;   -- 1 افتراضيًا

SET autocommit = 0;     -- كل أمر يفتح transaction لوحده
-- ... أوامر ...
COMMIT;

-- ملاحظة: مع autocommit = 1 كل أمر بيتثبت لوحده. في التطبيقات الأفضل تسيب autocommit وتفتح transaction صريحة.

-- --------------------------------------------------------------
-- 3) SAVEPOINT: رجوع جزئي
-- --------------------------------------------------------------

START TRANSACTION;

UPDATE employees SET salary = 20000 WHERE emp_id = 1;
SAVEPOINT sp1;

UPDATE employees SET salary = 25000 WHERE emp_id = 2;
ROLLBACK TO SAVEPOINT sp1;    -- التعديل التاني بس رجع

COMMIT;

-- --------------------------------------------------------------
-- 4) مستويات العزل
-- --------------------------------------------------------------

SELECT @@transaction_isolation;   -- REPEATABLE-READ (افتراضي MySQL)

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;

-- ملاحظة: الترتيب من الأقل للأكتر عزلًا: READ UNCOMMITTED ← READ COMMITTED ← REPEATABLE READ ← SERIALIZABLE. كل ما زاد العزل، قلّ التوازي.

-- --------------------------------------------------------------
-- 5) Dirty Read: قراءة حاجة مش متثبتة
-- --------------------------------------------------------------

-- Session A
SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
START TRANSACTION;
UPDATE employees SET salary = 20000 WHERE emp_id = 1;

-- Session B
SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SELECT salary FROM employees WHERE emp_id = 1;   -- 20000 (dirty)

-- Session A
ROLLBACK;   -- الرقم ده ما كانش حقيقي أبدًا

-- ملاحظة: بتحصل في READ UNCOMMITTED بس، وعشان كده مش مستخدمة عمليًا.

-- --------------------------------------------------------------
-- 6) Non-repeatable Read: نفس الاستعلام يطلع رقمين
-- --------------------------------------------------------------

-- Session A (READ COMMITTED)
START TRANSACTION;
SELECT salary FROM employees WHERE emp_id = 1;   -- 15000

-- Session B
START TRANSACTION;
UPDATE employees SET salary = 18000 WHERE emp_id = 1;
COMMIT;

-- Session A
SELECT salary FROM employees WHERE emp_id = 1;   -- 18000 (اتغيرت!)

-- ملاحظة: في REPEATABLE READ نفس القراءة بترجع نفس القيمة (snapshot من أول قراءة).

-- --------------------------------------------------------------
-- 7) Phantom Read و Gap Locks
-- --------------------------------------------------------------

-- Session A (REPEATABLE READ)
START TRANSACTION;
SELECT COUNT(*) FROM employees WHERE dept_id = 1;   -- 3

-- Session B
INSERT INTO employees (name, salary, dept_id) VALUES ('New', 9000, 1);
COMMIT;

-- Session A
SELECT COUNT(*) FROM employees WHERE dept_id = 1;   -- 3 (مش 4)

-- ملاحظة: REPEATABLE READ بيمنع الـ phantom في القراءة العادية بفضل MVCC، ولما تكتب في المدى ده بيستخدم gap locks: بيقفل المسافة بين الصفوف مش الصف بس.

-- --------------------------------------------------------------
-- 8) SELECT ... FOR UPDATE: اقفل الصف وانت بتقرأ
-- --------------------------------------------------------------

START TRANSACTION;

SELECT balance FROM accounts WHERE id = 1 FOR UPDATE;
-- دلوقتي أي session تانية هتستنى لحد ما تخلص

UPDATE accounts SET balance = balance - 200 WHERE id = 1;
COMMIT;

-- ملاحظة: ده الحل الصح لمنع الخصم المزدوج. FOR UPDATE بيقفل الصفوف، و LOCK IN SHARE MODE بيمنع الكتابة بس.

-- --------------------------------------------------------------
-- 9) Deadlocks: إزاي بتحصل وإزاي تتعامل
-- --------------------------------------------------------------

-- Session A
START TRANSACTION;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;

-- Session B (في نفس اللحظة، بالعكس)
START TRANSACTION;
UPDATE accounts SET balance = balance - 50 WHERE id = 2;
UPDATE accounts SET balance = balance + 50 WHERE id = 1;

-- ملاحظة: MySQL هيكتشف الـ deadlock ويرجع ERROR 1213 ويقتل transaction واحدة. العلاج: رتّب الوصول للصفوف بنفس الترتيب دايمًا، وخلّي الـ transaction قصيرة، وعمل retry للخطأ 1213 في الكود.

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * الـ transaction = كل الأوامر تنجح مع بعض أو ترجع مع بعض.
-- * COMMIT بيثبت، ROLLBACK بيمسح، SAVEPOINT بيرجع جزئيًا.
-- * REPEATABLE READ هو الافتراضي في MySQL وبيمنع dirty و non-repeatable reads.
-- * FOR UPDATE للأرقام اللي بتتغير، وترتيب الأقفال بيمنع الـ deadlock.

-- نهاية الدرس 07
