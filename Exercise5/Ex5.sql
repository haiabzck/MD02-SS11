USE ss11;

CREATE TABLE products  (
	id  INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100),
	price DECIMAL(10, 2),
	stock INT 
); 

CREATE TABLE orders  (
	id  INT PRIMARY KEY AUTO_INCREMENT,
	product_id INT ,
	quantity INT,
	total_price DECIMAL(10, 2),
	order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(id)
); 

INSERT INTO products(product_name,price,stock) VALUE('Laptop Gaming',20000000,10);

DELIMITER //
CREATE PROCEDURE place_order(IN p_product_id  INT,p_quantity  INT)
BEGIN
	DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10, 2);
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        -- Nếu có bất kỳ lỗi nào (sai khóa ngoại, thiếu cột...), thực hiện quay lui
		SELECT 'Đã xảy ra lỗi hệ thống!' AS Message;
        ROLLBACK;
    END;
	START TRANSACTION;
		SELECT stock,price INTO v_stock,v_price FROM products WHERE id = p_product_id;
			IF v_stock >= p_quantity THEN
				UPDATE products SET stock = stock - p_quantity WHERE id = p_product_id;
                INSERT INTO orders(product_id,quantity,total_price)
                VALUE(p_product_id,p_quantity,p_quantity*v_price);
				SELECT 'Đặt hàng thành công!' AS Message;
				COMMIT;
			ELSE
                SELECT 'Đặt hàng thất bại ! Số lượng hàng không đủ' AS Message;
				ROLLBACK;
			END IF;
END//
DELIMITER ;

CALL place_order(1,2);
SELECT * FROM  orders;