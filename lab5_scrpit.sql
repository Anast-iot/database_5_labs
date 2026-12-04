USE vending_db;

-- 1. Створюємо нову таблицю БЕЗ фізичного FOREIGN KEY
DROP TABLE IF EXISTS machine_maintenance_logs;

CREATE TABLE machine_maintenance_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    maintenance_date DATETIME NOT NULL,
    issue_description VARCHAR(255) NOT NULL,
    vending_machines_id INT NOT NULL
) ENGINE = InnoDB;

-- 2. Тригер на вставку: забороняє додавати запис, якщо автомата з таким ID немає
DROP TRIGGER IF EXISTS trg_maintenance_before_insert;

DELIMITER //
CREATE TRIGGER trg_maintenance_before_insert
BEFORE INSERT ON machine_maintenance_logs
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM vending_machines WHERE id = NEW.vending_machines_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Integrity Error: Specified vending machine does not exist!';
    END IF;
END //
DELIMITER ;

-- 3. Тригер на оновлення: забороняє змінювати ID на неіснуючий
DROP TRIGGER IF EXISTS trg_maintenance_before_update;

DELIMITER //
CREATE TRIGGER trg_maintenance_before_update
BEFORE UPDATE ON machine_maintenance_logs
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM vending_machines WHERE id = NEW.vending_machines_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Integrity Error: Specified vending machine does not exist!';
    END IF;
END //
DELIMITER ;

-- 4. Тригер на видалення батьківського запису: якщо хтось видаляє автомат, забороняємо, якщо в нього є логи (імітація ON DELETE RESTRICT)
DROP TRIGGER IF EXISTS trg_vending_machines_before_delete;

DELIMITER //
CREATE TRIGGER trg_vending_machines_before_delete
BEFORE DELETE ON vending_machines
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM machine_maintenance_logs WHERE vending_machines_id = OLD.id) > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Integrity Error: Cannot delete vending machine with existing maintenance logs!';
    END IF;
END //
DELIMITER ;






-- 1. Параметризована вставка нової локації
DROP PROCEDURE IF EXISTS sp_insert_location;

DELIMITER //
CREATE PROCEDURE sp_insert_location(
    IN p_city VARCHAR(50),
    IN p_address VARCHAR(150),
    IN p_lat DECIMAL(9,6),
    IN p_lon DECIMAL(9,6),
    IN p_description VARCHAR(225)
)
BEGIN
    INSERT INTO locations (city, address, gps_latitude, gps_longitude, place_description)
    VALUES (p_city, p_address, p_lat, p_lon, p_description);
END //
DELIMITER ;

-- 2. Реалізація зв’язку М:М за назвами: вставка слота за назвою моделі автомата та назвою товару
DROP PROCEDURE IF EXISTS sp_add_product_to_machine_by_names;

DELIMITER //
CREATE PROCEDURE sp_add_product_to_machine_by_names(
    IN p_machine_model VARCHAR(100),
    IN p_product_name VARCHAR(150),
    IN p_slot_code VARCHAR(10),
    IN p_price DECIMAL(8,2)
)
BEGIN
    DECLARE v_machine_id INT;
    DECLARE v_product_id INT;

    -- Знаходимо ID автомата за його назвою/моделлю
    SELECT id INTO v_machine_id 
    FROM vending_machines 
    WHERE model = p_machine_model 
    LIMIT 1;

    -- Знаходимо ID товару за його назвою
    SELECT id INTO v_product_id 
    FROM products 
    WHERE product_name = p_product_name 
    LIMIT 1;

    -- Якщо щось не знайшли — кидаємо зрозумілу помилку
    IF v_machine_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Vending machine not found!';
    END IF;

    IF v_product_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Product not found!';
    END IF;

    -- Вставляємо рядок у проміжну таблицю machine_slots
    INSERT INTO machine_slots (slot_code, current_quantity, max_capacity, price, vending_machines_id, products_id)
    VALUES (p_slot_code, 10, 20, p_price, v_machine_id, v_product_id);
END //
DELIMITER ;

-- 3. Пакетна вставка 10 стрічок у форматі <Noname+№> (вставляємо 10 тестових категорій)
DROP PROCEDURE IF EXISTS sp_insert_ten_noname_categories;

DELIMITER //
CREATE PROCEDURE sp_insert_ten_noname_categories()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 10 DO
        INSERT INTO categories (category_name)
        VALUES (CONCAT('Noname', i));
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;








-- 1. Користувацька функція: рахує середню ціну товару (AVG) у вказаному автоматі
DROP FUNCTION IF EXISTS fn_get_avg_price_for_machine;

