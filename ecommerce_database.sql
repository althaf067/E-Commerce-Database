-- ============================================================
--  PROJECT 3: E-COMMERCE DATABASE SYSTEM
--  Description: Products, orders, customers, reviews, coupons
-- ============================================================

DROP TABLE IF EXISTS reviews           CASCADE;
DROP TABLE IF EXISTS order_items       CASCADE;
DROP TABLE IF EXISTS orders            CASCADE;
DROP TABLE IF EXISTS coupon_usage      CASCADE;
DROP TABLE IF EXISTS coupons           CASCADE;
DROP TABLE IF EXISTS cart_items        CASCADE;
DROP TABLE IF EXISTS carts             CASCADE;
DROP TABLE IF EXISTS product_images    CASCADE;
DROP TABLE IF EXISTS product_variants  CASCADE;
DROP TABLE IF EXISTS products          CASCADE;
DROP TABLE IF EXISTS categories        CASCADE;
DROP TABLE IF EXISTS addresses         CASCADE;
DROP TABLE IF EXISTS customers         CASCADE;
DROP TABLE IF EXISTS sellers           CASCADE;

-- ─────────────────────────────────────────────
--  TABLES
-- ─────────────────────────────────────────────

CREATE TABLE sellers (
    seller_id     SERIAL PRIMARY KEY,
    business_name VARCHAR(150) NOT NULL,
    email         VARCHAR(100) UNIQUE NOT NULL,
    phone         VARCHAR(20),
    rating        NUMERIC(3,2) DEFAULT 5.00 CHECK (rating BETWEEN 1 AND 5),
    joined_date   DATE DEFAULT CURRENT_DATE,
    verified      BOOLEAN DEFAULT FALSE
);

CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    name          VARCHAR(80) NOT NULL,
    parent_id     INT REFERENCES categories(category_id),
    slug          VARCHAR(80) UNIQUE
);

CREATE TABLE products (
    product_id    SERIAL PRIMARY KEY,
    seller_id     INT NOT NULL REFERENCES sellers(seller_id),
    category_id   INT REFERENCES categories(category_id),
    name          VARCHAR(255) NOT NULL,
    description   TEXT,
    base_price    NUMERIC(10,2) NOT NULL CHECK (base_price >= 0),
    discount_pct  NUMERIC(5,2) DEFAULT 0 CHECK (discount_pct BETWEEN 0 AND 100),
    sku           VARCHAR(60) UNIQUE,
    stock         INT DEFAULT 0,
    weight_kg     NUMERIC(6,3),
    is_active     BOOLEAN DEFAULT TRUE,
    created_at    TIMESTAMP DEFAULT NOW()
);

CREATE TABLE product_variants (
    variant_id    SERIAL PRIMARY KEY,
    product_id    INT NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
    size          VARCHAR(20),
    color         VARCHAR(40),
    extra_price   NUMERIC(8,2) DEFAULT 0,
    stock         INT DEFAULT 0
);

CREATE TABLE product_images (
    image_id    SERIAL PRIMARY KEY,
    product_id  INT NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
    url         VARCHAR(300) NOT NULL,
    is_primary  BOOLEAN DEFAULT FALSE
);

CREATE TABLE customers (
    customer_id  SERIAL PRIMARY KEY,
    first_name   VARCHAR(60) NOT NULL,
    last_name    VARCHAR(60) NOT NULL,
    email        VARCHAR(100) UNIQUE NOT NULL,
    phone        VARCHAR(20),
    dob          DATE,
    gender       CHAR(1),
    joined_date  DATE DEFAULT CURRENT_DATE,
    loyalty_pts  INT DEFAULT 0,
    is_active    BOOLEAN DEFAULT TRUE
);

CREATE TABLE addresses (
    address_id    SERIAL PRIMARY KEY,
    customer_id   INT NOT NULL REFERENCES customers(customer_id),
    label         VARCHAR(30) DEFAULT 'Home',
    street        TEXT NOT NULL,
    city          VARCHAR(80),
    state         VARCHAR(80),
    zip           VARCHAR(20),
    country       VARCHAR(60) DEFAULT 'India',
    is_default    BOOLEAN DEFAULT FALSE
);

