
COPY staging.customers
TO '/tmp/olist_exports/customers.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY staging.geolocation
TO '/tmp/olist_exports/geolocation.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY staging.order_items
TO '/tmp/olist_exports/order_items.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY staging.order_payments
TO '/tmp/olist_exports/order_payments.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY staging.order_reviews
TO '/tmp/olist_exports/order_reviews.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY staging.orders
TO '/tmp/olist_exports/orders.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY staging.products
TO '/tmp/olist_exports/products.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY staging.sellers
TO '/tmp/olist_exports/sellers.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

COPY staging.category_translation
TO '/tmp/olist_exports/category_translation.csv'
WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');
