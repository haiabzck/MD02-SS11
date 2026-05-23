USE ss11;

DELIMITER //
CREATE PROCEDURE transfer_money(IN p_sender_id  INT,p_receiver_id INT, p_amount DECIMAL(10,2))
BEGIN
	DECLARE v_balance DECIMAL(10,2);
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        -- Nếu có bất kỳ lỗi nào (sai khóa ngoại, thiếu cột...), thực hiện quay lui
		SELECT 'Đã xảy ra lỗi hệ thống! Giao dịch bị hủy.' AS Message;
        ROLLBACK;
    END;
	START TRANSACTION;
		SELECT balance INTO v_balance FROM accounts WHERE id=p_sender_id;
			IF v_balance < p_amount THEN
				SELECT 'Số tiền không đủ để thực hiện chuyển khoản' AS Message;
				ROLLBACK;
			ELSE
				UPDATE accounts SET balance = balance - p_amount WHERE id = p_sender_id;
                UPDATE accounts SET balance = balance + p_amount WHERE id = p_receiver_id;
				SELECT 'Chuyển khoản thành công!' AS Message;
				COMMIT;
			END IF;
END//
DELIMITER ;

CALL transfer_money(4,5,300000);
SELECT * FROM accounts WHERE id IN(4,5);