USE ss11;

CREATE TABLE transactions  (
	id  INT PRIMARY KEY AUTO_INCREMENT,
    account_id INT ,
	amount DECIMAL(10,2),
	log_message VARCHAR (50),
	transaction_date DATETIME,
    FOREIGN KEY (account_id) REFERENCES accounts(id)
); 

DELIMITER //
CREATE PROCEDURE deposit_with_logging(IN p_account_id INT, p_amount DECIMAL(10,2))
BEGIN
	DECLARE exit handler FOR SQLEXCEPTION
    BEGIN
        -- Nếu có bất kỳ lỗi nào (sai khóa ngoại, thiếu cột...), thực hiện quay lui
		SELECT 'Đã xảy ra lỗi hệ thống! Giao dịch bị hủy.' AS Message;
        ROLLBACK;
    END;
	START TRANSACTION;
		UPDATE accounts SET balance = balance + p_amount WHERE id = p_account_id;
		INSERT INTO transactions (account_id,amount,log_message,transaction_date)
		VALUE (p_account_id,p_amount,'Nạp tiền vào tài khoản',NOW());
        SELECT 'Nạp tiền và ghi log thành công!' AS Message;
    COMMIT;
END//
DELIMITER ;
CALL deposit_with_logging(3,1000000);
CALL deposit_with_logging(11,1000000);
SELECT * FROM accounts WHERE id =3 ;
SELECT * FROM transactions;