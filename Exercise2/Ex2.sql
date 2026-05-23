USE ss11;

DELIMITER //
CREATE PROCEDURE withdraw_money(IN p_account_id INT, p_amount DECIMAL(10,2))
BEGIN
	DECLARE old_balance DECIMAL(10,2);
    SET old_balance = (SELECT balance FROM accounts WHERE id = p_account_id);
	START TRANSACTION;
		UPDATE accounts
		SET balance = balance - p_amount
		WHERE id = p_account_id;
	IF 	old_balance < 0 THEN 
		SELECT 'Giao dịch thất bại ! Số dư không đủ' AS 'Thông báo';
		ROLLBACK;
	ELSE 
		SELECT 'Rút tiền thành công' AS 'Thông báo';
		COMMIT;
	END IF;
END//
DELIMITER ;
CALL withdraw_money(3,10000000);
SELECT * FROM accounts WHERE id = 3;