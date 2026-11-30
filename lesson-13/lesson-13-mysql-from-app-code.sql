-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 13: MySQL من كود التطبيق
-- MySQL from Application Code
-- ==============================================================
-- الاتصال والـ pooling، الاستعلامات المُعاملة (parameterized)، المعاملات من الكود، والقراءة على دفعات.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- --------------------------------------------------------------
-- 1) الاتصال: إعدادات في متغيرات بيئة
-- --------------------------------------------------------------

-- DB_HOST=db.internal
-- DB_PORT=3306
-- DB_USER=app_user
-- DB_PASSWORD=...        # في secret manager مش في الكود
-- DB_NAME=company
-- DB_POOL_SIZE=10
-- DB_CONNECT_TIMEOUT=5

-- ملاحظة: خلي الإعدادات بره الكود. عدد الاتصالات في الـ pool ميزانه: قليل جدًا = انتظار، كتير جدًا = ضغط على السيرفر.

-- --------------------------------------------------------------
-- 2) Parameterized Queries: تمنع SQL Injection
-- --------------------------------------------------------------

-- غلط تمامًا: تركيب النص
-- $sql = "SELECT * FROM users WHERE name = '" . $input . "'";

-- صح: placeholders
-- $stmt = $pdo->prepare('SELECT * FROM users WHERE name = ?');
-- $stmt->execute([$input]);
-- $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

-- ملاحظة: الـ placeholders بتفصل الكود عن البيانات، فأي input بيتعامل كقيمة مش كأمر. استخدمها في كل استعلام فيه متغير.

-- --------------------------------------------------------------
-- 3) نفس الحاجة في Laravel
-- --------------------------------------------------------------

-- // Query Builder: bindings تلقائية
-- $emps = DB::table('employees')
-- ->where('dept_id', $deptId)
-- ->where('salary', '>', 10000)
-- ->orderByDesc('salary')
-- ->get();

-- // Raw مع bindings
-- $rows = DB::select(
-- 'SELECT name, salary FROM employees WHERE dept_id = ?',
-- [$deptId]
-- );

-- // Eloquent
-- $emps = Employee::where('dept_id', $deptId)->get();

-- ملاحظة: Laravel بيعمل binding تلقائي في where و select. لو كتبت DB::raw بـ string متجمّع بنفسك، انت اللي مسؤول عن الـ bindings.

-- --------------------------------------------------------------
-- 4) المعاملات من الكود
-- --------------------------------------------------------------

-- $pdo->beginTransaction();
-- try {
-- $pdo->prepare('UPDATE accounts SET balance = balance - ? WHERE id = ?')
-- ->execute([$amount, $fromId]);
-- $pdo->prepare('UPDATE accounts SET balance = balance + ? WHERE id = ?')
-- ->execute([$amount, $toId]);
-- $pdo->commit();
-- } catch (Throwable $e) {
-- $pdo->rollBack();
-- throw $e;
-- }

-- ملاحظة: نفس الفكرة في Laravel: DB::transaction(function () { ... }); والـ rollback تلقائي لو حصل exception.

-- --------------------------------------------------------------
-- 5) Retry على الأخطاء المتوقعة (deadlock / lock wait)
-- --------------------------------------------------------------

-- // Laravel: 3 محاولات
-- DB::transaction(function () use ($amount, $fromId, $toId) {
-- DB::table('accounts')->where('id', $fromId)->decrement('balance', $amount);
-- DB::table('accounts')->where('id', $toId)->increment('balance', $amount);
-- }, 3);

-- // PDO: لفة retry يدوية
-- for ($attempt = 1; $attempt <= 3; $attempt++) {
-- try { /* transaction */ break; }
-- catch (PDOException $e) {
--         if ($e->errorInfo[1] !== 1213) throw $e;   // 1213 = deadlock
--         usleep(100000 * $attempt);
--     }
-- }

-- ملاحظة: deadlock مش خطأ في الكود بالضرورة، هو نتيجة تزامن. أعِد المحاولة، بس متعملش retry لعملية غير آمنة التكرار (زي الدفع) من غير idempotency.

-- --------------------------------------------------------------
-- 6) قراءة النتائج الكبيرة على دفعات
-- --------------------------------------------------------------

-- // Laravel: chunkById
-- DB::table('employees')->orderBy('emp_id')->chunkById(1000, function ($rows) {
-- foreach ($rows as $row) { /* ... */ }
-- });

-- // PDO: cursor بدل تحميل الكل
-- $stmt = $pdo->prepare('SELECT * FROM orders WHERE order_date >= ?');
-- $stmt->execute(['2026-01-01']);
-- while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) { /* ... */ }

-- ملاحظة: SELECT * على جدول كبير وترجّعه كله في الذاكرة = Out of memory. الدفعات (chunk) أو الـ cursor هي الحل.

-- --------------------------------------------------------------
-- 7) ORM ولا SQL خام
-- --------------------------------------------------------------

-- ORM: سريع في الكتابة، واضح للعلاقات
-- Employee::with('department')->where('dept_id', 1)->get();

-- SQL خام: للتقارير الثقيلة والدقة في الخطة
SELECT d.dept_name, COUNT(*) AS employees, ROUND(AVG(e.salary)) AS avg_salary
FROM employees e
JOIN departments d ON d.dept_id = e.dept_id
GROUP BY d.dept_name;

-- ملاحظة: ORM ممتاز للـ CRUD والعلاقات، والـ SQL الخام أفضل للتقارير. خد بالك من N+1: استخدم with() / eager loading.

-- --------------------------------------------------------------
-- 8) الهجرات والمراقبة
-- --------------------------------------------------------------

-- migrations: نفس الـ DDL تحت إصدار في git
-- php artisan make:migration create_orders_table
-- php artisan migrate

-- مراقبة الاستعلامات البطيئة
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 1;
SHOW VARIABLES LIKE 'slow_query_log_file';

SHOW FULL PROCESSLIST;

-- ملاحظة: الهجرات بتخلي تغييرات الهيكل قابلة للتكرار على كل بيئة. والـ slow query log هو أول حاجة تفتحها لما الأداء يسوء.

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * الإعدادات في متغيرات بيئة، والاتصالات في pool بحجم معقول.
-- * Parameterized queries في كل استعلام فيه متغير.
-- * المعاملات من الكود + retry للأخطاء المتوقعة.
-- * دفعات للقراءة الكبيرة، و slow query log للمراقبة.

-- نهاية الدرس 13
