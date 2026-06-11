CREATE DATABASE buoi11_gioi_2;

CREATE TABLE accounts
(
    account_id    SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    balance       NUMERIC(12, 2)
);


CREATE TABLE transactions
(
    trans_id   SERIAL PRIMARY KEY,
    account_id INT REFERENCES accounts (account_id),
    amount     NUMERIC(12, 2),
    trans_type VARCHAR(20),
    created_at TIMESTAMP DEFAULT NOW()
);



INSERT INTO accounts(customer_name, balance)
VALUES ('Nguyen Van A', 1000),
       ('Nguyen Van B', 500);



SELECT *
FROM accounts;


CREATE OR REPLACE PROCEDURE withdraw_money(
    p_account_id INT,
    p_amount NUMERIC(12, 2)
)
    LANGUAGE plpgsql
AS
$$
DECLARE

    v_balance NUMERIC(12, 2);

BEGIN

    BEGIN

        -- 1. Kiểm tra tài khoản

        SELECT balance
        INTO v_balance
        FROM accounts
        WHERE account_id = p_account_id;


        IF NOT FOUND THEN

            RAISE EXCEPTION
                'Không tồn tại tài khoản %',
                p_account_id;

        END IF;

        -- 2. Kiểm tra số dư

        IF v_balance < p_amount THEN

            RAISE EXCEPTION
                'Không đủ tiền. Số dư hiện tại %',
                v_balance;

        END IF;

        -- 3. Trừ tiền

        UPDATE accounts
        SET balance = balance - p_amount
        WHERE account_id = p_account_id;


        -- 4. Ghi log giao dịch
        INSERT INTO transactions(account_id,
                                 amount,
                                 trans_type)
        VALUES (p_account_id,
                p_amount,
                'WITHDRAW');
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;

            RAISE NOTICE
                'Giao dịch thất bại: %',
                SQLERRM;

            RAISE;
    END;
    -- thành công

    COMMIT;

END;
$$;

CALL withdraw_money(
        1,
        200
     );

SELECT *
FROM accounts;


SELECT *
FROM transactions;

CALL withdraw_money(1,100);
CALL withdraw_money(1,50);
CALL withdraw_money(2,200);


SELECT *
FROM accounts;


SELECT *
FROM transactions;

