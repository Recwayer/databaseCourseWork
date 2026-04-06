-- Задача 1
-- Определить, какие клиенты сделали более двух бронирований в разных отелях,
-- и вывести информацию о каждом таком клиенте, включая его имя, электронную почту,
-- телефон, общее количество бронирований, а также список отелей,
-- в которых они бронировали номера (объединенные в одно поле через запятую).
-- Также подсчитать среднюю длительность их пребывания (в днях) по всем бронированиям.
-- Отсортировать результаты по количеству бронирований в порядке убывания.

-- Решение 1
SELECT
    c.name,
    c.email,
    c.phone,
    COUNT(*) AS total_bookings,
    STRING_AGG(DISTINCT h.name, ', ') AS hotels,
    ROUND(AVG(check_out_date - check_in_date), 4) AS avg_stay_days
FROM Booking b
JOIN Customer c ON b.ID_customer = c.ID_customer
JOIN Room r ON b.ID_room = r.ID_room
JOIN Hotel h ON r.ID_hotel = h.ID_hotel
GROUP BY c.ID_customer, c.name, c.email, c.phone
HAVING COUNT(*) > 2
   AND COUNT(DISTINCT h.ID_hotel) > 1
ORDER BY total_bookings DESC;
-- Задача 2
-- Необходимо провести анализ клиентов, которые сделали более двух бронирований в разных отелях
-- и потратили более 500 долларов на свои бронирования.
-- Для этого:
-- 1) Определить клиентов, которые сделали более двух бронирований и забронировали номера в более чем одном отеле.
--  Вывести для каждого такого клиента следующие данные: ID_customer, имя, общее количество бронирований, общее количество уникальных отелей,
--  в которых они бронировали номера, и общую сумму, потраченную на бронирования.

-- 2) Также определить клиентов, которые потратили более 500 долларов на бронирования,
--  и вывести для них ID_customer, имя, общую сумму, потраченную на бронирования, и общее количество бронирований.

-- 3) В результате объединить данные из первых двух пунктов, чтобы получить список клиентов,
--  которые соответствуют условиям обоих запросов. Отобразить поля:
--  ID_customer, имя, общее количество бронирований, общую сумму, потраченную на бронирования, и общее количество уникальных отелей.

-- 4) Результаты отсортировать по общей сумме, потраченной клиентами, в порядке возрастания.

-- Решение 2
WITH client_booking_summary AS (
    SELECT
        c.ID_customer,
        c.name,
        COUNT(*) AS total_bookings,
        COUNT(DISTINCT h.ID_hotel) AS unique_hotels,
        SUM(r.price) AS total_spent
    FROM Booking b
    JOIN Customer c ON b.ID_customer = c.ID_customer
    JOIN Room r ON b.ID_room = r.ID_room
    JOIN Hotel h ON r.ID_hotel = h.ID_hotel
    GROUP BY c.ID_customer, c.name
),
clients_with_many_bookings AS (
    SELECT * FROM client_booking_summary
    WHERE total_bookings > 2 AND unique_hotels > 1
),
clients_with_high_spending AS (
    SELECT * FROM client_booking_summary
    WHERE total_spent > 500
)
SELECT
    mb.ID_customer,
    mb.name,
    mb.total_bookings,
    ROUND(mb.total_spent, 2) AS total_spent,
    mb.unique_hotels
FROM clients_with_many_bookings mb
JOIN clients_with_high_spending hs
    ON mb.ID_customer = hs.ID_customer
ORDER BY mb.total_spent ASC;
-- Задача 3
-- Вам необходимо провести анализ данных о бронированиях в отелях и определить предпочтения клиентов по типу отелей.
-- Для этого выполните следующие шаги:
--  1. Категоризация отелей.
--     Определите категорию каждого отеля на основе средней стоимости номера:
--     «Дешевый»: средняя стоимость менее 175 долларов.
--     «Средний»: средняя стоимость от 175 до 300 долларов.
--     «Дорогой»: средняя стоимость более 300 долларов.

-- 2. Анализ предпочтений клиентов.
--     Для каждого клиента определите предпочитаемый тип отеля на основании условия ниже:
--     Если у клиента есть хотя бы один «дорогой» отель, присвойте ему категорию «дорогой».
--     Если у клиента нет «дорогих» отелей, но есть хотя бы один «средний», присвойте ему категорию «средний».
--     Если у клиента нет «дорогих» и «средних» отелей, но есть «дешевые»,
--     присвойте ему категорию предпочитаемых отелей «дешевый».

-- 3. Вывод информации.
--    Выведите для каждого клиента следующую информацию:
--    ID_customer: уникальный идентификатор клиента.
--    name: имя клиента.
--    preferred_hotel_type: предпочитаемый тип отеля.
--    visited_hotels: список уникальных отелей, которые посетил клиент.

-- 4. Сортировка результатов.
--    Отсортируйте клиентов так, чтобы сначала шли клиенты с «дешевыми» отелями, затем со «средними» и в конце — с «дорогими».

-- Решение 3
WITH hotel_classification AS (
    SELECT
        h.ID_hotel,
        h.name AS hotel_name,
        CASE
            WHEN AVG(r.price) < 175 THEN 1
            WHEN AVG(r.price) <= 300 THEN 2
            ELSE 3
        END AS type_rank
    FROM Hotel h
    JOIN Room r ON r.ID_hotel = h.ID_hotel
    GROUP BY h.ID_hotel, h.name
),
customer_booking_data AS (
    SELECT
        c.ID_customer,
        c.name,
        hc.hotel_name,
        hc.type_rank
    FROM Customer c
    JOIN Booking b ON b.ID_customer = c.ID_customer
    JOIN Room r ON r.ID_room = b.ID_room
    JOIN hotel_classification hc ON hc.ID_hotel = r.ID_hotel
),
customer_preferred_category AS (
    SELECT
        ID_customer,
        name,
        MAX(type_rank) AS pref_rank,
        STRING_AGG(DISTINCT hotel_name, ',' ORDER BY hotel_name) AS visited_hotels
    FROM customer_booking_data
    GROUP BY ID_customer, name
)
SELECT
    ID_customer,
    name,
    CASE pref_rank
        WHEN 1 THEN 'Дешевый'
        WHEN 2 THEN 'Средний'
        ELSE 'Дорогой'
    END AS preferred_hotel_type,
    visited_hotels
FROM customer_preferred_category
ORDER BY pref_rank, ID_customer;