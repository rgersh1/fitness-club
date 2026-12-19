--
-- PostgreSQL database dump
--

\restrict 30kkd6xykDAUD96ye64G6WeLzFwsWezcvgki8IpSapxKxQbcwZuKIgAmlPEBfEa

-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE IF EXISTS "r.gershgorin";
--
-- Name: r.gershgorin; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "r.gershgorin" WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'C';


\unrestrict 30kkd6xykDAUD96ye64G6WeLzFwsWezcvgki8IpSapxKxQbcwZuKIgAmlPEBfEa
\connect "r.gershgorin"
\restrict 30kkd6xykDAUD96ye64G6WeLzFwsWezcvgki8IpSapxKxQbcwZuKIgAmlPEBfEa

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: class_booking; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.class_booking (
    booking_id bigint NOT NULL,
    client_id bigint NOT NULL,
    class_id bigint NOT NULL,
    booked_at timestamp with time zone DEFAULT now() NOT NULL,
    status text DEFAULT 'confirmed'::text NOT NULL,
    period tstzrange NOT NULL,
    CONSTRAINT ck_booking_period CHECK (((NOT isempty(period)) AND lower_inc(period) AND (NOT upper_inc(period)))),
    CONSTRAINT ck_booking_status CHECK ((status = ANY (ARRAY['confirmed'::text, 'cancelled'::text, 'attended'::text])))
);


--
-- Name: class_booking_booking_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.class_booking ALTER COLUMN booking_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.class_booking_booking_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: client; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.client (
    client_id bigint NOT NULL,
    last_name text NOT NULL,
    first_name text NOT NULL,
    phone text NOT NULL,
    email text,
    birth_date date,
    city text NOT NULL,
    joined_at date DEFAULT CURRENT_DATE NOT NULL,
    CONSTRAINT ck_client_birth CHECK (((birth_date IS NULL) OR (birth_date <= CURRENT_DATE))),
    CONSTRAINT ck_client_email CHECK (((email IS NULL) OR (email ~ '^[^@]+@[^@]+\.[^@]+$'::text))),
    CONSTRAINT ck_client_phone CHECK ((phone ~ '^\+?[0-9\s\-]{7,20}$'::text))
);


--
-- Name: client_client_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.client ALTER COLUMN client_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.client_client_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: group_class; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.group_class (
    class_id bigint NOT NULL,
    trainer_id bigint NOT NULL,
    title text NOT NULL,
    category text NOT NULL,
    starts_at timestamp with time zone NOT NULL,
    ends_at timestamp with time zone NOT NULL,
    room text NOT NULL,
    capacity smallint NOT NULL,
    CONSTRAINT ck_class_cap CHECK ((capacity > 0)),
    CONSTRAINT ck_class_cat CHECK ((category = ANY (ARRAY['yoga'::text, 'pilates'::text, 'crossfit'::text, 'zumba'::text, 'stretching'::text, 'boxing'::text, 'spinning'::text]))),
    CONSTRAINT ck_class_time CHECK ((ends_at > starts_at))
);


--
-- Name: group_class_class_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.group_class ALTER COLUMN class_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.group_class_class_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: membership; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.membership (
    membership_id bigint NOT NULL,
    client_id bigint NOT NULL,
    plan_type text NOT NULL,
    starts_at date NOT NULL,
    ends_at date NOT NULL,
    price numeric(12,2) NOT NULL,
    is_paid boolean DEFAULT false NOT NULL,
    CONSTRAINT ck_membership_period CHECK ((ends_at > starts_at)),
    CONSTRAINT ck_membership_plan CHECK ((plan_type = ANY (ARRAY['month'::text, 'quarter'::text, 'year'::text, 'visit_10'::text]))),
    CONSTRAINT ck_membership_price CHECK ((price >= (0)::numeric))
);


--
-- Name: membership_membership_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.membership ALTER COLUMN membership_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.membership_membership_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: trainer; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trainer (
    trainer_id bigint NOT NULL,
    last_name text NOT NULL,
    first_name text NOT NULL,
    specialization text NOT NULL,
    hire_date date DEFAULT CURRENT_DATE NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    hourly_rate numeric(12,2) NOT NULL,
    CONSTRAINT ck_trainer_rate CHECK ((hourly_rate >= (0)::numeric)),
    CONSTRAINT ck_trainer_spec CHECK ((specialization = ANY (ARRAY['yoga'::text, 'pilates'::text, 'crossfit'::text, 'zumba'::text, 'stretching'::text, 'boxing'::text, 'spinning'::text])))
);


