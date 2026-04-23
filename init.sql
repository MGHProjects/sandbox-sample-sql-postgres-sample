-- ═══════════════════════════════════════════════════════════════════
-- PostgreSQL Sandbox: E-Commerce Database
-- Complete schema with products, customers, orders, reviews,
-- sample data, views, and analytical queries.
-- ═══════════════════════════════════════════════════════════════════

-- ── Schema ──

CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL CHECK (price > 0),
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    category_id INT REFERENCES categories(id),
    sku VARCHAR(50) UNIQUE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(20),
    city VARCHAR(100),
    country VARCHAR(100) DEFAULT 'Spain',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(id),
    status VARCHAR(30) DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'shipped', 'delivered', 'cancelled')),
    total DECIMAL(12, 2) DEFAULT 0,
    shipping_address TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id INT NOT NULL REFERENCES products(id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(12, 2) GENERATED ALWAYS AS (quantity * unit_price) STORED
);

CREATE TABLE reviews (
    id SERIAL PRIMARY KEY,
    product_id INT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    customer_id INT NOT NULL REFERENCES customers(id),
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    title VARCHAR(200),
    comment TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE (product_id, customer_id)
);

-- ── Indexes ──
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_reviews_product ON reviews(product_id);

-- ── Sample Data ──

INSERT INTO categories (name, description) VALUES
('Electronics', 'Gadgets, phones, computers'),
('Books', 'Fiction and non-fiction literature'),
('Clothing', 'Apparel and accessories'),
('Home & Garden', 'Furniture, decor, tools'),
('Sports', 'Equipment and activewear');

INSERT INTO products (name, description, price, stock, category_id, sku) VALUES
('MacBook Pro 16"', 'Apple M3 Max, 36GB RAM, 1TB SSD', 3499.99, 15, 1, 'ELEC-MBP16'),
('iPhone 15 Pro', 'A17 Pro chip, 256GB, Titanium', 1199.00, 42, 1, 'ELEC-IP15P'),
('Sony WH-1000XM5', 'Wireless noise-cancelling headphones', 349.99, 67, 1, 'ELEC-SNYWH5'),
('Clean Code', 'Robert C. Martin — software craftsmanship', 34.99, 120, 2, 'BOOK-CC001'),
('Design Patterns', 'Gang of Four classic', 49.99, 85, 2, 'BOOK-DP001'),
('The Pragmatic Programmer', '20th Anniversary Edition', 42.50, 95, 2, 'BOOK-TPP01'),
('Nike Air Max 90', 'Classic running shoes', 129.99, 200, 3, 'CLTH-NAM90'),
('Levi''s 501 Jeans', 'Original fit denim', 89.99, 150, 3, 'CLTH-LV501'),
('Standing Desk', 'Electric adjustable 140x70cm', 449.00, 30, 4, 'HOME-STDK1'),
('Yoga Mat Pro', 'Non-slip 6mm thickness', 39.99, 300, 5, 'SPRT-YOGA1'),
('Dumbbell Set 20kg', 'Adjustable cast iron', 79.99, 80, 5, 'SPRT-DMBL1'),
('Raspberry Pi 5', '8GB RAM single-board computer', 89.99, 55, 1, 'ELEC-RPI5');

INSERT INTO customers (first_name, last_name, email, phone, city) VALUES
('Carlos', 'García', 'carlos@example.com', '+34 612 345 678', 'Madrid'),
('Ana', 'Martínez', 'ana@example.com', '+34 623 456 789', 'Barcelona'),
('Miguel', 'López', 'miguel@example.com', '+34 634 567 890', 'Valencia'),
('Sofía', 'Hernández', 'sofia@example.com', '+34 645 678 901', 'Sevilla'),
('David', 'Rodríguez', 'david@example.com', '+34 656 789 012', 'Bilbao'),
('Laura', 'Sánchez', 'laura@example.com', '+34 667 890 123', 'Málaga');

