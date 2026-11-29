-- Assignment #6
-- Greg Tollefson
-- CS457, Fall 2026


-- a. What PC models have a speed of at least 3.00?

SELECT model
FROM shop.pc
WHERE speed >= 3.00;

-- b. Which countries have manufacturers that make laptops
--    with a hard disk of at least 100GB?

SELECT DISTINCT m.country
FROM shop.maker AS m
JOIN shop.laptop AS l
    ON m.name = l.maker
WHERE l.hd >= 100;

-- c. Find the model number and price of all products
--    (of any type) made by manufacturer B.

SELECT model, price
FROM shop.pc
WHERE maker = 'B'

UNION

SELECT model, price
FROM shop.laptop
WHERE maker = 'B'

UNION

SELECT model, price
FROM shop.printer
WHERE maker = 'B';

-- d. Find the model numbers of all color laser printers

SELECT model
FROM shop.printer
WHERE color = TRUE
  AND type = 'laser';

-- e. Find those manufacturers that sell laptops, but not PC's.

SELECT maker
FROM shop.laptop

EXCEPT

SELECT maker
FROM shop.pc;

-- f. Find those hard-disk sizes that occur in two or more PC's.

SELECT hd
FROM shop.pc
GROUP BY hd
HAVING COUNT(*) >= 2;


-- g. Find those pairs of PC models that have both the same speed and RAM. A
-- pair should be listed only once; e.g., list (i; j) but not (j; i).

SELECT p1.model AS model1,
       p2.model AS model2
FROM shop.pc AS p1
JOIN shop.pc AS p2
    ON p1.speed = p2.speed
   AND p1.ram = p2.ram
   AND p1.model < p2.model;

-- h. Find those manufacturers of at least two different computers (PC's or
-- laptops) with speeds of at least 2.80.


SELECT maker
FROM (
    SELECT model, maker
    FROM shop.pc
    WHERE speed >= 2.80

    UNION

    SELECT model, maker
    FROM shop.laptop
    WHERE speed >= 2.80
) AS computers

GROUP BY maker
HAVING COUNT(DISTINCT model) >= 2;

-- i. Find the manufacturer(s) of the computer (PC or laptop) 
-- with the highest available speed. 


SELECT DISTINCT maker
FROM (
    SELECT maker, speed FROM shop.pc
    UNION ALL
    SELECT maker, speed FROM shop.laptop
) AS computers
WHERE speed = (
    SELECT MAX(speed)
    FROM (
        SELECT speed FROM shop.pc
        UNION ALL
        SELECT speed FROM shop.laptop
    ) AS all_speeds
);


-- j. Find the manufacturers who sell exactly three different 
--    models of PC.



SELECT maker
FROM shop.pc
GROUP BY maker
HAVING COUNT(DISTINCT model) = 3;