CREATE TABLE coupons (
    coupon_id     SERIAL PRIMARY KEY,
    code          VARCHAR(30) UNIQUE NOT NULL,
    discount_type VARCHAR(20) CHECK (discount_type IN ('Percent','Fixed')),
    discount_val  NUMERIC(8,2) NOT NULL,
    min_order     NUMERIC(10,2) DEFAULT 0,
    max_uses      INT,
    uses_so_far   INT DEFAULT 0,
    valid_from    DATE NOT NULL,
    valid_until   DATE NOT NULL,
    is_active     BOOLEAN DEFAULT TRUE
);

CREATE TABLE carts (
    cart_id      SERIAL PRIMARY KEY,
    customer_id  INT NOT NULL REFERENCES customers(customer_id),
    created_at   TIMESTAMP DEFAULT NOW(),
    updated_at   TIMESTAMP DEFAULT NOW()
);

CREATE TABLE cart_items (
    cart_item_id  SERIAL PRIMARY KEY,
    cart_id       INT NOT NULL REFERENCES carts(cart_id) ON DELETE CASCADE,
    product_id    INT NOT NULL REFERENCES products(product_id),
    variant_id    INT REFERENCES product_variants(variant_id),
    qty           INT NOT NULL DEFAULT 1 CHECK (qty > 0)
);

CREATE TABLE orders (
    order_id       SERIAL PRIMARY KEY,
    customer_id    INT NOT NULL REFERENCES customers(customer_id),
    address_id     INT REFERENCES addresses(address_id),
    coupon_id      INT REFERENCES coupons(coupon_id),
    order_date     TIMESTAMP DEFAULT NOW(),
    status         VARCHAR(30) DEFAULT 'Pending'
                      CHECK (status IN ('Pending','Confirmed','Processing','Shipped','Delivered','Cancelled','Returned')),
    payment_method VARCHAR(30),
    payment_status VARCHAR(20) DEFAULT 'Unpaid'
                      CHECK (payment_status IN ('Unpaid','Paid','Refunded')),
    subtotal       NUMERIC(12,2) NOT NULL,
    discount_amt   NUMERIC(12,2) DEFAULT 0,
    shipping_fee   NUMERIC(8,2) DEFAULT 0,
    tax_amt        NUMERIC(8,2) DEFAULT 0,
    total_amount   NUMERIC(12,2) NOT NULL,
    notes          TEXT
);

CREATE TABLE order_items (
    item_id     SERIAL PRIMARY KEY,
    order_id    INT NOT NULL REFERENCES orders(order_id),
    product_id  INT NOT NULL REFERENCES products(product_id),
    variant_id  INT REFERENCES product_variants(variant_id),
    qty         INT NOT NULL CHECK (qty > 0),
    unit_price  NUMERIC(10,2) NOT NULL,
    discount    NUMERIC(8,2) DEFAULT 0
);

CREATE TABLE coupon_usage (
    usage_id    SERIAL PRIMARY KEY,
    coupon_id   INT NOT NULL REFERENCES coupons(coupon_id),
    customer_id INT NOT NULL REFERENCES customers(customer_id),
    order_id    INT NOT NULL REFERENCES orders(order_id),
    used_at     TIMESTAMP DEFAULT NOW()
);

CREATE TABLE reviews (
    review_id   SERIAL PRIMARY KEY,
    product_id  INT NOT NULL REFERENCES products(product_id),
    customer_id INT NOT NULL REFERENCES customers(customer_id),
    order_id    INT REFERENCES orders(order_id),
    rating      INT CHECK (rating BETWEEN 1 AND 5),
    title       VARCHAR(200),
    body        TEXT,
    verified    BOOLEAN DEFAULT FALSE,
    created_at  TIMESTAMP DEFAULT NOW()
);

-- ─────────────────────────────────────────────
--  INDEXES
-- ─────────────────────────────────────────────

CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_seller   ON products(seller_id);
CREATE INDEX idx_orders_customer   ON orders(customer_id);
CREATE INDEX idx_orders_status     ON orders(status);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_reviews_product   ON reviews(product_id);

-- ─────────────────────────────────────────────
--  SAMPLE DATA
-- ─────────────────────────────────────────────

INSERT INTO sellers (business_name,email,phone,rating,verified) VALUES
('TechZone India',    'techzone@shop.in',  '+91-9111111111',4.8,TRUE),
('FashionHub',        'fashion@shop.in',   '+91-9222222222',4.5,TRUE),
('HomeDecor Plus',    'homedecor@shop.in', '+91-9333333333',4.2,TRUE),
('BookWorld',         'books@shop.in',     '+91-9444444444',4.9,TRUE),
('SportsMart',        'sports@shop.in',    '+91-9555555555',4.6,TRUE);

