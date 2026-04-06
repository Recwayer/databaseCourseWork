-- Задача 1
-- Определить, какие автомобили из каждого класса имеют наименьшую среднюю позицию в гонках,
-- и вывести информацию о каждом таком автомобиле для данного класса, включая его класс,
-- среднюю позицию и количество гонок, в которых он участвовал.
-- Также отсортировать результаты по средней позиции.

-- Решение 1
WITH race_results_summary AS (
    SELECT
        c.name AS car_name,
        c.class AS car_class,
        ROUND(AVG(r.position), 4) AS average_position,
        COUNT(*) AS race_count
    FROM Cars c
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class
),
min_class_avg AS (
    SELECT car_class, MIN(average_position) AS min_avg
    FROM race_results_summary
    GROUP BY car_class
)
SELECT rrs.car_name, rrs.car_class, rrs.average_position, rrs.race_count
FROM race_results_summary rrs
JOIN min_class_avg mca
  ON rrs.car_class = mca.car_class
 AND rrs.average_position = mca.min_avg
ORDER BY rrs.average_position;

-- Задача 2
-- Определить автомобиль, который имеет наименьшую среднюю позицию в гонках среди всех автомобилей,
-- и вывести информацию об этом автомобиле, включая его класс, среднюю позицию,
-- количество гонок, в которых он участвовал, и страну производства класса автомобиля.
-- Если несколько автомобилей имеют одинаковую наименьшую среднюю позицию, выбрать один из них по алфавиту (по имени автомобиля).

-- Решение 2
WITH race_results_summary AS (
    SELECT
        c.name AS car_name,
        c.class AS car_class,
        ROUND(AVG(r.position), 4) AS average_position,
        COUNT(*) AS race_count
    FROM Cars c
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class
)
SELECT rrs.car_name,
       rrs.car_class,
       rrs.average_position,
       rrs.race_count,
       cl.country AS car_country
FROM race_results_summary rrs
JOIN Classes cl ON rrs.car_class = cl.class
ORDER BY rrs.average_position ASC, rrs.car_name ASC
LIMIT 1;

-- Задача 3
-- Определить классы автомобилей, которые имеют наименьшую среднюю позицию в гонках,
-- и вывести информацию о каждом автомобиле из этих классов, включая его имя,
-- среднюю позицию, количество гонок, в которых он участвовал,
-- страну производства класса автомобиля, а также общее количество гонок, в которых участвовали автомобили этих классов.
-- Если несколько классов имеют одинаковую среднюю позицию, выбрать все из них.

-- Решение 3
WITH race_results_summary AS (
    SELECT
        c.name AS car_name,
        c.class AS car_class,
        ROUND(AVG(r.position), 4) AS average_position,
        COUNT(*) AS race_count
    FROM Cars c
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class
),
class_avg AS (
    SELECT car_class, AVG(average_position) AS class_avg
    FROM race_results_summary
    GROUP BY car_class
),
min_class_avg AS (
    SELECT MIN(class_avg) AS min_avg
    FROM class_avg
),
target_classes AS (
    SELECT car_class
    FROM class_avg, min_class_avg
    WHERE class_avg = min_avg
),
class_total_races AS (
    SELECT car_class, SUM(race_count) AS total_races
    FROM race_results_summary
    WHERE car_class IN (SELECT car_class FROM target_classes)
    GROUP BY car_class
)
SELECT rrs.car_name,
       rrs.car_class,
       rrs.average_position,
       rrs.race_count,
       cl.country AS car_country,
       ctr.total_races
FROM race_results_summary rrs
JOIN Classes cl ON rrs.car_class = cl.class
JOIN class_total_races ctr ON rrs.car_class = ctr.car_class
WHERE rrs.car_class IN (SELECT car_class FROM target_classes);

-- Задача 4
-- Определить, какие автомобили имеют среднюю позицию лучше (меньше) средней позиции всех автомобилей в своем классе
-- (то есть автомобилей в классе должно быть минимум два, чтобы выбрать один из них).
-- Вывести информацию об этих автомобилях, включая их имя, класс, среднюю позицию, количество гонок,
-- в которых они участвовали, и страну производства класса автомобиля.
-- Также отсортировать результаты по классу и затем по средней позиции в порядке возрастания.