-- Orders
INSERT INTO orders (customer_id, status, shipping_address, total) VALUES
(1, 'delivered', 'Calle Gran Vía 1, Madrid', 3884.98),
(2, 'shipped', 'Passeig de Gràcia 15, Barcelona', 384.98),
(3, 'confirmed', 'Calle Colón 30, Valencia', 169.98),
(4, 'pending', 'Avenida de la Constitución 5, Sevilla', 1289.98),
(1, 'delivered', 'Calle Gran Vía 1, Madrid', 127.48),
(5, 'cancelled', 'Gran Vía de Don Diego López 1, Bilbao', 449.00);

-- Order items
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 3499.99), (1, 3, 1, 349.99), (1, 4, 1, 34.99),
(2, 3, 1, 349.99), (2, 4, 1, 34.99),
(3, 7, 1, 129.99), (3, 10, 1, 39.99),
(4, 2, 1, 1199.00), (4, 8, 1, 89.99),
(5, 5, 1, 49.99), (5, 6, 1, 42.50), (5, 4, 1, 34.99),
(6, 9, 1, 449.00);

-- Reviews
INSERT INTO reviews (product_id, customer_id, rating, title, comment) VALUES
(1, 1, 5, 'Incredible machine', 'Best laptop I have ever owned. Battery lasts all day.'),
(3, 2, 4, 'Great noise cancellation', 'Sound quality is excellent. Slightly tight fit.'),
(4, 1, 5, 'Must-read for developers', 'Changed how I write code. Every chapter is gold.'),
(4, 3, 4, 'Solid fundamentals', 'Some chapters feel dated but core concepts are timeless.'),
(7, 3, 3, 'Decent but narrow', 'Comfortable but runs half a size small.'),
(2, 4, 5, 'Worth every penny', 'Camera is stunning and the titanium frame feels premium.'),
(9, 5, 4, 'Sturdy desk', 'Easy assembly. Motor is quiet. Would buy again.'),
(10, 3, 5, 'Perfect for daily yoga', 'Non-slip surface works great even when sweating.'),
(12, 1, 5, 'Tiny powerhouse', 'Running a home server on it. Amazingly capable for the price.');

-- ── Analytical Views ──

CREATE VIEW product_stats AS
SELECT 
    p.id, p.name, p.price, p.stock, c.name AS category,
    COALESCE(AVG(r.rating), 0) AS avg_rating,
    COUNT(r.id) AS review_count,
    COALESCE(SUM(oi.quantity), 0) AS total_sold,
    COALESCE(SUM(oi.subtotal), 0) AS revenue
FROM products p
LEFT JOIN categories c ON p.category_id = c.id
LEFT JOIN reviews r ON r.product_id = p.id
LEFT JOIN order_items oi ON oi.product_id = p.id
GROUP BY p.id, p.name, p.price, p.stock, c.name;

CREATE VIEW customer_summary AS
SELECT 
    cu.id, cu.first_name || ' ' || cu.last_name AS full_name, cu.email, cu.city,
    COUNT(o.id) AS order_count,
    COALESCE(SUM(o.total), 0) AS total_spent,
    MAX(o.created_at) AS last_order
FROM customers cu
LEFT JOIN orders o ON o.customer_id = cu.id AND o.status != 'cancelled'
GROUP BY cu.id, cu.first_name, cu.last_name, cu.email, cu.city;

CREATE VIEW monthly_revenue AS
SELECT 
    DATE_TRUNC('month', o.created_at) AS month,
    COUNT(o.id) AS orders,
    SUM(o.total) AS revenue
FROM orders o
WHERE o.status NOT IN ('cancelled')
GROUP BY DATE_TRUNC('month', o.created_at)
ORDER BY month;

-- ── Example Queries to Run ──

-- Top products by revenue
-- SELECT * FROM product_stats ORDER BY revenue DESC LIMIT 5;

-- Best customers
-- SELECT * FROM customer_summary ORDER BY total_spent DESC;

-- Monthly revenue
-- SELECT * FROM monthly_revenue;

-- Products with high ratings and low stock (restock alert)
-- SELECT name, price, stock, avg_rating FROM product_stats WHERE avg_rating >= 4 AND stock < 50 ORDER BY stock;