INSERT INTO categories (name, slug, parent_id) VALUES
('Electronics',   'electronics',  NULL),
('Clothing',      'clothing',     NULL),
('Home & Kitchen','home-kitchen', NULL),
('Books',         'books',        NULL),
('Sports',        'sports',       NULL),
('Mobiles',       'mobiles',      1),
('Laptops',       'laptops',      1),
('Men''s Fashion','mens-fashion', 2),
('Women''s Fashion','womens-fashion',2);

INSERT INTO products (seller_id,category_id,name,description,base_price,discount_pct,sku,stock,weight_kg) VALUES
(1,6,'Samsung Galaxy S24','Latest flagship smartphone',74999,10,'SGS24-BLK',150,0.170),
(1,7,'Dell Inspiron 15',  '15.6" FHD laptop i5 12th gen',62999,15,'DELL-I15-512',80,1.8),
(2,8,'Levi''s 501 Jeans', 'Classic straight fit jeans',2999,20,'LVS-501-32BLK',200,0.5),
(2,9,'Nike Air Max Women','Comfortable running shoes',8499,10,'NIKE-AIR-W-7',120,0.6),
(3,3,'Prestige Cooker 5L','Stainless steel pressure cooker',1999,5,'PRES-5L',300,1.2),
(4,4,'Clean Code',        'Robert C. Martin - programming',599, 0,'CLEAN-CODE',500,0.4),
(5,5,'Yonex Badminton Set','2 rackets + 6 shuttlecocks',1299,10,'YONEX-SET-B',180,0.8);

INSERT INTO product_variants (product_id,size,color,extra_price,stock) VALUES
(1,NULL,'Black',   0,    60),
(1,NULL,'Silver',  0,    50),
(1,NULL,'Gold',    500,  40),
(3,'30','Black',   0,    40),
(3,'32','Black',   0,    80),
(3,'34','Blue',    0,    80),
(4,'6', 'White',   0,    30),
(4,'7', 'White',   0,    40),
(4,'8', 'Pink',    200,  50);

INSERT INTO customers (first_name,last_name,email,phone,loyalty_pts) VALUES
('Kiran',    'Reddy',    'kiran.r@mail.com',   '+91-7001001001',250),
('Pooja',    'Sharma',   'pooja.s@mail.com',   '+91-7001001002',580),
('Arun',     'Nair',     'arun.n@mail.com',    '+91-7001001003',120),
('Divya',    'Kumar',    'divya.k@mail.com',   '+91-7001001004',900),
('Rohit',    'Singh',    'rohit.s@mail.com',   '+91-7001001005',45);

INSERT INTO addresses (customer_id,label,street,city,state,zip,is_default) VALUES
(1,'Home',  '12 MG Road',       'Hyderabad','Telangana','500001',TRUE),
(2,'Home',  '45 Banjara Hills', 'Hyderabad','Telangana','500034',TRUE),
(2,'Office','IT Park, HITECH',  'Hyderabad','Telangana','500081',FALSE),
(3,'Home',  '7 Marine Drive',   'Mumbai',   'Maharashtra','400020',TRUE),
(4,'Home',  '88 Anna Nagar',    'Chennai',  'Tamil Nadu','600040',TRUE),
(5,'Home',  '22 Koramangala',   'Bangalore','Karnataka', '560034',TRUE);

INSERT INTO coupons (code,discount_type,discount_val,min_order,max_uses,valid_from,valid_until) VALUES
('SAVE10',  'Percent',10,  500, 1000,CURRENT_DATE-30,CURRENT_DATE+60),
('FLAT200', 'Fixed',  200, 1000,500, CURRENT_DATE-10,CURRENT_DATE+30),
('NEWUSER', 'Percent',15,  0,   200, CURRENT_DATE,   CURRENT_DATE+90),
('TECH500', 'Fixed',  500, 5000,300, CURRENT_DATE-5, CURRENT_DATE+25);

