USE cafe_db;
CREATE TABLE product (
    id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price_cents INT NOT NULL CHECK (price_cents >= 0)
);
CREATE TABLE cafe_order (
    id INT PRIMARY KEY,
    created_at DATETIME NOT NULL
);
CREATE TABLE order_item (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES cafe_order(id),
    FOREIGN KEY (product_id) REFERENCES product(id)
);