-- Решение 4
WITH race_results_summary AS (
    SELECT
        c.name AS car_name,
        c.class AS car_class,
        ROUND(AVG(r.position), 4) AS average_position,
        COUNT(*) AS race_count
    FROM Cars c
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class
),
class_avg AS (
    SELECT car_class, AVG(average_position) AS class_avg
    FROM race_results_summary
    GROUP BY car_class
    HAVING COUNT(*) >= 2
)
SELECT
    rrs.car_name,
    rrs.car_class,
    rrs.average_position,
    rrs.race_count,
    cl.country AS car_country
FROM race_results_summary rrs
JOIN class_avg ca ON rrs.car_class = ca.car_class
JOIN Classes cl ON rrs.car_class = cl.class
WHERE rrs.average_position < ca.class_avg
ORDER BY rrs.car_class ASC, rrs.average_position ASC;
-- Задача 5
-- Определить, какие классы автомобилей имеют наибольшее количество автомобилей с низкой средней позицией (больше 3.0)
-- и вывести информацию о каждом автомобиле из этих классов, включая его имя, класс, среднюю позицию, количество гонок, в которых он участвовал,
-- страну производства класса автомобиля, а также общее количество гонок для каждого класса.
-- Отсортировать результаты по количеству автомобилей с низкой средней позицией

-- В данной задаче может быть 2 ответа:
-- 1) Вариант 1 с соответствием постановке задачи.
-- 2) Вариант 2 с соответствием выводу в постановке задачи.

-- Решение 5 Вариант 1
WITH race_results_summary AS (
    SELECT
        c.name AS car_name,
        c.class AS car_class,
        ROUND(AVG(r.position), 4) AS average_position,
        COUNT(*) AS race_count
    FROM Cars c
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class
),
class_summary AS (
    SELECT
        rrs.car_class,
        COUNT(CASE WHEN rrs.average_position > 3.0 THEN 1 END) AS low_position_count,
        SUM(rrs.race_count) AS total_races
    FROM race_results_summary rrs
    GROUP BY rrs.car_class
),
max_low_position AS (
    SELECT MAX(low_position_count) AS max_count
    FROM class_summary
)
SELECT
    rrs.car_name,
    rrs.car_class,
    rrs.average_position,
    rrs.race_count,
    cl.country AS car_country,
    cs.total_races,
    cs.low_position_count
FROM race_results_summary rrs
JOIN class_summary cs ON rrs.car_class = cs.car_class
JOIN Classes cl ON rrs.car_class = cl.class
JOIN max_low_position mlp ON cs.low_position_count = mlp.max_count
ORDER BY cs.low_position_count DESC, rrs.car_class, rrs.car_name;

-- Решение 5 Вариант 2
WITH race_results_summary AS (
  SELECT
        c.name AS car_name,
        c.class AS car_class,
        cl.country AS car_country,
        ROUND(AVG(r.position), 4) AS average_position,
        COUNT(*) AS race_count
    FROM Cars c
    JOIN Results r ON r.car = c.name
    JOIN Classes cl ON cl.class = c.class
    GROUP BY c.name, c.class, cl.country
),
class_summary AS (
    SELECT
        car_class,
        SUM(race_count) AS total_races,
        COUNT(*) FILTER (WHERE average_position >= 3.0) AS low_position_count
    FROM race_results_summary
    GROUP BY car_class
)
SELECT
    rrs.car_name,
    rrs.car_class,
    ROUND(rrs.average_position, 4) AS average_position,
    rrs.race_count,
    rrs.car_country,
    cs.total_races,
    cs.low_position_count
FROM race_results_summary rrs
JOIN class_summary cs ON cs.car_class = rrs.car_class
WHERE rrs.average_position > 3.0
ORDER BY cs.low_position_count DESC,
         rrs.car_class,
         rrs.average_position;