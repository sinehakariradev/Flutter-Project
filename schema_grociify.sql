-- ============================================================
-- GROCIFY - MySQL Database Schema
-- ============================================================

CREATE DATABASE IF NOT EXISTS grocify_db;
USE grocify_db;

-- ─────────────────────────────────────────────
-- USERS
-- ─────────────────────────────────────────────
CREATE TABLE users (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100)  NOT NULL,
  email         VARCHAR(150)  UNIQUE NOT NULL,
  password_hash VARCHAR(255)  NOT NULL,
  phone         VARCHAR(20),
  avatar_url    VARCHAR(500),
  address       TEXT,
  is_active     TINYINT(1)    DEFAULT 1,
  created_at    DATETIME      DEFAULT CURRENT_TIMESTAMP,
  updated_at    DATETIME      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ─────────────────────────────────────────────
-- PASSWORD RESET TOKENS
-- ─────────────────────────────────────────────
CREATE TABLE password_reset_tokens (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT          NOT NULL,
  token      VARCHAR(255) NOT NULL,
  expires_at DATETIME     NOT NULL,
  used       TINYINT(1)   DEFAULT 0,
  created_at DATETIME     DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────
-- CATEGORIES
-- ─────────────────────────────────────────────
CREATE TABLE categories (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(100) NOT NULL,
  icon_url    VARCHAR(500),
  color_hex   VARCHAR(10)  DEFAULT '#4CAF50',
  description TEXT,
  sort_order  INT          DEFAULT 0,
  is_active   TINYINT(1)   DEFAULT 1,
  created_at  DATETIME     DEFAULT CURRENT_TIMESTAMP
);

-- ─────────────────────────────────────────────
-- PRODUCTS
-- ─────────────────────────────────────────────
CREATE TABLE products (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  category_id   INT            NOT NULL,
  name          VARCHAR(200)   NOT NULL,
  description   TEXT,
  price         DECIMAL(10,2)  NOT NULL,
  original_price DECIMAL(10,2),
  image_url     VARCHAR(500),
  unit          VARCHAR(50)    DEFAULT 'piece',   -- e.g. kg, litre, piece
  stock_qty     INT            DEFAULT 0,
  is_featured   TINYINT(1)     DEFAULT 0,
  is_active     TINYINT(1)     DEFAULT 1,
  rating        DECIMAL(3,2)   DEFAULT 0.00,
  reviews_count INT            DEFAULT 0,
  created_at    DATETIME       DEFAULT CURRENT_TIMESTAMP,
  updated_at    DATETIME       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────
-- FAVOURITES
-- ─────────────────────────────────────────────
CREATE TABLE favourites (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT      NOT NULL,
  product_id INT      NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY unique_fav (user_id, product_id),
  FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────
-- CART
-- ─────────────────────────────────────────────
CREATE TABLE cart_items (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT            NOT NULL,
  product_id INT            NOT NULL,
  quantity   INT            DEFAULT 1,
  created_at DATETIME       DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY unique_cart (user_id, product_id),
  FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────
-- ORDERS
-- ─────────────────────────────────────────────
CREATE TABLE orders (
  id               INT AUTO_INCREMENT PRIMARY KEY,
  user_id          INT            NOT NULL,
  total_amount     DECIMAL(10,2)  NOT NULL,
  discount_amount  DECIMAL(10,2)  DEFAULT 0.00,
  delivery_charge  DECIMAL(10,2)  DEFAULT 0.00,
  final_amount     DECIMAL(10,2)  NOT NULL,
  delivery_address TEXT           NOT NULL,
  payment_method   ENUM('cod','card','wallet') DEFAULT 'cod',
  payment_status   ENUM('pending','paid','failed') DEFAULT 'pending',
  status           ENUM('placed','confirmed','packed','shipped','delivered','cancelled') DEFAULT 'placed',
  notes            TEXT,
  created_at       DATETIME       DEFAULT CURRENT_TIMESTAMP,
  updated_at       DATETIME       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────
-- ORDER ITEMS
-- ─────────────────────────────────────────────
CREATE TABLE order_items (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  order_id    INT           NOT NULL,
  product_id  INT           NOT NULL,
  product_name VARCHAR(200) NOT NULL,
  unit_price  DECIMAL(10,2) NOT NULL,
  quantity    INT           NOT NULL,
  subtotal    DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (order_id)   REFERENCES orders(id)   ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL
);

-- ─────────────────────────────────────────────
-- SEED DATA
-- ─────────────────────────────────────────────
INSERT INTO categories (name, icon_url, color_hex, sort_order) VALUES
('Fruits',      'https://cdn-icons-png.flaticon.com/512/590/590685.png',  '#FF6B6B', 1),
('Vegetables',  'https://cdn-icons-png.flaticon.com/512/2153/2153786.png','#4CAF50', 2),
('Dairy',       'https://cdn-icons-png.flaticon.com/512/3724/3724788.png','#FFC107', 3),
('Bakery',      'https://cdn-icons-png.flaticon.com/512/2553/2553691.png','#FF9800', 4),
('Beverages',   'https://cdn-icons-png.flaticon.com/512/2935/2935325.png','#2196F3', 5),
('Snacks',      'https://cdn-icons-png.flaticon.com/512/1046/1046784.png','#9C27B0', 6),
('Meat',        'https://cdn-icons-png.flaticon.com/512/1046/1046751.png','#F44336', 7),
('Frozen',      'https://cdn-icons-png.flaticon.com/512/869/869869.png',  '#00BCD4', 8);

INSERT INTO products (category_id, name, description, price, original_price, image_url, unit, stock_qty, is_featured, rating, reviews_count) VALUES
(1, 'Fresh Strawberries',   'Sweet, juicy strawberries packed with vitamins.',       250.00, 300.00, 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?w=400', '500g',  80, 1, 4.8, 124),
(1, 'Alphonso Mangoes',     'Premium Alphonso mangoes from Ratnagiri.',              350.00, NULL,   'https://images.unsplash.com/photo-1601493700631-2b16ec4b4716?w=400', '1kg',   60, 1, 4.9, 98),
(1, 'Organic Bananas',      'Farm-fresh organic bananas, rich in potassium.',        90.00,  120.00, 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400', '1 dozen',100,1, 4.5, 200),
(2, 'Baby Spinach',         'Tender baby spinach leaves, washed and ready to eat.',  80.00,  NULL,   'https://images.unsplash.com/photo-1576045057995-568f588f82fb?w=400', '200g',  90, 1, 4.6, 87),
(2, 'Cherry Tomatoes',      'Vine-ripened cherry tomatoes, perfect for salads.',     120.00, 150.00, 'https://images.unsplash.com/photo-1561136594-7f68813d8671?w=400', '500g',  75, 1, 4.7, 110),
(2, 'Broccoli',             'Fresh green broccoli crowns full of nutrients.',        110.00, NULL,   'https://images.unsplash.com/photo-1459411621453-7b03977f4bfc?w=400', '1 piece',50,0, 4.4, 66),
(3, 'Full Cream Milk',      'Fresh pasteurized full cream milk.',                    70.00,  NULL,   'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=400', '1L',   200, 1, 4.5, 150),
(3, 'Greek Yogurt',         'Thick and creamy Greek yogurt, probiotic-rich.',        180.00, 220.00, 'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=400', '400g',  60, 1, 4.7, 92),
(3, 'Cheddar Cheese',       'Aged cheddar cheese with sharp, tangy flavour.',        320.00, NULL,   'https://images.unsplash.com/photo-1486297678162-eb2a19b0a32d?w=400', '200g',  40, 0, 4.6, 74),
(4, 'Sourdough Bread',      'Artisan sourdough with crispy crust, baked fresh.',     220.00, NULL,   'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?w=400', '400g',  30, 1, 4.8, 80),
(4, 'Croissants',           'Buttery, flaky French croissants baked this morning.',  180.00, 200.00, 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=400', '4 pcs', 25, 1, 4.9, 135),
(5, 'Fresh Orange Juice',   'Cold-pressed orange juice, no added sugar.',            160.00, NULL,   'https://images.unsplash.com/photo-1600271886742-f049cd451bba?w=400', '1L',    70, 1, 4.7, 102),
(5, 'Green Tea',            'Premium Darjeeling green tea, antioxidant-rich.',       250.00, 300.00, 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=400', '100g',  55, 0, 4.5, 88),
(6, 'Almonds',              'Premium raw almonds, heart-healthy snack.',             450.00, 500.00, 'https://images.unsplash.com/photo-1574570068036-f4f1b52de97e?w=400', '250g',  80, 1, 4.8, 145),
(6, 'Dark Chocolate',       '70% cocoa dark chocolate, rich and smooth.',            220.00, NULL,   'https://images.unsplash.com/photo-1606312619070-d48b2be0e7e8?w=400', '100g',  65, 1, 4.9, 178),
(7, 'Chicken Breast',       'Boneless skinless chicken breast, fresh & tender.',     380.00, NULL,   'https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=400', '500g',  40, 1, 4.6, 95),
(8, 'Mixed Berries',        'Frozen blend of strawberries, blueberries & raspberries.',200.00,250.00,'https://images.unsplash.com/photo-1498557850523-fd3d118b962e?w=400', '500g',  55, 1, 4.7, 112);
