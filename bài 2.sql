CREATE TABLE customers (
                           id SERIAL PRIMARY KEY,
                           name VARCHAR(100),
                           credit_limit DECIMAL
);

CREATE TABLE orders (
                        id SERIAL PRIMARY KEY,
                        customer_id INT REFERENCES customers(id),
                        order_amount DECIMAL
);

CREATE OR REPLACE FUNCTION check_credit_limit()
    RETURNS TRIGGER AS $$
DECLARE
    current_total DECIMAL;
    max_limit DECIMAL;
BEGIN

    SELECT credit_limit INTO max_limit FROM customers WHERE id = NEW.customer_id;

    SELECT COALESCE(SUM(order_amount), 0) INTO current_total FROM orders WHERE customer_id = NEW.customer_id;

    IF (current_total + NEW.order_amount) > max_limit THEN
        RAISE EXCEPTION 'Khách hàng vượt quá hạn mức tín dụng! (Tối đa: %)', max_limit;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_credit
    BEFORE INSERT ON orders
    FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();

INSERT INTO customers (name, credit_limit) VALUES ('Nguyễn Văn A', 5000);

INSERT INTO orders (customer_id, order_amount) VALUES (1, 2000);

INSERT INTO orders (customer_id, order_amount) VALUES (1, 4000);