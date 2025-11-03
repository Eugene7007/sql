	

-- 1. Должно быть строгое понимание принципов последовательности выполнения запроса

--	FROM - определение источника данных
--	JOIN - объединение данных из нескольких таблиц на основе заданных условий
--	WHERE - фильтрация строк на основе заданных условий
--	GROUP BY - группировка строк по одному или нескольким столбцам
--	HAVING - фильтрация групп, созданных с помощью GROUP BY
--	SELECT - выбор столбцов и выражений для вывода
--	ORDER BY - сортировка результата
--	LIMIT/OFFSET - ограничение количества возвращаемых строк

-- 2. Уметь составлять простые запросы, задавать алиасы, выполнять арифметические операции и работы со строками
-- 3. Использовать популярные функции (CONCAT, UPPER, LOWER, COALESCE, NOW(), CURRENT_DATE, CURRENT_TIMESTAMP) 
-- 4. Уметь использовать агрегатные функции & GROUP BY & HAVING
-- 5. Применять CASE WHEN
-- 6. Работать с Joins (1 to 1, 1 to many, many to many)


-- ********************************************************************* --
SELECT  (2 + 2) AS arithmetic_operation, 'hello ' || 'world' AS introduction;



-- ********************************************************************* --
SELECT *
FROM employees e;



-- ********************************************************************* --
SELECT *, 'hello' AS random_column 
FROM employees e;



-- ********************************************************************* --
SELECT *
FROM employees e
WHERE salary BETWEEN 3000 AND 5000;



-- ********************************************************************* --
SELECT *, 
	CASE 
		WHEN e.salary BETWEEN 3000 AND 5000 THEN '20%'
		WHEN e.salary > 5000 THEN '35%'
		ELSE '7%' 
	END AS fine
FROM employees e;



-- ********************************************************************* --
SELECT upper(e.POSITION) AS position, count(e.name) AS counts 
FROM employees e
GROUP BY
	"position"
ORDER BY
	count(e.name) DESC;



-- ********************************************************************* --
SELECT e.id, concat(e."name", ' - ', e."position") AS employee, e.salary
FROM employees e;



-- ********************************************************************* --
SELECT e.id, e."name", e."position", e.salary, COALESCE(d."name", 'NO Department'), COALESCE(d."location", 'No Location')
FROM employees e
LEFT JOIN departments d ON
	e.department_id = d.id;



-- Подзапросы в SQL — это вложенные SELECT-запросы, заключенные в круглые скобки, 
-- которые выполняются внутри основного запроса для получения данных, используемых в нём. 
-- Они позволяют строить более сложные запросы, решая задачи, которые невозможно решить одним запросом.

-- Где могут использоваться:
-- SELECT
-- WHERE
-- FROM

-- Типы подзапросов:

-- Скалярный
-- ********************************************************************* --
SELECT *
FROM employees e
WHERE department_id IN (SELECT id FROM departments d );




SELECT name, salary
FROM employees
WHERE salary > (SELECT avg(salary) FROM employees);



SELECT name
FROM customers
WHERE id IN (SELECT customer_id FROM orders WHERE amount > 1000);



SELECT name FROM customers
WHERE EXISTS (SELECT 1 FROM orders WHERE orders.customer_id = customers.id);



-- Табличный
-- ********************************************************************* --
SELECT department, round(avg(salary), 2) AS avg_salary
FROM(
  SELECT e.id, e.name, e.salary, d.name AS department
	FROM employees e
	JOIN departments d ON d.id = e.department_id) sub
GROUP BY department;



-- Коррелированный подзапрос
-- ********************************************************************* --
EXPLAIN ANALYZE SELECT c.name,
       (SELECT count(*) 
       FROM orders o 
       WHERE o.customer_id = c.id) AS orders_count
FROM customers c
ORDER BY c.name;



EXPLAIN ANALYZE SELECT c.name, count(o.id) AS orders_count
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
GROUP BY c.name
ORDER BY c.name;



EXPLAIN ANALYZE SELECT e.name,
       (SELECT AVG(salary) FROM employees e2 WHERE e2.department_id = e.department_id) AS dept_avg
FROM employees e;



EXPLAIN ANALYZE SELECT name,
       salary,
       AVG(salary) OVER (PARTITION BY department_id) AS dept_avg
FROM employees;



-- Оконные функции в SQL — это специальные функции, которые позволяют выполнять вычисления над набором строк, 
-- связанных с текущей строкой, без группировки этих строк. В отличие от обычных агрегатных функций,
-- они возвращают вычисленное значение для каждой строки исходного набора, а не сворачивают строки в одну. 
-- Оконные функции часто используются для аналитических задач, таких как расчёт скользящих средних, нарастающих итогов, 
-- ранжирования и других вычислений, которые упрощают запросы и повышают их производительность. 

-- <function>() OVER (
-- 	   [PARTITION BY <expression>]
--     [ORDER BY <expression>]
--     [ROWS|RANGE BETWEEN <frame_start> AND <frame_end>]
--)


EXPLAIN ANALYZE SELECT department_id, AVG(salary)
FROM employees
GROUP BY department_id;



EXPLAIN ANALYZE SELECT
  name,
  department_id,
  salary,
  AVG(salary) OVER (PARTITION BY department_id) AS dept_avg
FROM employees;




SELECT
  department_id,
  name,
  salary,
  RANK()       OVER (PARTITION BY department_id ORDER BY salary DESC) AS rank_in_dept,
  ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY salary DESC) AS row_num,
  DENSE_RANK() OVER (PARTITION BY department_id ORDER BY salary DESC) AS dense_rank
FROM employees;