--
-- Name: trainer_trainer_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.trainer ALTER COLUMN trainer_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.trainer_trainer_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: class_booking; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.class_booking (booking_id, client_id, class_id, booked_at, status, period) FROM stdin;
1	1	1	2026-11-05 10:00:00+03	attended	["2026-11-10 08:00:00+03","2026-11-10 09:00:00+03")
2	2	1	2026-11-06 15:00:00+03	attended	["2026-11-10 08:00:00+03","2026-11-10 09:00:00+03")
3	3	2	2026-11-08 12:00:00+03	attended	["2026-11-12 19:00:00+03","2026-11-12 20:00:00+03")
4	4	3	2026-11-10 09:00:00+03	cancelled	["2026-11-15 10:00:00+03","2026-11-15 11:00:00+03")
5	5	4	2026-11-12 14:00:00+03	attended	["2026-11-18 18:00:00+03","2026-11-18 19:00:00+03")
6	6	5	2026-11-15 16:00:00+03	attended	["2026-11-20 20:00:00+03","2026-11-20 21:00:00+03")
7	7	6	2026-12-01 10:00:00+03	confirmed	["2026-12-01 19:00:00+03","2026-12-01 20:00:00+03")
8	8	7	2026-12-02 11:00:00+03	confirmed	["2026-12-03 18:00:00+03","2026-12-03 19:00:00+03")
9	9	8	2026-12-03 09:00:00+03	confirmed	["2026-12-05 07:00:00+03","2026-12-05 08:00:00+03")
10	10	9	2026-12-05 14:00:00+03	confirmed	["2026-12-08 10:00:00+03","2026-12-08 11:00:00+03")
\.


--
-- Data for Name: client; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.client (client_id, last_name, first_name, phone, email, birth_date, city, joined_at) FROM stdin;
1	Ivanov	Ivan	+79001110001	ivanov@mail.ru	1990-05-15	Kazan	2024-01-10
2	Petrov	Petr	+79001110002	petrov@gmail.com	1985-08-22	Moscow	2024-03-05
3	Sidorova	Anna	+79001110003	sidorova@yandex.ru	1992-11-30	Kazan	2024-06-12
4	Smirnov	Alexey	+79001110004	\N	1988-03-18	SaintPetersburg	2024-09-01
5	Kuznetsova	Maria	+79001110005	kuznetsova@mail.ru	1995-07-04	Novosibirsk	2025-01-15
6	Popov	Dmitry	+79001110006	popov@gmail.com	1980-12-25	Yekaterinburg	2025-02-20
7	Volkova	Elena	+79001110007	volkova@yandex.ru	1993-04-10	Kazan	2025-04-05
8	Sokolov	Sergey	+79001110008	\N	1987-09-14	Samara	2025-05-18
9	Lebedeva	Olga	+79001110009	lebedeva@mail.ru	1991-06-27	NizhnyNovgorod	2025-07-01
10	Novikov	Andrey	+79001110010	novikov@gmail.com	1983-02-08	Moscow	2025-08-14
11	Morozova	Tatyana	+79001110011	morozova@yandex.ru	1994-10-19	Omsk	2025-09-22
12	Pavlov	Nikolay	+79001110012	\N	1986-01-03	Chelyabinsk	2025-10-30
13	Romanova	Svetlana	+79001110013	romanova@mail.ru	1996-08-11	Ufa	2025-11-15
14	Egorov	Vladimir	+79001110014	egorov@gmail.com	1989-05-28	Kazan	2026-01-10
15	Orlova	Natalya	+79001110015	orlova@yandex.ru	1992-12-07	Moscow	2026-03-20
\.


--
-- Data for Name: group_class; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.group_class (class_id, trainer_id, title, category, starts_at, ends_at, room, capacity) FROM stdin;
1	1	MorningYoga	yoga	2026-11-10 08:00:00+03	2026-11-10 09:00:00+03	HallA	20
2	2	PowerYoga	yoga	2026-11-12 19:00:00+03	2026-11-12 20:00:00+03	HallA	20
3	4	PilatesBasic	pilates	2026-11-15 10:00:00+03	2026-11-15 11:00:00+03	HallB	15
4	6	CrossfitWOD	crossfit	2026-11-18 18:00:00+03	2026-11-18 19:00:00+03	Gym	12
5	9	ZumbaParty	zumba	2026-11-20 20:00:00+03	2026-11-20 21:00:00+03	HallA	25
6	11	StretchingEvening	stretching	2026-12-01 19:00:00+03	2026-12-01 20:00:00+03	HallB	15
7	13	BoxingCardio	boxing	2026-12-03 18:00:00+03	2026-12-03 19:00:00+03	Gym	10
8	15	SpinningIntensive	spinning	2026-12-05 07:00:00+03	2026-12-05 08:00:00+03	HallB	20
9	1	YogaFlow	yoga	2026-12-08 10:00:00+03	2026-12-08 11:00:00+03	HallA	20
10	7	CrossfitStrength	crossfit	2026-12-10 19:00:00+03	2026-12-10 20:00:00+03	Gym	12
\.


