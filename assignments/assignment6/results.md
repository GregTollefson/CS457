# CS 457 — Homework #6: PostgreSQL Query Results

## a. What PC models have a speed of at least 3.00?

| model |
| -----:|
| 1005  |
| 1006  |
| 1013  |

## b. Which countries have manufacturers that make laptops with a hard disk of at least 100 GB?

| country     |
|:----------- |
| Canada      |
| Japan       |
| South Korea |
| Taiwan      |
| USA         |

## c. Find the model number and price of all products (of any type) made by manufacturer B.

| model | price |
| -----:| -----:|
| 1004  | 649   |
| 1005  | 630   |
| 1006  | 1049  |
| 2007  | 1429  |

## d. Find the model numbers of all color laser printers.

| model |
| -----:|
| 3003  |
| 3007  |

## e. Find those manufacturers that sell laptops, but not PC's.

| maker |
|:----- |
| F     |
| G     |

## f. Find those hard-disk sizes that occur in two or more PC's.

| hd (GB) |
| -------:|
| 80      |
| 160     |
| 250     |

## g. Find those pairs of PC models that have both the same speed and RAM.

| model1 | model2 |
| ------:| ------:|
| 1004   | 1012   |

## h. Find those manufacturers of at least two different computers (PC or laptops) with speeds of at least 2.80.

| maker |
|:----- |
| B     |
| E     |

## i. Find the manufacturer(s) of the computer (PC or laptop) with the highest available speed.

| maker |
|:----- |
| B     |

## j. Find the manufacturers who sell exactly three different models of PC.

| maker |
|:----- |
| A     |
| B     |
| D     |
| E     |
