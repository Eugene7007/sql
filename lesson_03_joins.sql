--INNER JOIN
SELECT e.name, d.name AS department
FROM employees e
INNER JOIN departments d ON e.department_id = d.id;


--LEFT JOIN
SELECT e.name, d.name AS department
FROM employees e
left JOIN departments d ON e.department_id = d.id;


--RIGHT JOIN
SELECT e.name, d.name AS department
FROM employees e
RIGHT JOIN departments d ON e.department_id = d.id;


--FULL JOIN
SELECT e.name, d.name AS department
FROM employees e
FULL JOIN departments d ON e.department_id = d.id;


--CROSS JOIN
SELECT e.name, d.name
FROM employees e
CROSS JOIN departments d;




--Сколько товаров и на какую сумму в каждом заказе
SELECT o.id AS order_id,
       COUNT(*) AS items_count,
       SUM(p.price * oi.quantity) AS order_sum
  FROM orders o
  JOIN order_items oi ON o.id = oi.order_id
  JOIN products p ON p.id = oi.product_id
 GROUP BY o.id
 ORDER BY o.id asc;

--Товары, которые никогда не продавались
SELECT p.id, p.name
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
WHERE oi.id IS NULL;

--Для каждого клиента вывести общую сумму всех покупок
SELECT 
  c.name AS customer,
  SUM(p.price * oi.quantity) AS total_spent
FROM customers c
JOIN orders o ON o.customer_id = c.id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
GROUP BY c.name
ORDER BY total_spent DESC;

--Показать топ 3 самых популярных товаров по количеству продаж
SELECT 
  p.name,
  SUM(oi.quantity) AS total_sold
FROM order_items oi
JOIN products p ON p.id = oi.product_id
GROUP BY p.name
ORDER BY total_sold DESC
LIMIT 3;

--Найти все заказы, где встречается конкретный товар
SELECT DISTINCT 
  o.id AS order_id,
  o.order_date,
  o.amount
FROM orders o
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON p.id = oi.product_id
WHERE p.name = 'Laptop'
ORDER BY o.id;

--Показать все заказы с именем сотрудника (если сотрудник — NULL, вывести No Employee) и именем клиента (если NULL — No Customer).
SELECT o.id AS order_id, 
       COALESCE(e.name, 'No Employee') AS employee,
       COALESCE(c.name, 'No Customer') AS customer,
       o.amount
FROM orders o
LEFT JOIN employees e ON o.employee_id = e.id
LEFT JOIN customers c ON o.customer_id = c.id
ORDER BY o.id;



