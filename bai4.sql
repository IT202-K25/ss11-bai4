DELIMITER //
CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_debt DECIMAL(18,2),
    OUT p_status_message VARCHAR(100)
)
BEGIN
    DECLARE v_found_id INT DEFAULT NULL;
    -- Bước 1: Chặn trường hợp để trống cả 2 thông tin
    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_total_debt = 0;
        SET p_status_message = 'Lỗi: Vui lòng nhập ID hoặc Số điện thoại để tra cứu';
    ELSE
        -- Bước 2: Tìm kiếm ID bệnh nhân dựa trên đầu vào
        IF p_patient_id IS NOT NULL THEN
            SELECT patient_id INTO v_found_id FROM Patients WHERE patient_id = p_patient_id;
        ELSE
            SELECT patient_id INTO v_found_id FROM Patients WHERE phone = p_phone;
        END IF;
        -- Bước 3 & 4: Kiểm tra kết quả tìm kiếm
        IF v_found_id IS NULL THEN
            SET p_total_debt = 0;
            SET p_status_message = 'Không tìm thấy thông tin bệnh nhân';
        ELSE
            SELECT IFNULL(total_due, 0) INTO p_total_debt 
            FROM Patient_Invoices 
            WHERE patient_id = v_found_id;
            
            SET p_status_message = 'Tra cứu thành công';
        END IF;
    END IF;
END //
DELIMITER ;


SET @debt = 0;
SET @msg = '';

CALL GetPatientDebt(1, NULL, @debt, @msg);
SELECT @debt AS No, @msg AS ThongBao;

CALL GetPatientDebt(NULL, '0912222333', @debt, @msg);
SELECT @debt AS No, @msg AS ThongBao;

CALL GetPatientDebt(NULL, NULL, @debt, @msg);
SELECT @debt AS No, @msg AS ThongBao;

CALL GetPatientDebt(999, '0000000000', @debt, @msg);
SELECT @debt AS No, @msg AS ThongBao;