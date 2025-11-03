BEGIN;
TRUNCATE TABLE departments RESTART IDENTITY CASCADE;
INSERT INTO departments(name, location)
SELECT
  'Department ' || gs AS name,
  (ARRAY['New York','London','Berlin','Paris','Moscow','Tokyo','Sydney','Toronto','Madrid','Milan'])[ (gs % 10) + 1 ] AS location
FROM generate_series(1, :DEPTS) gs;
COMMIT;

BEGIN;
TRUNCATE TABLE products RESTART IDENTITY CASCADE;
INSERT INTO products(name, price)
SELECT
  'Product ' || gs AS name,
  ( (random() * 990) + 10 )::numeric(10,2) AS price  -- price from 10.00 to 1000.00
FROM generate_series(1, :PRODS) gs;
COMMIT;

BEGIN;
TRUNCATE TABLE employees RESTART IDENTITY CASCADE;
-- We'll create some managers (top 100) and others will reference them
INSERT INTO employees (name, position, salary, department_id, manager_id)
SELECT
  'Employee ' || gs AS name,
  (ARRAY['Developer','Team Lead','Manager','Analyst','Support','Intern'])[ (gs % 6) + 1 ] AS position,
  CASE WHEN gs % 10 = 0 THEN NULL ELSE (4000 + (random() * 12000))::numeric(10,2) END AS salary,
  ((gs % :DEPTS) + 1)::int AS department_id,
  CASE
    WHEN gs <= 100 THEN NULL
    ELSE ((1 + (gs % 100))::int)  -- managers are ids 1..100
  END AS manager_id
FROM generate_series(1, :EMPS) gs;
COMMIT;

BEGIN;
TRUNCATE TABLE customers RESTART IDENTITY CASCADE;
INSERT INTO customers(name, city)
SELECT
  'Customer ' || gs AS name,
  (ARRAY['New York','Berlin','Paris','Minsk','London','Madrid','Rome','Kiev','Almaty','Tashkent'])[ (gs % 10) + 1 ] AS city
FROM generate_series(1, :CUST) gs;
COMMIT;


BEGIN;
TRUNCATE TABLE orders RESTART IDENTITY CASCADE;
-- Generate orders with some NULL employee_id and some NULL customer_id
INSERT INTO orders(order_date, amount, employee_id, customer_id)
SELECT
  (current_date - ( (random()*3650)::int ) )::date AS order_date,  -- in last ~10 years
  CASE WHEN (random() < 0.02) THEN NULL ELSE ((random() * 5000)::numeric(10,2)) END AS amount,
  -- ~10% of orders have NULL employee (simulate online orders)
  CASE WHEN random() < 0.10 THEN NULL ELSE ((1 + ( (gs % :EMPS )::int ))::int) END AS employee_id,
  -- pick a random customer or NULL with a small probability
  CASE WHEN random() < 0.005 THEN NULL ELSE ((1 + ( ( (gs * 37) % :CUST )::int ))::int) END AS customer_id
FROM generate_series(1, :ORDERS) gs;
COMMIT;

BEGIN;
TRUNCATE TABLE order_items RESTART IDENTITY CASCADE;
INSERT INTO order_items(order_id, product_id, quantity)
SELECT
  1 + ((gs * 13) % :ORDERS) AS order_id,
  1 + ((gs * 97) % :PRODS) AS product_id,
  (1 + (random()*4))::int AS quantity
FROM generate_series(1, :OI) gs;
COMMIT;