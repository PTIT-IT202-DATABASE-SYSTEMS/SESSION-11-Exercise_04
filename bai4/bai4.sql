CREATE DATABASE hospital_debt_management;
USE hospital_debt_management;

-- =====================================================
-- TABLE
-- =====================================================

CREATE TABLE Patient (
    patient_id INT PRIMARY KEY,
    patient_name VARCHAR(100),
    phone VARCHAR(20) UNIQUE,
    total_debt DECIMAL(10,2)
);

-- =====================================================
-- SAMPLE DATA
-- =====================================================

INSERT INTO Patient VALUES
(1, 'John', '0901111111', 1500.50),
(2, 'Anna', '0902222222', 3200.00),
(3, 'David', '0903333333', 0);

-- =====================================================
-- PROCEDURE
-- =====================================================

DELIMITER $$

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(20),

    OUT o_total_debt DECIMAL(10,2),
    OUT o_message VARCHAR(255)
)
BEGIN

    DECLARE v_patient_exists INT;

    -- =========================================
    -- CHECK NULL INPUT
    -- =========================================

    IF p_patient_id IS NULL
       AND p_phone IS NULL THEN

        SET o_total_debt = 0;

        SET o_message =
        'Rejected: Patient ID and Phone cannot both be NULL';

    ELSE

        -- =========================================
        -- SEARCH BY PATIENT ID
        -- =========================================

        IF p_patient_id IS NOT NULL THEN

            SELECT COUNT(*)
            INTO v_patient_exists
            FROM Patient
            WHERE patient_id = p_patient_id;

            -- PATIENT NOT FOUND
            IF v_patient_exists = 0 THEN

                SET o_total_debt = 0;

                SET o_message =
                'Patient not found by ID';

            ELSE

                SELECT total_debt
                INTO o_total_debt
                FROM Patient
                WHERE patient_id = p_patient_id;

                SET o_message =
                'Success: Debt retrieved by Patient ID';

            END IF;

        -- =========================================
        -- SEARCH BY PHONE
        -- =========================================

        ELSE

            SELECT COUNT(*)
            INTO v_patient_exists
            FROM Patient
            WHERE phone = p_phone;

            -- PATIENT NOT FOUND
            IF v_patient_exists = 0 THEN

                SET o_total_debt = 0;

                SET o_message =
                'Patient not found by Phone';

            ELSE

                SELECT total_debt
                INTO o_total_debt
                FROM Patient
                WHERE phone = p_phone;

                SET o_message =
                'Success: Debt retrieved by Phone';

            END IF;

        END IF;

    END IF;

END $$

DELIMITER ;

-- =====================================================
-- TEST CASE 1
-- SEARCH BY ID
-- =====================================================

CALL GetPatientDebt(
    1,
    NULL,
    @debt,
    @msg
);

SELECT @debt, @msg;

-- =====================================================
-- TEST CASE 2
-- SEARCH BY PHONE
-- =====================================================

CALL GetPatientDebt(
    NULL,
    '0902222222',
    @debt,
    @msg
);

SELECT @debt, @msg;

-- =====================================================
-- TEST CASE 3
-- NULL BOTH INPUTS
-- =====================================================

CALL GetPatientDebt(
    NULL,
    NULL,
    @debt,
    @msg
);

SELECT @debt, @msg;

-- =====================================================
-- TEST CASE 4
-- DATA NOT FOUND
-- =====================================================

CALL GetPatientDebt(
    999,
    NULL,
    @debt,
    @msg
);

SELECT @debt, @msg;