--Соединение строк.
SELECT 'Hello ' || 'world';
SELECT CONCAT(name, ' ', position) AS full_name FROM employees e;


--Извлечение подстроки.
SELECT SUBSTRING('PostgreSQL', 1, 4);  -- 'Post'
SELECT LEFT('abcdef', 3);              -- 'abc'
SELECT RIGHT('abcdef', 2);             -- 'ef'


--Очистка и замена символов.
SELECT TRIM('  space  ');              -- 'space'
SELECT REPLACE('2025-10-29', '-', '/'); -- '2025/10/29'


--Регистр.
SELECT LOWER('HELLO');  -- 'hello'


--Агрегатные функции
SELECT COUNT(*), AVG(salary), MAX(salary)
FROM employees;


--Текущие дата и время.
SELECT NOW(), CURRENT_DATE, CURRENT_TIMESTAMP;


--Извлекают компоненты дат или разницу.
SELECT AGE('2025-10-29', '2000-04-12');  -- 25 years 6 mons 17 days
SELECT EXTRACT(YEAR FROM NOW());         -- 2025
SELECT DATE_PART('month', CURRENT_DATE); -- 10


--Форматирование даты или числа в строку.
SELECT TO_CHAR(NOW(), 'YYYY-MM-DD HH24:MI');
SELECT TO_CHAR(12345.678, '9,999.99');  -- '12,345.68'


--Возвращает первое не-NULL значение.
SELECT id, COALESCE(e.department_id, 22) AS dep from employees e;


--Если два значения равны — возвращает NULL.
SELECT NULLIF(10, 10);  -- NULL


--Округление
SELECT ROUND(123.456, 2);  -- 123.46
SELECT CEIL(9.1);          -- 10


--Генерация случайного числа.
SELECT ROUND(RANDOM() * 100);




SELECT 
  oi.order_id,
  p.name AS product,
  oi.quantity,
  (p.price * oi.quantity) AS total_price,
  RANK() OVER (
    PARTITION BY oi.order_id 
    ORDER BY p.price * oi.quantity DESC
  ) AS rank_in_order
FROM order_items oi
JOIN products p ON p.id = oi.product_id
ORDER BY oi.order_id, rank_in_order;


SELECT 
  oi.order_id,
  p.name AS product,
  SUM(p.price * oi.quantity) AS total_item_sum,
  SUM(SUM(p.price * oi.quantity)) OVER (PARTITION BY oi.order_id) AS total_order_sum,
  ROUND(
    100.0 * SUM(p.price * oi.quantity)
    / SUM(SUM(p.price * oi.quantity)) OVER (PARTITION BY oi.order_id),
    2
  ) AS percent_of_order
FROM order_items oi
JOIN products p ON p.id = oi.product_id
GROUP BY oi.order_id, p.name
ORDER BY oi.order_id, percent_of_order DESC;









