CREATE DATABASE product_management;
USE product_management;

CREATE TABLE products (
	pro_id CHAR(5) PRIMARY KEY,
    pro_name VARCHAR(100) NOT NULL,
    pro_price DECIMAL(10, 2) NOT NULL,
    pro_stock INT DEFAULT 0
);

CREATE TABLE orders(
	or_id INT PRIMARY KEY AUTO_INCREMENT,
    or_quantity INT,
    or_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    pro_id CHAR(5),
    FOREIGN KEY (pro_id) REFERENCES products(pro_id)
);

CREATE TABLE history_logs (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    event_log VARCHAR(255) NOT NULL,
    descriptions TEXT,
    date_logs DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO products
VALUES ('p001', 'Ao so mi', 10000, 5),
('p002', 'Ao thun', 17000, 7),
('p003', 'Ao khoac', 15000, 10),
('p004', 'Quan tay', 30000, 8),
('p005', 'Quan short', 20000, 12);

DELIMITER //

CREATE TRIGGER trigger_after_delete_orders_update_stock
AFTER DELETE ON orders
FOR EACH ROW
BEGIN
	UPDATE products
    SET pro_stock = pro_stock + OLD.or_quantity
    WHERE pro_id = OLD.pro_id;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trigger_before_update_orders_check_stock
BEFORE UPDATE ON orders
FOR EACH ROW
BEGIN
	DECLARE stock_temp INT DEFAULT 0;
    DECLARE quantity_increase INT DEFAULT 0;
    
    SELECT pro_stock
    INTO stock_temp
    FROM products
    WHERE pro_id = NEW.pro_id;
    
    SET quantity_increase = NEW.or_quantity - OLD.or_quantity;
    
    IF quantity_increase . stock_temp THEN 
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'So luong ton kho khong du';
    END IF;
    
END //

DELIMITER ;

DELIMITER //
CREATE TRIGGER trigger_after_update_orders
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
	UPDATE products
    SET pro_stock = pro_stock - (NEW.or_quantity - OLD.or_quantity)
    WHERE pro_id = NEW.pro_id;
END //

DELIMITER ;