-- ============================================================================
-- Лабораторна робота №3
-- Тема: Автоматизований сценарій створення та наповнення БД "Снек-автомати"
-- Схема нормалізована до 3НФ, підтримує багаторазовий безпечний запуск
-- ============================================================================

CREATE DATABASE IF NOT EXISTS vending_db;
USE vending_db;

-- Тимчасово вимикаємо перевірку зовнішніх ключів для безпечного перестворення
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS refill_details;
DROP TABLE IF EXISTS refill_sessions;
DROP TABLE IF EXISTS daily_sales_reports;
DROP TABLE IF EXISTS cash_operations;
DROP TABLE IF EXISTS machine_slots;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS vending_machines;
DROP TABLE IF EXISTS technicians;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS brands;
DROP TABLE IF EXISTS locations;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- 1. СТВОРЕННЯ БАЗОВИХ ТАБЛИЦЬ (ДОВІДНИКІВ)
-- ============================================================================

CREATE TABLE locations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    city VARCHAR(50) NOT NULL,
    address VARCHAR(150) NOT NULL,
    gps_latitude DECIMAL(9,6) NOT NULL,
    gps_longitude DECIMAL(9,6) NOT NULL,
    place_description VARCHAR(225) NULL
) ENGINE = InnoDB;

CREATE TABLE brands (
    id INT AUTO_INCREMENT PRIMARY KEY,
    brand_name VARCHAR(100) NOT NULL,
    country VARCHAR(50) NOT NULL
) ENGINE = InnoDB;

CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL
) ENGINE = InnoDB;

CREATE TABLE technicians (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    role VARCHAR(30) NOT NULL DEFAULT 'technician'
) ENGINE = InnoDB;

-- ============================================================================
-- 2. СТВОРЕННЯ СУТНОСТЕЙ ДРУГОГО РІВНЯ
-- ============================================================================

