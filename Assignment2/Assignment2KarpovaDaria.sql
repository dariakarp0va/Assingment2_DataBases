Explain analyse
Select
    c.name,
    c.surname,
    c.email,
    p.product_category,
    (select COUNT(*)
     from opt_orders o_count
     where o_count.client_id = c.id
       and o_count.order_date >= '2023-01-01'
       and o_count.order_date <= '2023-12-31') AS orders_in_2023,
    (select MAX(o_last.order_date)
     from opt_orders o_last
     where o_last.client_id = c.id) AS absolute_last_order_date
from opt_clients c
join opt_orders o ON c.id = o.client_id
join opt_products p ON o.product_id = p.product_id
Where c.status = 'active'
  and  p.product_category IN ('Category1', 'Category3')
  and (select COUNT(*)
     from opt_orders o_count
     where o_count.client_id = c.id
       and o_count.order_date >= '2023-01-01'
       and o_count.order_date <= '2023-12-31') >= 10
group by c.id, c.name, c.surname, c.email, p.product_category
order by orders_in_2023 desc, absolute_last_order_date desc;

CREATE INDEX IF NOT EXISTS idx_opt_orders_order_date
    ON opt_orders(order_date);

CREATE INDEX IF NOT EXISTS idx_opt_orders_product_id
    ON opt_orders(product_id);

CREATE INDEX IF NOT EXISTS idx_opt_orders_client_id
    ON opt_orders(client_id);




explain analyse
with clientInfo as (
    SELECT
    opt_clients.name,
    opt_clients.surname,
    opt_clients.email,
    orders.product_id,
    opt_clients.status,
    COUNT(*) over (partition by orders.client_id) as orders_in_2023,
    MAX(orders.order_date) over (partition by orders.client_id) as absolute_last_order_date
    FROM opt_orders orders
    join opt_clients on orders.client_id = opt_clients.id
    WHERE  orders.order_date >= '2023-01-01' AND orders.order_date <= '2023-12-31'

),
Joins as (
    SELECT
    orders_in_2023,
    absolute_last_order_date,
    clientInfo.name,
    clientInfo.surname,
    clientInfo.email,
    opt_products.product_category
    from clientInfo
    join opt_products on opt_products.product_id = clientInfo.product_id
    where clientInfo.status = 'active' and opt_products.product_category IN ('Category1', 'Category3')
)


select
       name,
       surname,
       email,
       product_category,
       orders_in_2023,
       absolute_last_order_date
from Joins
where orders_in_2023 >= 10
group by orders_in_2023, absolute_last_order_date, name, surname, email, product_category
order by orders_in_2023 desc, absolute_last_order_date desc;

Set enable_seqscan  = OFF;
Set enable_nestloop  = ON;
Explain analyse
Select
    c.name,
    c.surname,
    c.email,
    p.product_category,
    (select COUNT(*)
     from opt_orders o_count
     where o_count.client_id = c.id
       and o_count.order_date >= '2023-01-01'
       and o_count.order_date <= '2023-12-31') AS orders_in_2023,
    (select MAX(o_last.order_date)
     from opt_orders o_last
     where o_last.client_id = c.id) AS absolute_last_order_date
from opt_clients c
join opt_orders o ON c.id = o.client_id
join opt_products p ON o.product_id = p.product_id
Where c.status = 'active'
  and  p.product_category IN ('Category1', 'Category3')
  and (select COUNT(*)
     from opt_orders o_count
     where o_count.client_id = c.id
       and o_count.order_date >= '2023-01-01'
       and o_count.order_date <= '2023-12-31') >= 10
group by c.id, c.name, c.surname, c.email, p.product_category
order by orders_in_2023 desc, absolute_last_order_date desc;






