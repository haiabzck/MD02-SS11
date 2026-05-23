USE ss11;

ALTER TABLE orders 
ADD COLUMN status VARCHAR(50) DEFAULT 'Completed';

DELIMITER //
CREATE PROCEDURE cancel_order(IN p_order_id   INT)
BEGIN
	DECLARE v_status VARCHAR(50);
    DECLARE v_quantity INT;
    DECLARE v_pro_id DECIMAL(10, 2);
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        -- Nếu có bất kỳ lỗi nào (sai khóa ngoại, thiếu cột...), thực hiện quay lui
		SELECT 'Đã xảy ra lỗi hệ thống!' AS Message;
        ROLLBACK;
    END;
	START TRANSACTION;
		SELECT product_id,quantity,status INTO v_pro_id,v_quantity,v_status FROM orders WHERE id = p_order_id;
			IF v_status <> 'Cancelled' THEN
				UPDATE orders SET status =  'Cancelled' WHERE id = p_order_id;
                UPDATE products SET stock = stock + v_quantity WHERE id = v_pro_id;
				SELECT 'Hủy đặt hàng thành công! Đã hoàn lại kho' AS Message;
				COMMIT;
			ELSE
                SELECT 'Đơn hàng đã hủy !' AS Message;
				ROLLBACK;
			END IF;
END//
DELIMITER ;

CALL cancel_order(1);
SELECT * FROM  orders;
SELECT * FROM products;