DELIMITER //
CREATE FUNCTION fn_get_avg_price_for_machine(p_machine_id INT)
RETURNS DECIMAL(8,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_avg DECIMAL(8,2);
    
    SELECT AVG(price) INTO v_avg
    FROM machine_slots
    WHERE vending_machines_id = p_machine_id;
    
    RETURN IFNULL(v_avg, 0.00);
END //
DELIMITER ;

-- 2. Збережена процедура: виводить інформацію про автомат та викликає нашу функцію у SELECT
DROP PROCEDURE IF EXISTS sp_get_machine_summary_with_avg;

DELIMITER //
CREATE PROCEDURE sp_get_machine_summary_with_avg(IN p_machine_id INT)
BEGIN
    SELECT 
        vm.id AS machine_id,
        vm.model,
        vm.serial_number,
        vm.status,
        fn_get_avg_price_for_machine(vm.id) AS average_product_price
    FROM vending_machines vm
    WHERE vm.id = p_machine_id;
END //
DELIMITER ;








-- Процедура з курсором: випадкове розбиття таблиці продуктів на дві динамічні таблиці
DROP PROCEDURE IF EXISTS sp_split_products_with_cursor;

DELIMITER //
CREATE PROCEDURE sp_split_products_with_cursor()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_id INT;
    DECLARE v_name VARCHAR(150);
    DECLARE v_barcode VARCHAR(50);
    DECLARE v_weight INT;
    DECLARE v_price DECIMAL(8,2);
    DECLARE v_brand_id INT;
    DECLARE v_category_id INT;
    
    DECLARE v_timestamp VARCHAR(30);
    DECLARE v_table1 VARCHAR(64);
    DECLARE v_table2 VARCHAR(64);
    
    -- Оголошення курсора для покрокового перебору таблиці products
    DECLARE cur_products CURSOR FOR 
        SELECT id, product_name, barcode, weight_grams, price_base, brands_id, categories_id 
        FROM products;
        
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    -- Генеруємо унікальний штамп часу (наприклад, 20261029215700)
    SET v_timestamp = DATE_FORMAT(NOW(), '%Y%m%d%H%i%s');
    SET v_table1 = CONCAT('products_part1_', v_timestamp);
    SET v_table2 = CONCAT('products_part2_', v_timestamp);

    -- Динамічне створення першої таблиці
    SET @sql1 = CONCAT('CREATE TABLE ', v_table1, ' LIKE products;');
    PREPARE stmt1 FROM @sql1;
    EXECUTE stmt1;
    DEALLOCATE PREPARE stmt1;

    -- Динамічне створення другої таблиці
    SET @sql2 = CONCAT('CREATE TABLE ', v_table2, ' LIKE products;');
    PREPARE stmt2 FROM @sql2;
    EXECUTE stmt2;
    DEALLOCATE PREPARE stmt2;

    -- Відкриваємо курсор
    OPEN cur_products;

    read_loop: LOOP
        FETCH cur_products INTO v_id, v_name, v_barcode, v_weight, v_price, v_brand_id, v_category_id;
        IF done THEN
            LEAVE read_loop;
        END IF;

        -- Випадковий розподіл (0 або 1)
        IF RAND() < 0.5 THEN
            SET @insert_sql = CONCAT('INSERT INTO ', v_table1, 
                ' (id, product_name, barcode, weight_grams, price_base, brands_id, categories_id) VALUES (?, ?, ?, ?, ?, ?, ?)');
        ELSE
            SET @insert_sql = CONCAT('INSERT INTO ', v_table2, 
                ' (id, product_name, barcode, weight_grams, price_base, brands_id, categories_id) VALUES (?, ?, ?, ?, ?, ?, ?)');
        END IF;

        SET @p_id = v_id;
        SET @p_name = v_name;
        SET @p_bar = v_barcode;
        SET @p_weight = v_weight;
        SET @p_price = v_price;
        SET @p_brand = v_brand_id;
        SET @p_cat = v_category_id;

        PREPARE stmt_insert FROM @insert_sql;
        EXECUTE stmt_insert USING @p_id, @p_name, @p_bar, @p_weight, @p_price, @p_brand, @p_cat;
        DEALLOCATE PREPARE stmt_insert;
    END LOOP;

    -- Закриваємо курсор
    CLOSE cur_products;
    
    SELECT CONCAT('Таблиці успішно створено: ', v_table1, ' та ', v_table2) AS result;
END //
DELIMITER ;









-- 1. ТРИГЕР 1: Заборонити видалення записів з таблиці фінансових операцій cash_operations
DROP TRIGGER IF EXISTS trg_prevent_cash_operations_delete;

DELIMITER //
CREATE TRIGGER trg_prevent_cash_operations_delete
BEFORE DELETE ON cash_operations
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Security Error: Deletion from cash_operations is strictly prohibited!';
END //
DELIMITER ;


-- 2. ТРИГЕР 2: Таблиця-журнал та тригер для логування видалення локацій зі штампом часу
DROP TABLE IF EXISTS deleted_locations_logs;

CREATE TABLE deleted_locations_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    deleted_location_id INT NOT NULL,
    old_city VARCHAR(50) NOT NULL,
    old_address VARCHAR(150) NOT NULL,
    deleted_at DATETIME NOT NULL
) ENGINE = InnoDB;

DROP TRIGGER IF EXISTS trg_log_location_deletion;

DELIMITER //
CREATE TRIGGER trg_log_location_deletion
AFTER DELETE ON locations
FOR EACH ROW
BEGIN
    INSERT INTO deleted_locations_logs (deleted_location_id, old_city, old_address, deleted_at)
    VALUES (OLD.id, OLD.city, OLD.address, NOW());
END //
DELIMITER ;


-- 3. ТРИГЕР 3: Перевірка формату серійного номера: 1 буква (A, M або Z) + 5 цифр + 2 довільні букви (наприклад: A12345BC)
DROP TRIGGER IF EXISTS trg_check_vending_machine_serial_format;

DELIMITER //
CREATE TRIGGER trg_check_vending_machine_serial_format
BEFORE INSERT ON vending_machines
FOR EACH ROW
BEGIN
    -- Перевірка за регулярним виразом
    IF NEW.serial_number NOT REGEXP '^[AMZ][0-9]{5}[A-Za-z]{2}$' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Validation Error: Serial number must match format: [A/M/Z] + 5 digits + 2 letters (e.g. A12345BC)!';
    END IF;
END //
DELIMITER ;