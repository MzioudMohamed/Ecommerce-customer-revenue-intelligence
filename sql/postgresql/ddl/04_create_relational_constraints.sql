
-- =====================================================
-- RELATIONAL CONSTRAINTS
-- =====================================================

-- PRIMARY KEYS

ALTER TABLE clean.customers
ADD CONSTRAINT pk_customers PRIMARY KEY (customer_id);

ALTER TABLE clean.orders
ADD CONSTRAINT pk_orders PRIMARY KEY (order_id);

ALTER TABLE clean.order_items
ADD CONSTRAINT pk_order_items
PRIMARY KEY (order_id, order_item_id);

ALTER TABLE clean.order_payments
ADD CONSTRAINT pk_order_payments
PRIMARY KEY (order_id, payment_sequential);

ALTER TABLE clean.products
ADD CONSTRAINT pk_products PRIMARY KEY (product_id);

ALTER TABLE clean.sellers
ADD CONSTRAINT pk_sellers PRIMARY KEY (seller_id);

ALTER TABLE clean.category_translation
ADD CONSTRAINT pk_category_translation
PRIMARY KEY (product_category_name);


-- FOREIGN KEYS

ALTER TABLE clean.orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id)
REFERENCES clean.customers(customer_id);

ALTER TABLE clean.order_items
ADD CONSTRAINT fk_order_items_orders
FOREIGN KEY (order_id)
REFERENCES clean.orders(order_id);

ALTER TABLE clean.order_items
ADD CONSTRAINT fk_order_items_products
FOREIGN KEY (product_id)
REFERENCES clean.products(product_id);

ALTER TABLE clean.order_items
ADD CONSTRAINT fk_order_items_sellers
FOREIGN KEY (seller_id)
REFERENCES clean.sellers(seller_id);

ALTER TABLE clean.order_payments
ADD CONSTRAINT fk_order_payments_orders
FOREIGN KEY (order_id)
REFERENCES clean.orders(order_id);

ALTER TABLE clean.order_reviews
ADD CONSTRAINT fk_order_reviews_orders
FOREIGN KEY (order_id)
REFERENCES clean.orders(order_id);
