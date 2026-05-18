DROP PROCEDURE IF EXISTS PayHospitalFeeSafe;
DELIMITER //

CREATE PROCEDURE PayHospitalFeeSafe(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_balance DECIMAL(18,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Loi he thong - Da rollback';
    END;
    START TRANSACTION;
        SELECT balance
        INTO v_balance
        FROM Wallets
        WHERE patient_id = p_patient_id;
        IF p_amount <= 0 THEN
            ROLLBACK;
		SET p_message = 'Loi: So tien thanh toan khong hop le';
        ELSEIF v_balance < p_amount THEN
			ROLLBACK;
            SET p_message = 'Loi: So du vi khong du';

        ELSE
            UPDATE Wallets
            SET balance = balance - p_amount
            WHERE patient_id = p_patient_id;
            UPDATE Patient_Invoices
            SET total_due = total_due - p_amount,
                last_updated = NOW()
            WHERE patient_id = p_patient_id;
            COMMIT;
            SET p_message = 'Thanh toan thanh cong';
        END IF;
END //

DELIMITER ;
CALL PayHospitalFeeSafe(1, 200000, @msg);

SELECT @msg;

SELECT * FROM Wallets
WHERE patient_id = 1;

SELECT * FROM Patient_Invoices
WHERE patient_id = 1;

CALL PayHospitalFeeSafe(2, 200000, @msg);

SELECT @msg;
CALL PayHospitalFeeSafe(1, -50000, @msg);

SELECT @msg;