--
-- PostgreSQL database dump
--

\restrict vqWWTM7Ed82GmQEF5XOzT5bbBxRs1N6i84i9czWPXbr9OUaibejwdJosovaZbxm

-- Dumped from database version 17.12 (Debian 17.12-1.pgdg13+1)
-- Dumped by pg_dump version 17.12 (Debian 17.12-1.pgdg13+1)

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: etudiants; Type: TABLE; Schema: public; Owner: etudiant
--

CREATE TABLE public.etudiants (
    id integer NOT NULL,
    nom text
);


ALTER TABLE public.etudiants OWNER TO etudiant;

--
-- Name: etudiants_id_seq; Type: SEQUENCE; Schema: public; Owner: etudiant
--

CREATE SEQUENCE public.etudiants_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.etudiants_id_seq OWNER TO etudiant;

--
-- Name: etudiants_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: etudiant
--

ALTER SEQUENCE public.etudiants_id_seq OWNED BY public.etudiants.id;


--
-- Name: visites; Type: TABLE; Schema: public; Owner: etudiant
--

CREATE TABLE public.visites (
    id integer NOT NULL,
    t timestamp with time zone DEFAULT now()
);


ALTER TABLE public.visites OWNER TO etudiant;

--
-- Name: visites_id_seq; Type: SEQUENCE; Schema: public; Owner: etudiant
--

CREATE SEQUENCE public.visites_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.visites_id_seq OWNER TO etudiant;

--
-- Name: visites_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: etudiant
--

ALTER SEQUENCE public.visites_id_seq OWNED BY public.visites.id;


--
-- Name: etudiants id; Type: DEFAULT; Schema: public; Owner: etudiant
--

ALTER TABLE ONLY public.etudiants ALTER COLUMN id SET DEFAULT nextval('public.etudiants_id_seq'::regclass);


--
-- Name: visites id; Type: DEFAULT; Schema: public; Owner: etudiant
--

ALTER TABLE ONLY public.visites ALTER COLUMN id SET DEFAULT nextval('public.visites_id_seq'::regclass);


--
-- Data for Name: etudiants; Type: TABLE DATA; Schema: public; Owner: etudiant
--

COPY public.etudiants (id, nom) FROM stdin;
1	Amine
2	Salma
3	Amine
4	Salma
\.


--
-- Data for Name: visites; Type: TABLE DATA; Schema: public; Owner: etudiant
--

COPY public.visites (id, t) FROM stdin;
1	2026-12-01 12:03:36.499435+00
2	2026-12-02 14:00:52.547438+00
\.


--
-- Name: etudiants_id_seq; Type: SEQUENCE SET; Schema: public; Owner: etudiant
--

SELECT pg_catalog.setval('public.etudiants_id_seq', 4, true);


--
-- Name: visites_id_seq; Type: SEQUENCE SET; Schema: public; Owner: etudiant
--

SELECT pg_catalog.setval('public.visites_id_seq', 2, true);


--
-- PostgreSQL database dump complete
--

\unrestrict vqWWTM7Ed82GmQEF5XOzT5bbBxRs1N6i84i9czWPXbr9OUaibejwdJosovaZbxm

