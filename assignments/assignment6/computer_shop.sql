--
-- PostgreSQL database dump
--

\restrict Cgk2l94hF6mRYjC1jwabpxpkYMmb2QWenKIyG7Ja0lpqSRUeIyXdpoVKIvhWaIi

-- Dumped from database version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY shop.printer DROP CONSTRAINT IF EXISTS printer_maker_fkey;
ALTER TABLE IF EXISTS ONLY shop.pc DROP CONSTRAINT IF EXISTS pc_maker_fkey;
ALTER TABLE IF EXISTS ONLY shop.laptop DROP CONSTRAINT IF EXISTS laptop_maker_fkey;
ALTER TABLE IF EXISTS ONLY shop.printer DROP CONSTRAINT IF EXISTS printer_pkey;
ALTER TABLE IF EXISTS ONLY shop.pc DROP CONSTRAINT IF EXISTS pc_pkey;
ALTER TABLE IF EXISTS ONLY shop.maker DROP CONSTRAINT IF EXISTS maker_pkey;
ALTER TABLE IF EXISTS ONLY shop.laptop DROP CONSTRAINT IF EXISTS laptop_pkey;
DROP TABLE IF EXISTS shop.printer;
DROP TABLE IF EXISTS shop.pc;
DROP TABLE IF EXISTS shop.maker;
DROP TABLE IF EXISTS shop.laptop;
DROP SCHEMA IF EXISTS shop;
--
-- Name: shop; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA shop;


ALTER SCHEMA shop OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: laptop; Type: TABLE; Schema: shop; Owner: postgres
--

CREATE TABLE shop.laptop (
    model integer NOT NULL,
    speed numeric(3,2) NOT NULL,
    ram integer NOT NULL,
    hd integer NOT NULL,
    screen numeric(3,1) NOT NULL,
    price integer NOT NULL,
    maker text NOT NULL
);


ALTER TABLE shop.laptop OWNER TO postgres;

--
-- Name: maker; Type: TABLE; Schema: shop; Owner: postgres
--

CREATE TABLE shop.maker (
    name text NOT NULL,
    founded integer NOT NULL,
    country text NOT NULL
);


ALTER TABLE shop.maker OWNER TO postgres;

--
-- Name: pc; Type: TABLE; Schema: shop; Owner: postgres
--

CREATE TABLE shop.pc (
    model integer NOT NULL,
    speed numeric(3,2) NOT NULL,
    ram integer NOT NULL,
    hd integer NOT NULL,
    price integer NOT NULL,
    maker text NOT NULL
);


ALTER TABLE shop.pc OWNER TO postgres;

--
-- Name: printer; Type: TABLE; Schema: shop; Owner: postgres
--

CREATE TABLE shop.printer (
    model integer NOT NULL,
    color boolean NOT NULL,
    type text NOT NULL,
    price integer NOT NULL,
    maker text NOT NULL,
    CONSTRAINT printer_type_check CHECK ((type = ANY (ARRAY['ink-jet'::text, 'laser'::text])))
);


ALTER TABLE shop.printer OWNER TO postgres;

--
-- Data for Name: laptop; Type: TABLE DATA; Schema: shop; Owner: postgres
--

COPY shop.laptop (model, speed, ram, hd, screen, price, maker) FROM stdin;
2001	2.00	2048	240	20.1	3673	E
2002	1.73	1024	80	17.0	949	E
2003	1.80	512	60	15.4	549	E
2004	2.00	512	60	13.3	1150	A
2005	2.16	1024	120	17.0	2500	A
2006	2.00	2048	80	15.4	1700	A
2007	1.83	1024	120	13.3	1429	B
2008	1.60	1024	100	15.4	900	F
2009	1.60	512	80	14.1	680	F
2010	2.00	2048	160	15.4	2300	G
\.


--
-- Data for Name: maker; Type: TABLE DATA; Schema: shop; Owner: postgres
--

COPY shop.maker (name, founded, country) FROM stdin;
A	1989	Taiwan
B	1885	USA
C	1983	Taiwan
D	1984	USA
E	1989	Canada
F	1935	Japan
G	1958	South Korea
H	1939	USA
\.


--
-- Data for Name: pc; Type: TABLE DATA; Schema: shop; Owner: postgres
--

COPY shop.pc (model, speed, ram, hd, price, maker) FROM stdin;
1001	2.66	1024	250	2114	A
1002	2.10	512	250	995	A
1003	1.42	512	80	478	A
1004	2.80	1024	250	649	B
1005	3.20	512	250	630	B
1006	3.20	1024	320	1049	B
1007	2.20	1024	200	510	C
1008	2.20	2048	250	770	D
1009	2.00	1024	250	650	D
1010	2.80	2048	300	770	D
1011	1.86	2048	160	959	E
1012	2.80	1024	160	649	E
1013	3.06	512	80	529	E
\.


--
-- Data for Name: printer; Type: TABLE DATA; Schema: shop; Owner: postgres
--

COPY shop.printer (model, color, type, price, maker) FROM stdin;
3001	t	ink-jet	99	E
3002	f	laser	239	E
3003	t	laser	899	E
3004	t	ink-jet	120	D
3005	f	laser	120	D
3006	t	ink-jet	100	H
3007	t	laser	200	H
\.


--
-- Name: laptop laptop_pkey; Type: CONSTRAINT; Schema: shop; Owner: postgres
--

ALTER TABLE ONLY shop.laptop
    ADD CONSTRAINT laptop_pkey PRIMARY KEY (model);


--
-- Name: maker maker_pkey; Type: CONSTRAINT; Schema: shop; Owner: postgres
--

ALTER TABLE ONLY shop.maker
    ADD CONSTRAINT maker_pkey PRIMARY KEY (name);


--
-- Name: pc pc_pkey; Type: CONSTRAINT; Schema: shop; Owner: postgres
--

ALTER TABLE ONLY shop.pc
    ADD CONSTRAINT pc_pkey PRIMARY KEY (model);


--
-- Name: printer printer_pkey; Type: CONSTRAINT; Schema: shop; Owner: postgres
--

ALTER TABLE ONLY shop.printer
    ADD CONSTRAINT printer_pkey PRIMARY KEY (model);


--
-- Name: laptop laptop_maker_fkey; Type: FK CONSTRAINT; Schema: shop; Owner: postgres
--

ALTER TABLE ONLY shop.laptop
    ADD CONSTRAINT laptop_maker_fkey FOREIGN KEY (maker) REFERENCES shop.maker(name);


--
-- Name: pc pc_maker_fkey; Type: FK CONSTRAINT; Schema: shop; Owner: postgres
--

ALTER TABLE ONLY shop.pc
    ADD CONSTRAINT pc_maker_fkey FOREIGN KEY (maker) REFERENCES shop.maker(name);


--
-- Name: printer printer_maker_fkey; Type: FK CONSTRAINT; Schema: shop; Owner: postgres
--

ALTER TABLE ONLY shop.printer
    ADD CONSTRAINT printer_maker_fkey FOREIGN KEY (maker) REFERENCES shop.maker(name);


--
-- PostgreSQL database dump complete
--

\unrestrict Cgk2l94hF6mRYjC1jwabpxpkYMmb2QWenKIyG7Ja0lpqSRUeIyXdpoVKIvhWaIi