--
-- Data for Name: membership; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.membership (membership_id, client_id, plan_type, starts_at, ends_at, price, is_paid) FROM stdin;
1	1	year	2026-01-10	2027-01-10	35000.00	t
2	2	quarter	2026-07-05	2026-10-05	15000.00	t
3	3	month	2026-11-12	2026-12-12	5000.00	t
4	4	visit_10	2026-09-01	2027-03-01	8000.00	t
5	5	year	2026-01-15	2027-01-15	35000.00	t
6	6	quarter	2026-08-20	2026-11-20	15000.00	f
7	7	month	2026-10-05	2026-11-05	5000.00	t
8	8	year	2026-05-18	2027-05-18	38000.00	t
9	9	quarter	2026-12-01	2027-03-01	16000.00	t
10	10	month	2026-11-14	2026-12-14	5500.00	t
11	11	year	2026-09-22	2027-09-22	36000.00	t
12	12	quarter	2026-10-30	2027-01-30	15500.00	f
13	13	month	2026-11-15	2026-12-15	5200.00	t
14	14	year	2026-01-10	2027-01-10	37000.00	t
15	15	quarter	2026-03-20	2026-06-20	14500.00	t
\.


--
-- Data for Name: trainer; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.trainer (trainer_id, last_name, first_name, specialization, hire_date, is_active, hourly_rate) FROM stdin;
1	Ivanova	Elena	yoga	2020-03-01	t	2500.00
2	Petrova	Marina	yoga	2021-06-15	t	2200.00
3	Sidorov	Pavel	yoga	2022-09-10	f	2000.00
4	Smirnova	Anna	pilates	2020-05-20	t	2300.00
5	Kuznetsov	Igor	pilates	2023-01-12	t	2100.00
6	Popov	Dmitry	crossfit	2019-08-05	t	2800.00
7	Volkov	Alexey	crossfit	2021-11-18	t	2600.00
8	Sokolova	Olga	crossfit	2024-02-25	f	2400.00
9	Lebedev	Sergey	zumba	2020-07-14	t	2000.00
10	Novikova	Tatyana	zumba	2022-04-30	t	1900.00
11	Morozov	Andrey	stretching	2021-09-08	t	1800.00
12	Pavlov	Nikolay	stretching	2023-05-22	t	1700.00
13	Romanov	Vladimir	boxing	2020-12-01	t	2700.00
14	Egorov	Mikhail	boxing	2024-06-15	f	2500.00
15	Orlov	Konstantin	spinning	2022-03-10	t	2200.00
\.


--
-- Name: class_booking_booking_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.class_booking_booking_id_seq', 10, true);


--
-- Name: client_client_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.client_client_id_seq', 15, true);


--
-- Name: group_class_class_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.group_class_class_id_seq', 10, true);


--
-- Name: membership_membership_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.membership_membership_id_seq', 15, true);


--
-- Name: trainer_trainer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.trainer_trainer_id_seq', 15, true);


--
-- Name: class_booking class_booking_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.class_booking
    ADD CONSTRAINT class_booking_pkey PRIMARY KEY (booking_id);


--
-- Name: client client_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT client_pkey PRIMARY KEY (client_id);


--
-- Name: class_booking ex_booking_no_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.class_booking
    ADD CONSTRAINT ex_booking_no_overlap EXCLUDE USING gist (client_id WITH =, period WITH &&);


--
-- Name: group_class group_class_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.group_class
    ADD CONSTRAINT group_class_pkey PRIMARY KEY (class_id);


--
-- Name: membership membership_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.membership
    ADD CONSTRAINT membership_pkey PRIMARY KEY (membership_id);


--
-- Name: trainer trainer_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trainer
    ADD CONSTRAINT trainer_pkey PRIMARY KEY (trainer_id);


--
-- Name: client uq_client_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT uq_client_email UNIQUE (email);


--
-- Name: client uq_client_phone; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT uq_client_phone UNIQUE (phone);


--
-- Name: ix_class_booking_class; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_class_booking_class ON public.class_booking USING btree (class_id);


--
-- Name: ix_class_booking_client; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_class_booking_client ON public.class_booking USING btree (client_id);


--
-- Name: ix_client_city; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_client_city ON public.client USING btree (city);


--
-- Name: ix_group_class_starts_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_group_class_starts_at ON public.group_class USING btree (starts_at);


--
-- Name: ix_group_class_trainer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_group_class_trainer_id ON public.group_class USING btree (trainer_id);


--
-- Name: ix_membership_client_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_membership_client_id ON public.membership USING btree (client_id);


--
-- Name: ix_trainer_spec_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_trainer_spec_active ON public.trainer USING btree (specialization) WHERE is_active;


--
-- Name: class_booking fk_booking_class; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.class_booking
    ADD CONSTRAINT fk_booking_class FOREIGN KEY (class_id) REFERENCES public.group_class(class_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: class_booking fk_booking_client; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.class_booking
    ADD CONSTRAINT fk_booking_client FOREIGN KEY (client_id) REFERENCES public.client(client_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: group_class fk_class_trainer; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.group_class
    ADD CONSTRAINT fk_class_trainer FOREIGN KEY (trainer_id) REFERENCES public.trainer(trainer_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: membership fk_membership_client; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.membership
    ADD CONSTRAINT fk_membership_client FOREIGN KEY (client_id) REFERENCES public.client(client_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict 30kkd6xykDAUD96ye64G6WeLzFwsWezcvgki8IpSapxKxQbcwZuKIgAmlPEBfEa

