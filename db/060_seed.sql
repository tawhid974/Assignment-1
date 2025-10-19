-- Minimal seed data

-- Customers
INSERT INTO customers (id, email, password_hash, first_name, last_name, is_email_verified)
VALUES
  (gen_random_uuid(),'alice@example.com', crypt('password', gen_salt('bf')), 'Alice', 'Doe', true),
  (gen_random_uuid(),'bob@example.com',   crypt('password', gen_salt('bf')), 'Bob',   'Smith', false)
ON CONFLICT DO NOTHING;

-- Categories
INSERT INTO categories (id, slug, name, description)
VALUES
  (gen_random_uuid(), 'apparel', 'Apparel', 'Clothing and accessories'),
  (gen_random_uuid(), 'electronics', 'Electronics', 'Gadgets and devices')
ON CONFLICT DO NOTHING;

-- Products
INSERT INTO products (id, slug, title, description, price_cents, currency, is_published, published_at)
VALUES
  (gen_random_uuid(), 'tshirt-classic', 'Classic T-Shirt', '100% cotton t-shirt', 1999, 'USD', true, NOW()),
  (gen_random_uuid(), 'wireless-mouse', 'Wireless Mouse', 'Ergonomic 2.4G mouse', 2999, 'USD', true, NOW())
ON CONFLICT DO NOTHING;

-- Link categories to products (best-effort sample)
INSERT INTO product_categories (product_id, category_id)
SELECT p.id, c.id FROM products p CROSS JOIN LATERAL (
  SELECT id FROM categories WHERE slug IN ('apparel','electronics') ORDER BY slug LIMIT 1
) c
ON CONFLICT DO NOTHING;

-- Variants
INSERT INTO variants (id, product_id, sku, title, price_cents, inventory_quantity)
SELECT gen_random_uuid(), p.id, 'TSHIRT-CLSC', 'Default', 1999, 100 FROM products p WHERE slug = 'tshirt-classic'
ON CONFLICT DO NOTHING;

INSERT INTO variants (id, product_id, sku, title, price_cents, inventory_quantity)
SELECT gen_random_uuid(), p.id, 'MOUSE-WLS', 'Default', 2999, 50 FROM products p WHERE slug = 'wireless-mouse'
ON CONFLICT DO NOTHING;

-- A demo order with one item
WITH cust AS (
  SELECT id, email FROM customers ORDER BY created_at LIMIT 1
), addr AS (
  INSERT INTO addresses (id, customer_id, first_name, last_name, address_line1, city, postal_code, country_code)
  SELECT gen_random_uuid(), c.id, 'John', 'Doe', '123 Main St', 'Metropolis', '12345', 'US' FROM cust c
  RETURNING id, customer_id
), ord AS (
  INSERT INTO orders (id, customer_id, email, status, payment_status, currency, shipping_address_id, billing_address_id, placed_at)
  SELECT gen_random_uuid(), c.id, c.email, 'confirmed', 'authorized', 'USD', a.id, a.id, NOW() FROM cust c JOIN addr a ON a.customer_id = c.id
  RETURNING id
)
INSERT INTO order_items (id, order_id, product_id, variant_id, title, sku, quantity, unit_price_cents, total_price_cents)
SELECT gen_random_uuid(), o.id, p.id, v.id, p.title, v.sku, 1, v.price_cents, v.price_cents
FROM ord o
JOIN products p ON p.slug = 'tshirt-classic'
JOIN variants v ON v.product_id = p.id AND v.sku = 'TSHIRT-CLSC';