INSERT INTO orders (customer_id,address_id,coupon_id,status,payment_method,payment_status,subtotal,discount_amt,shipping_fee,tax_amt,total_amount) VALUES
(1,1,1,'Delivered','UPI',      'Paid',  74999,7500,0,   3375,70874),
(2,2,4,'Shipped',  'Card',     'Paid',  62999,500, 0,   3125,65624),
(3,4,NULL,'Confirmed','NetBanking','Paid',2999,600, 99,  120, 2618),
(4,5,2,'Processing','COD',     'Unpaid',8499, 200, 99,  416, 8814),
(5,6,NULL,'Pending', 'UPI',    'Unpaid',1299, 130, 49,  60,  1278);

INSERT INTO order_items (order_id,product_id,variant_id,qty,unit_price,discount) VALUES
(1,1,1,1,74999,7500),
(2,2,NULL,1,62999,500),
(3,3,5,1,2999,600),
(4,4,8,1,8499,200),
(5,7,NULL,1,1299,130);

INSERT INTO reviews (product_id,customer_id,order_id,rating,title,body,verified) VALUES
(1,1,1,5,'Excellent phone!','Amazing camera and battery life.',TRUE),
(2,2,2,4,'Good laptop','Good performance, slightly warm under load.',TRUE),
(3,3,3,5,'Perfect fit','Great quality denim.',TRUE);

-- ─────────────────────────────────────────────
--  VIEWS
-- ─────────────────────────────────────────────

CREATE OR REPLACE VIEW v_product_catalog AS
SELECT
    p.product_id,
    p.name,
    c.name AS category,
    s.business_name AS seller,
    p.base_price,
    p.discount_pct,
    ROUND(p.base_price * (1 - p.discount_pct/100),2) AS sale_price,
    p.stock,
    COALESCE(ROUND(AVG(r.rating),1),0) AS avg_rating,
    COUNT(r.review_id)                 AS review_count
FROM products p
JOIN categories c  ON p.category_id = c.category_id
JOIN sellers s     ON p.seller_id   = s.seller_id
LEFT JOIN reviews r ON p.product_id = r.product_id
WHERE p.is_active = TRUE
GROUP BY p.product_id, p.name, c.name, s.business_name,
         p.base_price, p.discount_pct, p.stock;

CREATE OR REPLACE VIEW v_sales_report AS
SELECT
    DATE_TRUNC('month', o.order_date) AS month,
    COUNT(DISTINCT o.order_id)        AS total_orders,
    COUNT(DISTINCT o.customer_id)     AS unique_customers,
    SUM(o.total_amount)               AS revenue,
    SUM(o.discount_amt)               AS total_discounts,
    ROUND(AVG(o.total_amount),2)      AS avg_order_value
FROM orders o
WHERE o.payment_status = 'Paid'
GROUP BY 1
ORDER BY 1 DESC;

-- ─────────────────────────────────────────────
--  FUNCTION: Apply coupon
-- ─────────────────────────────────────────────

CREATE OR REPLACE FUNCTION apply_coupon(p_code VARCHAR, p_order_total NUMERIC)
RETURNS TABLE(valid BOOLEAN, discount NUMERIC, message TEXT) AS $$
DECLARE
    v_coupon coupons%ROWTYPE;
BEGIN
    SELECT * INTO v_coupon FROM coupons
    WHERE code = UPPER(p_code) AND is_active = TRUE
      AND CURRENT_DATE BETWEEN valid_from AND valid_until;

    IF NOT FOUND THEN
        RETURN QUERY SELECT FALSE, 0::NUMERIC, 'Coupon invalid or expired';
        RETURN;
    END IF;

    IF p_order_total < v_coupon.min_order THEN
        RETURN QUERY SELECT FALSE, 0::NUMERIC,
            'Minimum order ₹'||v_coupon.min_order||' required';
        RETURN;
    END IF;

    IF v_coupon.max_uses IS NOT NULL AND v_coupon.uses_so_far >= v_coupon.max_uses THEN
        RETURN QUERY SELECT FALSE, 0::NUMERIC, 'Coupon usage limit reached';
        RETURN;
    END IF;

    IF v_coupon.discount_type = 'Percent' THEN
        RETURN QUERY SELECT TRUE,
            ROUND(p_order_total * v_coupon.discount_val / 100, 2),
            v_coupon.discount_val||'% off applied!';
    ELSE
        RETURN QUERY SELECT TRUE, v_coupon.discount_val,
            '₹'||v_coupon.discount_val||' off applied!';
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Test: SELECT * FROM apply_coupon('SAVE10', 5000);
