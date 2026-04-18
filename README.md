**E-Commerce Database**

File: -ecommerce-db/ecommerce_database.sql

**Schema**

sellers → products ← categories
              ↓
        product_variants
        product_images
              ↓
customers → carts → cart_items
customers → orders → order_items
customers → addresses
coupons → coupon_usage
products ← reviews

**Tables**


Table              Purpose

sellers:           Verified marketplace sellers

categories:        Hierarchical product categories

products:           Catalog with base price & discount

product_variants:   Size/color variants with pricing

product_images:     Multi-image support

customers:          Shoppers with loyalty points

addresses:          Multi-address per customer

coupons:            Percent/fixed discount codes

carts:              Active shopping carts

cart_items:         Items in cart with variant

orders:             Placed orders with payment status

order_items:        Line items per order

coupon_usage:       Usage tracking per customer

reviews:            Verified purchase reviews

**Key Features**

● apply_coupon(code, order_total) — Validates code, checks min order, returns discount amount

● Views: v_product_catalog (with avg rating), v_sales_report (monthly revenue)

● Hierarchical categories (parent → child)

**Sample Queries**

**-- Full product catalog with ratings --**

SELECT * FROM v_product_catalog ORDER BY avg_rating DESC;


**-- Monthly sales report --**

SELECT * FROM v_sales_report;


**-- Validate and apply coupon--**

SELECT * FROM apply_coupon('SAVE10', 5000);
SELECT * FROM apply_coupon('TECH500', 3000); -- below minimum