CREATE TABLE vending_machines (
    id INT AUTO_INCREMENT PRIMARY KEY,
    serial_number VARCHAR(50) NOT NULL UNIQUE,
    model VARCHAR(100) NOT NULL,
    installation_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    locations_id INT NOT NULL,
    CONSTRAINT fk_vm_locations FOREIGN KEY (locations_id)
        REFERENCES locations (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    barcode VARCHAR(50) NOT NULL UNIQUE,
    weight_grams INT NOT NULL,
    price_base DECIMAL(8,2) NOT NULL,
    brands_id INT NOT NULL,
    categories_id INT NOT NULL,
    CONSTRAINT fk_prod_brands FOREIGN KEY (brands_id)
        REFERENCES brands (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_prod_categories FOREIGN KEY (categories_id)
        REFERENCES categories (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

-- ============================================================================
-- 3. СТВОРЕННЯ ЗВ'ЯЗУЮЧИХ ТА ОПЕРАЦІЙНИХ ТАБЛИЦЬ
-- ============================================================================

CREATE TABLE machine_slots (
    id INT AUTO_INCREMENT PRIMARY KEY,
    slot_code VARCHAR(10) NOT NULL,
    current_quantity INT NOT NULL DEFAULT 0,
    max_capacity INT NOT NULL DEFAULT 20,
    price DECIMAL(8,2) NOT NULL,
    vending_machines_id INT NOT NULL,
    products_id INT NOT NULL,
    CONSTRAINT uq_machine_slot UNIQUE (vending_machines_id, slot_code),
    CONSTRAINT fk_slots_vm FOREIGN KEY (vending_machines_id)
        REFERENCES vending_machines (id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_slots_products FOREIGN KEY (products_id)
        REFERENCES products (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE refill_sessions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    refill_date DATETIME NOT NULL,
    vending_machines_id INT NOT NULL,
    technicians_id INT NOT NULL,
    CONSTRAINT fk_refill_vm FOREIGN KEY (vending_machines_id)
        REFERENCES vending_machines (id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_refill_technicians FOREIGN KEY (technicians_id)
        REFERENCES technicians (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE refill_details (
    id INT AUTO_INCREMENT PRIMARY KEY,
    quantity_added INT NOT NULL,
    refill_sessions_id INT NOT NULL,
    machine_slots_id INT NOT NULL,
    CONSTRAINT fk_rd_session FOREIGN KEY (refill_sessions_id)
        REFERENCES refill_sessions (id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_rd_slot FOREIGN KEY (machine_slots_id)
        REFERENCES machine_slots (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE daily_sales_reports (
    id INT AUTO_INCREMENT PRIMARY KEY,
    report_date DATE NOT NULL,
    sent_at DATETIME NOT NULL,
    total_items_sold INT NOT NULL DEFAULT 0,
    total_revenue DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    vending_machines_id INT NOT NULL,
    CONSTRAINT fk_sales_vm FOREIGN KEY (vending_machines_id)
        REFERENCES vending_machines (id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE cash_operations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    operation_type VARCHAR(30) NOT NULL,
    operation_datetime DATETIME NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    vending_machines_id INT NOT NULL,
    technicians_id INT NOT NULL,
    CONSTRAINT fk_cash_vm FOREIGN KEY (vending_machines_id)
        REFERENCES vending_machines (id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_cash_technicians FOREIGN KEY (technicians_id)
        REFERENCES technicians (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

-- ============================================================================
-- 4. СТВОРЕННЯ ДОДАТКОВИХ ІНДЕКСІВ (згідно з п.3 завдання)
-- ============================================================================

-- Індекс 1: пришвидшує аналітику продажів за датою та фільтрацію
CREATE INDEX idx_sales_report_date ON daily_sales_reports (report_date);

-- Індекс 2: пришвидшує пошук та сортування операцій обслуговування за датою
CREATE INDEX idx_refill_sessions_date ON refill_sessions (refill_date);

-- Індекс 3: пришвидшує просторовий пошук локацій автоматів за адресою
CREATE INDEX idx_locations_address ON locations (address);

-- ============================================================================
-- 5. НАПОВНЕННЯ ТАБЛИЦЬ ДАНИМИ (10-12 INSERT ДЛЯ КОЖНОЇ ТАБЛИЦІ)
-- ============================================================================

-- 5.1. locations (10 записів)
INSERT INTO locations (id, city, address, gps_latitude, gps_longitude, place_description) VALUES
(1, 'Львів', 'вул. Степана Бандери, 12', 49.835123, 24.014567, 'Головний корпус університету, 1 поверх'),
(2, 'Львів', 'вул. Тараса Шевченка, 60', 49.845890, 23.998230, 'Бізнес-центр "Маяк", хол біля ліфтів'),
(3, 'Львів', 'просп. В''ячеслава Чорновола, 45', 49.856712, 24.024589, 'Торговий центр, прикасова зона'),
(4, 'Львів', 'вул. Стрийська, 109', 49.794512, 24.023411, 'Автовокзал, зал очікування №2'),
(5, 'Львів', 'пл. Ринок, 1', 49.841892, 24.031580, 'Адміністративна будівля, біля входу'),
(6, 'Львів', 'вул. Наукова, 7а', 49.802314, 23.987654, 'IT-кластер, зона відпочинку 3 поверху'),
(7, 'Львів', 'вул. Городоцька, 155', 49.834190, 23.981245, 'Приміський вокзал, північна платформа'),
(8, 'Київ', 'вул. Хрещатик, 22', 50.447120, 30.522340, 'Головпоштамт, центральний хол'),
(9, 'Київ', 'просп. Перемоги, 37', 50.450123, 30.456789, 'Навчальний корпус КПІ'),
(10, 'Львів', 'вул. Під Дубом, 7б', 49.852145, 24.023190, 'ТРЦ "Форум Львів", коридор до паркінгу');

-- 5.2. brands (10 записів)
INSERT INTO brands (id, brand_name, country) VALUES
(1, 'Lay''s', 'USA'),
(2, 'Snickers', 'USA'),
(3, 'Coca-Cola Company', 'USA'),
(4, 'Nestle', 'Switzerland'),
(5, 'Roshen', 'Ukraine'),
(6, 'Mondelez (Oreo)', 'USA'),
(7, 'Моршинська', 'Ukraine'),
(8, 'Flint', 'Ukraine'),
(9, 'Red Bull', 'Austria'),
(10, 'Sandora', 'Ukraine');

-- 5.3. categories (10 записів)
INSERT INTO categories (id, category_name) VALUES
(1, 'Картопляні чіпси'),
(2, 'Шоколадні батончики'),
(3, 'Газовані напої'),
(4, 'Мінеральна вода'),
(5, 'Енергетичні напої'),
(6, 'Сухарики та грінки'),
(7, 'Печиво та вафлі'),
(8, 'Круасани'),
(9, 'Жувальні гумки'),
(10, 'Соки та нектари');

-- 5.4. technicians (10 записів)
INSERT INTO technicians (id, full_name, phone, role) VALUES
(1, 'Коваленко Олег Сергійович', '+380671112233', 'senior_technician'),
(2, 'Мельник Дмитро Ігорович', '+380502223344', 'technician'),
(3, 'Іванов Павло Романович', '+380633334455', 'technician'),
(4, 'Сидоренко Василь Богданович', '+380974445566', 'collector'),
(5, 'Кравчук Андрій Володимирович', '+380665556677', 'senior_technician'),
(6, 'Шевченко Тарас Михайлович', '+380936667788', 'technician'),
(7, 'Бондар Юрій Петрович', '+380687778899', 'collector'),
(8, 'Ткаченко Максим Васильович', '+380958889900', 'technician'),
(9, 'Мороз Олександр Сергійович', '+380739990011', 'maintenance_lead'),
(10, 'Лисенко Богдан Тарасович', '+380670001122', 'technician');

-- 5.5. vending_machines (10 записів)
INSERT INTO vending_machines (id, serial_number, model, installation_date, status, locations_id) VALUES
(1, 'VM-SNK-2023-001', 'Crane National 167', '2023-01-15', 'active', 1),
(2, 'VM-SNK-2023-002', 'FAS Perla Snack', '2023-02-10', 'active', 2),
(3, 'VM-SNK-2023-003', 'Necta Samba Top', '2023-03-22', 'active', 3),
(4, 'VM-SNK-2023-004', 'Sanden Vendo G-Drink', '2023-04-05', 'active', 4),
(5, 'VM-SNK-2023-005', 'Crane National 167', '2023-05-18', 'maintenance', 5),
(6, 'VM-SNK-2023-006', 'Necta Snakky SL', '2023-06-30', 'active', 6),
(7, 'VM-SNK-2023-007', 'FAS Fast 900', '2023-07-14', 'active', 7),
(8, 'VM-SNK-2023-008', 'Necta Samba Top', '2023-08-20', 'active', 8),
(9, 'VM-SNK-2023-009', 'Sanden Vendo G-Drink', '2023-09-11', 'active', 9),
(10, 'VM-SNK-2023-010', 'Crane Merchant Media', '2023-10-01', 'active', 10);

-- 5.6. products (10 записів)
INSERT INTO products (id, product_name, barcode, weight_grams, price_base, brands_id, categories_id) VALUES
(1, 'Чіпси Lay''s з сиром', '4820011100011', 120, 45.00, 1, 1),
(2, 'Батончик Snickers Super', '4820011100028', 112, 35.00, 2, 2),
(3, 'Напій Coca-Cola 0.5л', '4820011100035', 500, 28.00, 3, 3),
(4, 'Вода Моршинська негазована 0.5л', '4820011100042', 500, 18.00, 7, 4),
(5, 'Печиво Oreo класичне', '4820011100059', 95, 32.00, 6, 7),
(6, 'Сухарики Flint з холодцем', '4820011100066', 70, 19.00, 8, 6),
(7, 'Енергетик Red Bull 0.25л', '4820011100073', 250, 65.00, 9, 5),
(8, 'Шоколад Roshen молочний', '4820011100080', 90, 42.00, 5, 2),
(9, 'Круасан 7 Days з какао', '4820011100097', 65, 26.00, 4, 8),
(10, 'Сік Sandora Апельсиновий 0.5л', '4820011100103', 500, 38.00, 10, 10);

-- 5.7. machine_slots (10 записів)
INSERT INTO machine_slots (id, slot_code, current_quantity, max_capacity, price, vending_machines_id, products_id) VALUES
(1, 'A1', 14, 20, 50.00, 1, 1),
(2, 'A2', 18, 20, 40.00, 1, 2),
(3, 'B1', 10, 15, 30.00, 1, 3),
(4, 'B2', 8, 15, 20.00, 1, 4),
(5, 'A1', 16, 20, 50.00, 2, 1),
(6, 'A2', 12, 20, 35.00, 2, 5),
(7, 'C1', 7, 10, 70.00, 2, 7),
(8, 'A1', 19, 20, 30.00, 3, 9),
(9, 'B1', 11, 15, 42.00, 3, 10),
(10, 'A1', 15, 20, 40.00, 4, 2);

-- 5.8. refill_sessions (10 записів)
INSERT INTO refill_sessions (id, refill_date, vending_machines_id, technicians_id) VALUES
(1, '2026-10-10 09:30:00', 1, 1),
(2, '2026-10-11 11:15:00', 2, 2),
(3, '2026-10-12 14:00:00', 3, 1),
(4, '2026-10-12 16:45:00', 4, 3),
(5, '2026-10-13 10:20:00', 1, 2),
(6, '2026-10-13 13:10:00', 6, 5),
(7, '2026-10-14 08:50:00', 7, 6),
(8, '2026-10-14 15:30:00', 8, 8),
(9, '2026-10-15 11:00:00', 9, 1),
(10, '2026-10-15 17:15:00', 10, 10);

-- 5.9. refill_details (10 записів)
INSERT INTO refill_details (id, quantity_added, refill_sessions_id, machine_slots_id) VALUES
(1, 10, 1, 1),
(2, 8, 1, 2),
(3, 12, 2, 5),
(4, 5, 2, 6),
(5, 7, 3, 8),
(6, 6, 4, 10),
(7, 10, 5, 3),
(8, 4, 6, 7),
(9, 8, 7, 9),
(10, 9, 10, 4);

-- 5.10. daily_sales_reports (10 записів)
INSERT INTO daily_sales_reports (id, report_date, sent_at, total_items_sold, total_revenue, vending_machines_id) VALUES
(1, '2026-10-10', '2026-10-10 23:59:00', 42, 1680.00, 1),
(2, '2026-10-11', '2026-10-11 23:59:00', 55, 2250.00, 2),
(3, '2026-10-12', '2026-10-12 23:59:00', 38, 1420.00, 3),
(4, '2026-10-13', '2026-10-13 23:59:00', 64, 2890.00, 1),
(5, '2026-10-13', '2026-10-13 23:59:00', 29, 1100.00, 4),
(6, '2026-10-14', '2026-10-14 23:59:00', 71, 3450.00, 6),
(7, '2026-10-14', '2026-10-14 23:59:00', 48, 1980.00, 7),
(8, '2026-10-15', '2026-10-15 23:59:00', 82, 4120.00, 8),
(9, '2026-10-15', '2026-10-15 23:59:00', 33, 1350.00, 9),
(10, '2026-10-15', '2026-10-15 23:59:00', 59, 2640.00, 10);

-- 5.11. cash_operations (10 записів)
INSERT INTO cash_operations (id, operation_type, operation_datetime, amount, vending_machines_id, technicians_id) VALUES
(1, 'cash_collection', '2026-10-10 18:30:00', 3500.00, 1, 4),
(2, 'coin_loading',    '2026-10-11 08:45:00', 500.00,  1, 1),
(3, 'cash_collection', '2026-10-11 19:00:00', 4200.00, 2, 7),
(4, 'coin_loading',    '2026-10-12 09:10:00', 600.00,  3, 2),
(5, 'cash_collection', '2026-10-12 18:40:00', 2900.00, 3, 4),
(6, 'cash_collection', '2026-10-13 19:30:00', 5100.00, 6, 7),
(7, 'coin_loading',    '2026-10-14 08:30:00', 450.00,  7, 5),
(8, 'cash_collection', '2026-10-14 19:15:00', 3800.00, 7, 4),
(9, 'cash_collection', '2026-10-15 18:50:00', 6300.00, 8, 7),
(10, 'coin_loading',   '2026-10-15 09:00:00', 500.00,  9, 1);