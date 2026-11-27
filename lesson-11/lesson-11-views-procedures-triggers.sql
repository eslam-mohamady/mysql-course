-- ==============================================================
-- كورس MySQL من الصفر للاحتراف — الدرس 11: الـ Views والـ Procedures والـ Triggers
-- Views, Procedures and Triggers
-- ==============================================================
-- تبسيط الاستعلامات المتكررة، منطق جوه قاعدة البيانات، وتسجيل التغييرات تلقائيًا.
--
-- المتطلبات: نفّذ 00-setup.sql الأول (قاعدة بيانات company).
-- ==============================================================

-- --------------------------------------------------------------
-- 1) CREATE VIEW: استعلام باسم
-- --------------------------------------------------------------

CREATE VIEW v_emp AS
SELECT e.emp_id, e.name, d.dept_name, e.salary
FROM employees e
JOIN departments d ON d.dept_id = e.dept_id;

SELECT * FROM v_emp WHERE dept_name = 'IT';

SHOW CREATE VIEW v_emp;
DROP VIEW v_emp;

-- ملاحظة: الـ view مش بيخزّن بيانات، هو استعلام متحفظ باسم. مناسب للاستعلامات المتكررة ولتبسيط الشكل.

-- --------------------------------------------------------------
-- 2) View للأمان
-- --------------------------------------------------------------

CREATE VIEW v_emp_public AS
SELECT emp_id, name, dept_name
FROM v_emp;

GRANT SELECT ON v_emp_public TO 'hr_user'@'%';

-- ملاحظة: بتدّي صلاحية على الـ view مش على الجدول، فالموظف مش هيشوف salary خالص.

-- --------------------------------------------------------------
-- 3) WITH CHECK OPTION
-- --------------------------------------------------------------

CREATE VIEW v_it_employees AS
SELECT emp_id, name, salary, dept_id
FROM employees
WHERE dept_id = 1
WITH CHECK OPTION;

-- ملاحظة: WITH CHECK OPTION بتمنع إدخال أو تعديل صف بحيث يخرج عن شرط الـ view.

-- --------------------------------------------------------------
-- 4) Materialized View في MySQL
-- --------------------------------------------------------------

-- MySQL مفيش فيها materialized views
-- البديل: جدول ملخص + EVENT بيحدّثه
CREATE TABLE dept_stats (
  dept_id     INT PRIMARY KEY,
  employees   INT NOT NULL,
  avg_salary  DECIMAL(10,2) NOT NULL,
  refreshed_at DATETIME NOT NULL
);

CREATE EVENT ev_refresh_dept_stats
ON SCHEDULE EVERY 1 HOUR
-- DO
  REPLACE INTO dept_stats
  SELECT dept_id, COUNT(*), ROUND(AVG(salary),2), NOW()
  FROM employees
  GROUP BY dept_id;

-- ملاحظة: لازم تشغّل الـ EVENT SCHEDULER الأول (SET GLOBAL event_scheduler = ON).

-- --------------------------------------------------------------
-- 5) Stored Procedure
-- --------------------------------------------------------------

DELIMITER $$

CREATE PROCEDURE add_employee (
  IN  p_name   VARCHAR(100),
  IN  p_salary DECIMAL(10,2),
  IN  p_dept   INT,
  OUT p_id     INT
)
BEGIN
  INSERT INTO employees (name, salary, dept_id)
  VALUES (p_name, p_salary, p_dept);

  SET p_id = LAST_INSERT_ID();
END$$

DELIMITER ;

CALL add_employee('Hala', 7500, 2, @new_id);
SELECT @new_id;

-- ملاحظة: DELIMITER بيغيّر فاصل الأوامر عشان الجسم فيه فاصلة منقوطة. IN للإدخال، OUT للإرجاع، INOUT للاتنين.

-- --------------------------------------------------------------
-- 6) المتغيرات والتحكم في التدفق
-- --------------------------------------------------------------

DELIMITER $$

CREATE PROCEDURE dept_report (IN p_dept INT)
BEGIN
  DECLARE v_count INT;
  DECLARE v_avg   DECIMAL(10,2);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SELECT 'failed' AS status;
  END;

  START TRANSACTION;

  SELECT COUNT(*), ROUND(AVG(salary),2)
    INTO v_count, v_avg
  FROM employees
  WHERE dept_id = p_dept;

  IF v_count > 0 THEN
    SELECT p_dept AS dept_id, v_count AS employees, v_avg AS avg_salary;
  ELSE
    SELECT 'no employees' AS message;
  END IF;

  COMMIT;
END$$

DELIMITER ;

-- ملاحظة: الـ handler بيمسك الأخطاء جوه الـ procedure. EXIT معناها اخرج، CONTINUE معناها كمّل.

-- --------------------------------------------------------------
-- 7) Function و Procedure
-- --------------------------------------------------------------

DELIMITER $$

CREATE FUNCTION annual_salary (p_salary DECIMAL(10,2))
-- RETURNS DECIMAL(12,2)
-- DETERMINISTIC
BEGIN
  RETURN p_salary * 12;
END$$

DELIMITER ;

SELECT name, annual_salary(salary) AS annual FROM employees;

-- ملاحظة: الدالة بترجع قيمة واحدة وبتستخدم جوه SELECT. الـ procedure بتنفّذ خطوات وممكن ترجع أكتر من نتيجة. الدالة محتاجة DETERMINISTIC أو READS SQL DATA.

-- --------------------------------------------------------------
-- 8) Trigger: تسجيل تلقائي للتغييرات
-- --------------------------------------------------------------

CREATE TABLE employee_audit (
  audit_id   INT AUTO_INCREMENT PRIMARY KEY,
  emp_id     INT NOT NULL,
  old_salary DECIMAL(10,2),
  new_salary DECIMAL(10,2),
  changed_at DATETIME NOT NULL
);

DELIMITER $$

CREATE TRIGGER trg_emp_audit
-- AFTER UPDATE ON employees
-- FOR EACH ROW
BEGIN
  IF OLD.salary <> NEW.salary THEN
    INSERT INTO employee_audit (emp_id, old_salary, new_salary, changed_at)
    VALUES (OLD.emp_id, OLD.salary, NEW.salary, NOW());
  END IF;
END$$

DELIMITER ;

SHOW TRIGGERS;

-- ملاحظة: OLD و NEW متاحين في trigger الـ UPDATE. trigger الـ INSERT بيستخدم NEW بس، والـ DELETE بيستخدم OLD.

-- --------------------------------------------------------------
-- 9) مخاطر الـ Triggers و Events
-- --------------------------------------------------------------

-- trigger جوه trigger بيصعّب التتبع، والمنطق المخفي بيفاجئ الفريق
-- الأفضل: منطق واضح في التطبيق، والـ trigger للأمور اللي مينفعش تفوت (audit)

SHOW EVENTS;
SET GLOBAL event_scheduler = ON;
DROP TRIGGER trg_emp_audit;

-- ملاحظة: الـ trigger مفيد للـ audit والـ constraints اللي مينفعش تتخطى، ومضر لو بقى فيه منطق أعمال كتير مخفي.

-- --------------------------------------------------------------
-- خلاصة الدرس
-- --------------------------------------------------------------
-- * الـ view بيبسّط الاستعلامات وبيدّي صلاحية محدودة.
-- * الـ procedure للخطوات المتعددة، والـ function لحساب قيمة واحدة.
-- * الـ trigger للتسجيل التلقائي، وبحرص.
-- * MySQL مفيهاش materialized view، البديل جدول ملخص + EVENT.

-- نهاية الدرس 11
