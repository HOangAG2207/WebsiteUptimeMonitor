--
-- PostgreSQL database dump
--

\restrict XwMvb1NDnVVuaI7zX0zgr3yH5y3KoCn3Ub3mJ9jsy40J9hsVOsihHnpfbHIY9Jh

-- Dumped from database version 16.16
-- Dumped by pg_dump version 16.16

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

ALTER TABLE IF EXISTS ONLY public.monitors DROP CONSTRAINT IF EXISTS fk_monitors_group;
ALTER TABLE IF EXISTS ONLY public.incidents DROP CONSTRAINT IF EXISTS fk_incidents_monitor;
ALTER TABLE IF EXISTS ONLY public.check_results DROP CONSTRAINT IF EXISTS fk_check_results_monitor;
DROP INDEX IF EXISTS public.idx_users_username;
DROP INDEX IF EXISTS public.idx_users_email;
DROP INDEX IF EXISTS public.idx_monitors_group_name;
DROP INDEX IF EXISTS public.idx_monitors_group_id;
DROP INDEX IF EXISTS public.idx_monitor_groups_sort_order;
DROP INDEX IF EXISTS public.idx_monitor_groups_name;
DROP INDEX IF EXISTS public.idx_monitor_checked_at;
DROP INDEX IF EXISTS public.idx_incidents_status;
DROP INDEX IF EXISTS public.idx_incidents_started_at;
DROP INDEX IF EXISTS public.idx_incidents_monitor_id;
DROP INDEX IF EXISTS public.idx_check_results_checked_at;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.monitors DROP CONSTRAINT IF EXISTS monitors_pkey;
ALTER TABLE IF EXISTS ONLY public.monitor_groups DROP CONSTRAINT IF EXISTS monitor_groups_pkey;
ALTER TABLE IF EXISTS ONLY public.incidents DROP CONSTRAINT IF EXISTS incidents_pkey;
ALTER TABLE IF EXISTS ONLY public.check_results DROP CONSTRAINT IF EXISTS check_results_pkey;
ALTER TABLE IF EXISTS public.users ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.monitors ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.monitor_groups ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.incidents ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.check_results ALTER COLUMN id DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.users_id_seq;
DROP TABLE IF EXISTS public.users;
DROP SEQUENCE IF EXISTS public.monitors_id_seq;
DROP TABLE IF EXISTS public.monitors;
DROP SEQUENCE IF EXISTS public.monitor_groups_id_seq;
DROP TABLE IF EXISTS public.monitor_groups;
DROP SEQUENCE IF EXISTS public.incidents_id_seq;
DROP TABLE IF EXISTS public.incidents;
DROP SEQUENCE IF EXISTS public.check_results_id_seq;
DROP TABLE IF EXISTS public.check_results;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: check_results; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.check_results (
    id bigint NOT NULL,
    monitor_id bigint NOT NULL,
    status character varying(20) NOT NULL,
    status_code bigint DEFAULT 0,
    response_time_ms bigint DEFAULT 0,
    keyword_matched boolean,
    ssl_valid boolean,
    ssl_days_left bigint,
    error_message text DEFAULT ''::text,
    checked_at timestamp with time zone NOT NULL
);


--
-- Name: check_results_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.check_results_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: check_results_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.check_results_id_seq OWNED BY public.check_results.id;


--
-- Name: incidents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.incidents (
    id bigint NOT NULL,
    monitor_id bigint NOT NULL,
    status character varying(20) NOT NULL,
    cause text DEFAULT ''::text,
    started_at timestamp with time zone NOT NULL,
    resolved_at timestamp with time zone,
    duration_seconds bigint DEFAULT 0,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: incidents_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.incidents_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: incidents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.incidents_id_seq OWNED BY public.incidents.id;


--
-- Name: monitor_groups; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.monitor_groups (
    id bigint NOT NULL,
    name character varying(80) NOT NULL,
    description character varying(255) DEFAULT ''::character varying,
    color character varying(20) DEFAULT ''::character varying,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    sort_order bigint DEFAULT 0 NOT NULL
);


--
-- Name: monitor_groups_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.monitor_groups_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: monitor_groups_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.monitor_groups_id_seq OWNED BY public.monitor_groups.id;


--
-- Name: monitors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.monitors (
    id bigint NOT NULL,
    name character varying(120) NOT NULL,
    url character varying(2048) NOT NULL,
    method character varying(10) DEFAULT 'GET'::character varying NOT NULL,
    expected_status bigint DEFAULT 200 NOT NULL,
    interval_seconds bigint DEFAULT 60 NOT NULL,
    timeout_seconds bigint DEFAULT 10 NOT NULL,
    keyword character varying(255) DEFAULT ''::character varying,
    check_ssl boolean DEFAULT true NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    current_status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    last_checked_at timestamp with time zone,
    last_response_time_ms bigint DEFAULT 0,
    last_status_code bigint DEFAULT 0,
    last_error text DEFAULT ''::text,
    ssl_expiry_at timestamp with time zone,
    ssl_days_left bigint,
    ssl_issuer character varying(255) DEFAULT ''::character varying,
    created_by bigint,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    group_name character varying(80) DEFAULT ''::character varying,
    ssl_warning_days bigint DEFAULT 14 NOT NULL,
    group_id bigint
);


--
-- Name: monitors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.monitors_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: monitors_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.monitors_id_seq OWNED BY public.monitors.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    username character varying(64) NOT NULL,
    email character varying(120) NOT NULL,
    password_hash character varying(255) NOT NULL,
    role character varying(20) DEFAULT 'member'::character varying NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: check_results id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.check_results ALTER COLUMN id SET DEFAULT nextval('public.check_results_id_seq'::regclass);


--
-- Name: incidents id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.incidents ALTER COLUMN id SET DEFAULT nextval('public.incidents_id_seq'::regclass);


--
-- Name: monitor_groups id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.monitor_groups ALTER COLUMN id SET DEFAULT nextval('public.monitor_groups_id_seq'::regclass);


--
-- Name: monitors id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.monitors ALTER COLUMN id SET DEFAULT nextval('public.monitors_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: check_results; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.check_results (id, monitor_id, status, status_code, response_time_ms, keyword_matched, ssl_valid, ssl_days_left, error_message, checked_at) FROM stdin;
1	1	up	200	1737	\N	t	162		2026-12-18 08:15:50.806619+00
2	1	up	200	290	\N	t	162		2026-12-18 08:15:51.976265+00
3	1	up	200	637	\N	t	162		2026-12-18 08:15:57.582082+00
4	1	up	200	304	\N	t	162		2026-12-18 08:15:58.815456+00
5	1	up	200	486	\N	t	162		2026-12-18 08:15:59.627147+00
6	1	up	200	337	\N	t	162		2026-12-18 08:16:00.151586+00
7	1	up	200	376	\N	t	162		2026-12-18 08:16:00.692911+00
8	1	up	200	437	\N	t	162		2026-12-18 08:16:01.237301+00
9	1	up	200	334	\N	t	162		2026-12-18 08:16:01.788405+00
10	1	up	200	528	\N	t	162		2026-12-18 08:16:02.487419+00
11	1	up	200	309	\N	t	162		2026-12-18 08:16:02.954406+00
12	1	up	200	324	\N	t	162		2026-12-18 08:16:03.499145+00
13	1	up	200	332	\N	t	162		2026-12-18 08:16:04.032305+00
14	1	up	200	314	\N	t	162		2026-12-18 08:16:04.56752+00
15	1	up	200	369	\N	t	162		2026-12-18 08:16:05.209237+00
16	1	up	200	910	\N	t	162		2026-12-18 08:16:06.334772+00
17	1	up	200	299	\N	t	162		2026-12-18 08:16:06.832166+00
18	2	up	200	1543	\N	t	162		2026-12-18 08:16:40.221848+00
19	1	up	200	587	\N	t	162		2026-12-18 08:16:41.183489+00
20	1	up	200	304	\N	t	162		2026-12-18 08:16:41.856712+00
21	1	up	200	327	\N	t	162		2026-12-18 08:16:42.834107+00
22	2	up	200	2582	\N	t	162		2026-12-18 08:17:35.2281+00
23	1	up	200	1645	\N	t	162		2026-12-18 08:17:36.150222+00
24	1	up	200	798	\N	t	162		2026-12-18 08:17:36.178868+00
25	1	up	200	319	\N	t	162		2026-12-18 08:17:36.779848+00
26	1	up	200	318	\N	t	162		2026-12-18 08:17:37.35948+00
27	1	up	200	311	\N	t	162		2026-12-18 08:17:37.990857+00
28	1	up	200	314	\N	t	162		2026-12-18 08:17:38.432923+00
29	1	up	200	305	\N	t	162		2026-12-18 08:17:38.916042+00
30	1	up	200	332	\N	t	162		2026-12-18 08:17:39.372776+00
31	1	up	200	292	\N	t	162		2026-12-18 08:17:39.998556+00
32	1	up	200	674	\N	t	162		2026-12-18 08:17:40.865779+00
33	1	up	200	296	\N	t	162		2026-12-18 08:17:41.346425+00
34	1	up	200	358	\N	t	162		2026-12-18 08:17:41.809449+00
35	1	up	200	390	\N	t	162		2026-12-18 08:17:42.421253+00
36	1	up	200	428	\N	t	162		2026-12-18 08:17:43.018194+00
37	1	up	200	483	\N	t	162		2026-12-18 08:17:43.657615+00
38	1	up	200	312	\N	t	162		2026-12-18 08:17:44.265122+00
39	1	up	200	329	\N	t	162		2026-12-18 08:17:44.886563+00
40	1	up	200	1559	\N	t	162		2026-12-18 08:17:46.725064+00
41	1	up	200	337	\N	t	162		2026-12-18 08:17:47.233733+00
42	1	up	200	304	\N	t	162		2026-12-18 08:17:47.850533+00
43	1	up	200	323	\N	t	162		2026-12-18 08:17:48.45263+00
44	1	up	200	1585	\N	t	162		2026-12-18 08:17:56.440905+00
45	1	up	200	308	\N	t	162		2026-12-18 08:17:57.086894+00
46	1	up	200	315	\N	t	162		2026-12-18 08:17:57.61708+00
47	1	up	200	330	\N	t	162		2026-12-18 08:17:58.158713+00
48	1	up	200	342	\N	t	162		2026-12-18 08:17:58.723197+00
49	1	up	200	342	\N	t	162		2026-12-18 08:17:59.286235+00
50	1	up	200	310	\N	t	162		2026-12-18 08:17:59.832627+00
51	1	up	200	464	\N	t	162		2026-12-18 08:18:00.541074+00
52	1	up	200	372	\N	t	162		2026-12-18 08:18:01.014942+00
53	1	up	200	537	\N	t	162		2026-12-18 08:18:01.75543+00
54	1	up	200	421	\N	t	162		2026-12-18 08:18:02.423986+00
55	1	up	200	423	\N	t	162		2026-12-18 08:18:02.991604+00
56	1	up	200	399	\N	t	162		2026-12-18 08:18:03.559848+00
57	1	up	200	575	\N	t	162		2026-12-18 08:18:04.295883+00
58	1	up	200	406	\N	t	162		2026-12-18 08:18:04.872244+00
59	1	up	200	1632	\N	t	162		2026-12-18 08:18:06.682572+00
60	2	up	200	486	\N	t	162		2026-12-18 08:18:06.773577+00
61	2	up	200	157	\N	t	162		2026-12-18 08:18:07.093503+00
62	2	up	200	159	\N	t	162		2026-12-18 08:18:07.461608+00
63	2	up	200	190	\N	t	162		2026-12-18 08:18:07.889833+00
64	2	up	200	149	\N	t	162		2026-12-18 08:18:08.275359+00
65	2	up	200	140	\N	t	162		2026-12-18 08:18:08.642837+00
66	2	up	200	156	\N	t	162		2026-12-18 08:18:09.034824+00
67	2	up	200	123	\N	t	162		2026-12-18 08:18:09.373623+00
68	2	up	200	113	\N	t	162		2026-12-18 08:18:09.740563+00
69	2	up	200	119	\N	t	162		2026-12-18 08:18:10.10951+00
70	2	up	200	116	\N	t	162		2026-12-18 08:18:10.490355+00
71	2	up	200	185	\N	t	162		2026-12-18 08:18:10.934648+00
72	2	up	200	404	\N	t	162		2026-12-18 08:18:11.528362+00
73	2	up	200	130	\N	t	162		2026-12-18 08:18:11.790829+00
74	2	up	200	118	\N	t	162		2026-12-18 08:18:12.187029+00
75	2	up	200	119	\N	t	162		2026-12-18 08:18:12.57606+00
76	2	up	200	125	\N	t	162		2026-12-18 08:18:12.965856+00
77	2	up	200	129	\N	t	162		2026-12-18 08:18:13.347914+00
78	2	up	200	117	\N	t	162		2026-12-18 08:18:13.749322+00
79	2	up	200	120	\N	t	162		2026-12-18 08:18:14.15529+00
82	2	up	200	116	\N	t	162		2026-12-18 08:18:15.384509+00
83	2	up	200	125	\N	t	162		2026-12-18 08:18:15.799738+00
84	2	up	200	456	\N	t	162		2026-12-18 08:18:16.553074+00
85	2	up	200	118	\N	t	162		2026-12-18 08:18:16.821309+00
88	2	up	200	102	\N	t	162		2026-12-18 08:18:18.03359+00
90	2	up	200	122	\N	t	162		2026-12-18 08:18:18.844826+00
1269	1	up	200	631	\N	t	162		2026-12-18 09:26:58.184721+00
1398	4	up	200	140	\N	t	162		2026-12-18 09:28:23.012804+00
1594	22	up	200	2739	\N	t	162		2026-12-18 09:29:40.599623+00
1595	25	up	200	3414	\N	t	162		2026-12-18 09:29:41.274572+00
1596	6	up	200	3456	\N	t	162		2026-12-18 09:29:41.316493+00
1597	59	up	200	3547	\N	t	162		2026-12-18 09:29:41.407565+00
1598	102	up	200	3681	\N	t	162		2026-12-18 09:29:41.541586+00
1631	49	up	200	165	\N	t	162		2026-12-18 09:30:38.031468+00
1720	4	up	200	114	\N	t	162		2026-12-18 09:31:37.960677+00
1721	11	up	200	122	\N	t	162		2026-12-18 09:31:37.968302+00
1724	50	up	200	129	\N	t	162		2026-12-18 09:31:37.975397+00
1726	8	up	200	138	\N	t	162		2026-12-18 09:31:37.984439+00
1729	82	up	200	148	\N	t	162		2026-12-18 09:31:37.99428+00
1739	23	up	200	153	\N	t	162		2026-12-18 09:31:43.004625+00
1743	21	up	200	172	\N	t	162		2026-12-18 09:31:43.023748+00
1746	78	up	200	175	\N	t	162		2026-12-18 09:31:43.026229+00
1759	65	up	200	141	\N	t	162		2026-12-18 09:31:43.379588+00
1760	54	up	200	117	\N	t	162		2026-12-18 09:31:43.390923+00
1761	16	up	200	137	\N	t	162		2026-12-18 09:31:43.458515+00
1762	81	up	200	144	\N	t	162		2026-12-18 09:31:43.501825+00
1763	74	up	200	126	\N	t	162		2026-12-18 09:31:43.509626+00
1765	84	up	200	122	\N	t	162		2026-12-18 09:31:43.516127+00
1766	87	up	200	108	\N	t	162		2026-12-18 09:31:43.620338+00
1767	85	up	200	125	\N	t	162		2026-12-18 09:31:43.644241+00
1780	58	up	200	1204	\N	t	162		2026-12-18 09:31:44.230943+00
1781	31	up	200	1404	\N	t	162		2026-12-18 09:31:44.254994+00
1782	7	up	200	1422	\N	t	162		2026-12-18 09:31:44.274138+00
1783	30	up	200	1444	\N	t	162		2026-12-18 09:31:44.29495+00
1784	52	up	200	1309	\N	t	162		2026-12-18 09:31:44.339526+00
1785	20	up	200	1502	\N	t	162		2026-12-18 09:31:44.35362+00
1786	46	up	200	1304	\N	t	162		2026-12-18 09:31:44.359222+00
1787	32	up	200	1516	\N	t	162		2026-12-18 09:31:44.36689+00
1788	29	up	200	1701	\N	t	162		2026-12-18 09:31:44.552219+00
1789	51	up	200	1326	\N	t	162		2026-12-18 09:31:44.673705+00
1790	24	up	200	1309	\N	t	162		2026-12-18 09:31:44.770759+00
1791	44	up	200	1335	\N	t	162		2026-12-18 09:31:45.109632+00
1792	57	up	200	2978	\N	t	162		2026-12-18 09:31:45.830022+00
1793	99	up	200	2418	\N	t	162		2026-12-18 09:31:45.923543+00
1794	9	up	200	3342	\N	t	162		2026-12-18 09:31:46.359102+00
1795	75	up	200	121	\N	t	162		2026-12-18 09:31:47.967186+00
1799	68	up	200	142	\N	t	162		2026-12-18 09:31:47.987896+00
1800	101	up	200	148	\N	t	162		2026-12-18 09:31:47.99425+00
1802	76	up	200	153	\N	t	162		2026-12-18 09:31:47.999507+00
1803	92	up	200	161	\N	t	162		2026-12-18 09:31:48.007355+00
1804	41	up	200	1102	\N	t	162		2026-12-18 09:31:48.947696+00
1805	39	up	200	1173	\N	t	162		2026-12-18 09:31:49.01879+00
1806	38	up	200	1189	\N	t	162		2026-12-18 09:31:49.034946+00
1807	35	up	200	1243	\N	t	162		2026-12-18 09:31:49.089353+00
1842	19	up	200	142	\N	t	162		2026-12-18 09:32:42.981533+00
1858	14	up	200	190	\N	t	162		2026-12-18 09:32:48.033545+00
1859	16	up	200	182	\N	t	162		2026-12-18 09:32:48.026353+00
1861	47	up	200	205	\N	t	162		2026-12-18 09:32:48.051956+00
1862	34	up	200	215	\N	t	162		2026-12-18 09:32:48.06102+00
1863	93	up	200	114	\N	t	162		2026-12-18 09:32:48.128806+00
1864	53	up	200	119	\N	t	162		2026-12-18 09:32:48.146929+00
1865	95	up	200	125	\N	t	162		2026-12-18 09:32:48.156339+00
1866	85	up	200	114	\N	t	162		2026-12-18 09:32:48.159965+00
1871	40	up	200	182	\N	t	162		2026-12-18 09:32:48.240241+00
1872	21	up	200	135	\N	t	162		2026-12-18 09:32:48.269043+00
1873	63	up	200	106	\N	t	162		2026-12-18 09:32:48.269785+00
1874	71	up	200	106	\N	t	162		2026-12-18 09:32:48.27214+00
1875	23	up	200	110	\N	t	162		2026-12-18 09:32:48.282244+00
1876	37	up	200	95	\N	t	162		2026-12-18 09:32:48.325183+00
1877	27	up	200	114	\N	t	162		2026-12-18 09:32:48.387689+00
1878	91	up	200	107	\N	t	162		2026-12-18 09:32:48.392437+00
80	2	up	200	118	\N	t	162		2026-12-18 08:18:14.539707+00
81	2	up	200	111	\N	t	162		2026-12-18 08:18:14.968944+00
86	2	up	200	194	\N	t	162		2026-12-18 08:18:17.305618+00
87	2	up	200	119	\N	t	162		2026-12-18 08:18:17.633266+00
89	2	up	200	131	\N	t	162		2026-12-18 08:18:18.467209+00
91	2	up	200	106	\N	t	162		2026-12-18 08:18:19.174884+00
92	1	up	200	612	\N	t	162		2026-12-18 08:19:08.815347+00
93	2	up	200	512	\N	t	162		2026-12-18 08:19:23.719146+00
94	1	up	200	1589	\N	t	162		2026-12-18 08:20:14.786397+00
95	2	up	200	1441	\N	t	162		2026-12-18 08:20:29.64214+00
96	1	up	200	562	\N	t	162		2026-12-18 08:21:18.757155+00
97	2	up	200	2372	\N	t	162		2026-12-18 08:21:35.5698+00
98	1	up	200	1730	\N	t	162		2026-12-18 08:22:24.926378+00
99	2	up	200	1416	\N	t	162		2026-12-18 08:22:39.608257+00
100	1	up	200	635	\N	t	162		2026-12-18 08:23:28.82606+00
101	2	up	200	1507	\N	t	162		2026-12-18 08:23:44.697079+00
102	1	up	200	1613	\N	t	162		2026-12-18 08:24:34.799172+00
103	2	up	200	1412	\N	t	162		2026-12-18 08:24:49.59721+00
104	1	up	200	775	\N	t	162		2026-12-18 08:25:38.956069+00
105	2	up	200	1366	\N	t	162		2026-12-18 08:25:54.544699+00
106	1	up	200	2895	\N	t	162		2026-12-18 08:26:46.072166+00
107	2	up	200	1478	\N	t	162		2026-12-18 08:26:59.655588+00
108	3	up	200	283	\N	t	162		2026-12-18 08:27:04.891649+00
109	3	up	200	187	\N	t	162		2026-12-18 08:27:06.6502+00
110	3	up	200	133	\N	t	162		2026-12-18 08:27:21.558711+00
111	3	up	200	139	\N	t	162		2026-12-18 08:27:22.266396+00
112	3	up	200	164	\N	t	162		2026-12-18 08:27:22.787516+00
113	3	up	200	117	\N	t	162		2026-12-18 08:27:23.160874+00
114	3	up	200	131	\N	t	162		2026-12-18 08:27:23.541984+00
115	3	up	200	122	\N	t	162		2026-12-18 08:27:23.864948+00
116	3	up	200	130	\N	t	162		2026-12-18 08:27:24.197251+00
117	3	up	200	144	\N	t	162		2026-12-18 08:27:24.623892+00
118	3	up	200	113	\N	t	162		2026-12-18 08:27:24.94057+00
119	3	up	200	121	\N	t	162		2026-12-18 08:27:25.304061+00
120	3	up	200	118	\N	t	162		2026-12-18 08:27:25.678909+00
121	3	up	200	122	\N	t	162		2026-12-18 08:27:26.041542+00
122	3	up	200	137	\N	t	162		2026-12-18 08:27:26.465035+00
123	3	up	200	119	\N	t	162		2026-12-18 08:27:26.848453+00
124	3	up	200	127	\N	t	162		2026-12-18 08:27:27.254419+00
125	3	up	200	169	\N	t	162		2026-12-18 08:27:27.727735+00
126	3	up	200	218	\N	t	162		2026-12-18 08:27:28.198793+00
127	3	up	200	278	\N	t	162		2026-12-18 08:27:28.689891+00
128	3	up	200	194	\N	t	162		2026-12-18 08:27:29.042963+00
129	3	up	200	386	\N	t	162		2026-12-18 08:27:29.622018+00
130	3	up	200	223	\N	t	162		2026-12-18 08:27:30.063714+00
131	3	up	200	145	\N	t	162		2026-12-18 08:27:30.411816+00
132	3	up	200	177	\N	t	162		2026-12-18 08:27:30.850977+00
133	3	up	200	131	\N	t	162		2026-12-18 08:27:31.248381+00
134	3	up	200	123	\N	t	162		2026-12-18 08:27:31.666645+00
135	3	up	200	122	\N	t	162		2026-12-18 08:27:32.072756+00
136	3	up	200	122	\N	t	162		2026-12-18 08:27:32.491867+00
137	3	up	200	122	\N	t	162		2026-12-18 08:27:32.951998+00
138	3	up	200	138	\N	t	162		2026-12-18 08:27:33.422375+00
139	3	up	200	197	\N	t	162		2026-12-18 08:27:33.896422+00
140	1	up	200	1714	\N	t	162		2026-12-18 08:27:38.994961+00
141	2	up	200	1411	\N	t	162		2026-12-18 08:28:04.581701+00
142	3	up	200	134	\N	t	162		2026-12-18 08:28:38.299932+00
143	1	up	200	598	\N	t	162		2026-12-18 08:28:43.762832+00
144	2	up	200	1480	\N	t	162		2026-12-18 08:29:09.644932+00
145	3	up	200	121	\N	t	162		2026-12-18 08:29:43.280121+00
146	1	up	200	1574	\N	t	162		2026-12-18 08:29:49.7363+00
147	2	up	200	1421	\N	t	162		2026-12-18 08:30:14.57816+00
148	1	up	200	573	\N	t	162		2026-12-18 08:30:18.733092+00
149	1	up	200	1623	\N	t	162		2026-12-18 08:30:39.778656+00
150	3	up	200	136	\N	t	162		2026-12-18 08:30:48.292954+00
151	1	up	200	582	\N	t	162		2026-12-18 08:30:58.742898+00
152	1	up	200	1579	\N	t	162		2026-12-18 08:31:19.734451+00
153	2	up	200	1694	\N	t	162		2026-12-18 08:31:19.848996+00
154	1	up	200	1564	\N	t	162		2026-12-18 08:31:39.718871+00
155	3	up	200	136	\N	t	162		2026-12-18 08:31:53.291425+00
156	1	up	200	1591	\N	t	162		2026-12-18 08:31:59.748176+00
157	1	up	200	2793	\N	t	162		2026-12-18 08:32:20.941687+00
158	3	up	200	2981	\N	t	162		2026-12-18 08:32:21.129742+00
159	2	up	200	469	\N	t	162		2026-12-18 08:32:23.618372+00
160	3	up	200	239	\N	t	162		2026-12-18 08:32:24.762806+00
161	3	up	200	281	\N	t	162		2026-12-18 08:32:25.760887+00
164	3	up	200	72	\N	t	162		2026-12-18 08:32:27.883116+00
166	3	up	200	347	\N	t	162		2026-12-18 08:32:30.4+00
168	3	up	200	85	\N	t	162		2026-12-18 08:32:31.719334+00
170	3	up	200	73	\N	t	162		2026-12-18 08:32:32.929307+00
171	3	up	200	101	\N	t	162		2026-12-18 08:32:33.549685+00
174	3	up	200	80	\N	t	162		2026-12-18 08:32:34.697472+00
178	2	up	200	346	\N	t	162		2026-12-18 08:32:43.492414+00
179	3	down	0	227	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:32:44.354308+00
180	1	up	200	558	\N	t	162		2026-12-18 08:32:58.705802+00
181	3	down	0	238	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:03.385571+00
182	3	down	0	8	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:03.44409+00
185	3	down	0	1234	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:13.495312+00
186	3	down	0	118	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:13.983121+00
192	3	down	0	51	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:15.823121+00
193	3	down	0	49	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:16.013817+00
194	3	down	0	50	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:16.181883+00
195	3	down	0	45	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:16.356504+00
196	3	down	0	54	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:16.533486+00
197	3	down	0	47	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:16.716806+00
198	3	down	0	50	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:17.034224+00
199	3	down	0	52	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:17.197153+00
202	3	down	0	50	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:17.90467+00
203	3	down	0	90	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:18.145316+00
206	1	up	200	404	\N	t	162		2026-12-18 08:33:18.549526+00
209	3	down	0	3	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:19.06878+00
212	3	down	0	4	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:19.585197+00
213	3	down	0	2	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:19.765874+00
216	3	down	0	3	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:20.31099+00
218	3	down	0	4	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:20.752438+00
222	3	down	0	2	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:21.438254+00
223	3	down	0	2	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:21.620192+00
225	3	down	0	2	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:21.942443+00
229	3	down	0	3	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:25.851435+00
230	3	down	0	16	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:26.095658+00
1270	103	up	200	143	\N	t	162		2026-12-18 09:27:13.023317+00
1271	45	up	200	106	\N	t	162		2026-12-18 09:27:18.009014+00
1272	50	up	200	122	\N	t	162		2026-12-18 09:27:18.027578+00
1273	100	up	200	130	\N	t	162		2026-12-18 09:27:18.033804+00
1274	88	up	200	144	\N	t	162		2026-12-18 09:27:18.041743+00
1276	19	up	200	144	\N	t	162		2026-12-18 09:27:18.048179+00
1277	82	up	200	149	\N	t	162		2026-12-18 09:27:18.052379+00
1278	55	up	200	154	\N	t	162		2026-12-18 09:27:18.05993+00
1281	8	up	200	171	\N	t	162		2026-12-18 09:27:18.069005+00
1284	105	up	200	172	\N	t	162		2026-12-18 09:27:18.074798+00
1413	14	up	200	165	\N	t	162		2026-12-18 09:28:28.040804+00
1599	80	up	200	1814	\N	t	162		2026-12-18 09:29:54.678147+00
1600	2	up	200	1473	\N	t	162		2026-12-18 09:29:59.336052+00
1601	3	up	200	1494	\N	t	162		2026-12-18 09:29:59.357635+00
1602	1	up	200	1661	\N	t	162		2026-12-18 09:29:59.524688+00
1603	3	up	200	1371	\N	t	162		2026-12-18 09:30:19.228798+00
162	3	up	200	79	\N	t	162		2026-12-18 08:32:26.390642+00
163	3	up	200	72	\N	t	162		2026-12-18 08:32:26.915883+00
165	3	up	200	113	\N	t	162		2026-12-18 08:32:28.819966+00
167	3	up	200	91	\N	t	162		2026-12-18 08:32:31.087633+00
169	3	up	200	99	\N	t	162		2026-12-18 08:32:32.400885+00
172	3	up	200	72	\N	t	162		2026-12-18 08:32:33.964886+00
173	3	up	200	73	\N	t	162		2026-12-18 08:32:34.391789+00
175	3	up	200	68	\N	t	162		2026-12-18 08:32:34.896744+00
176	3	up	200	1409	\N	t	162		2026-12-18 08:32:36.430929+00
177	1	up	200	640	\N	t	162		2026-12-18 08:32:38.789435+00
183	2	up	200	520	\N	t	162		2026-12-18 08:33:03.666828+00
184	3	down	0	4	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:04.168139+00
187	3	down	0	111	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:14.505119+00
188	3	down	0	114	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:14.820107+00
189	3	down	0	107	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:15.185198+00
190	3	down	0	46	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:15.458798+00
191	3	down	0	82	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:15.663344+00
200	3	down	0	54	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:17.389291+00
201	3	down	0	45	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:17.720437+00
204	3	down	0	2	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:18.361516+00
205	3	down	0	4	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:18.544316+00
207	3	down	0	4	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:18.718817+00
208	3	down	0	4	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:18.884982+00
210	3	down	0	4	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:19.244986+00
211	3	down	0	4	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:19.409846+00
214	3	down	0	4	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:19.952299+00
215	3	down	0	4	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:20.135538+00
217	3	down	0	3	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:20.583247+00
219	3	down	0	4	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:20.916422+00
220	3	down	0	2	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:21.084444+00
221	3	down	0	2	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:21.26804+00
224	3	down	0	2	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:21.774251+00
226	2	up	200	308	\N	t	162		2026-12-18 08:33:23.452667+00
227	3	down	0	100	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:25.382204+00
228	3	down	0	4	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:33:25.664651+00
231	1	up	200	1533	\N	t	162		2026-12-18 08:33:39.675287+00
232	2	up	200	1439	\N	t	162		2026-12-18 08:33:44.582673+00
233	1	up	200	1652	\N	t	162		2026-12-18 08:33:59.794724+00
234	2	up	200	354	\N	t	162		2026-12-18 08:34:03.498079+00
235	1	up	200	1571	\N	t	162		2026-12-18 08:34:19.711981+00
236	2	up	200	350	\N	t	162		2026-12-18 08:34:23.493067+00
237	1	up	200	574	\N	t	162		2026-12-18 08:34:38.713565+00
238	2	up	200	1468	\N	t	162		2026-12-18 08:34:44.608952+00
239	1	up	200	1797	\N	t	162		2026-12-18 08:34:59.937478+00
240	2	up	200	402	\N	t	162		2026-12-18 08:35:03.543861+00
241	3	up	200	378	\N	t	162		2026-12-18 08:35:13.150543+00
242	1	up	200	4775	\N	t	162		2026-12-18 08:35:22.912617+00
243	2	up	200	349	\N	t	162		2026-12-18 08:35:23.484231+00
244	1	up	200	1676	\N	t	162		2026-12-18 08:35:39.810303+00
245	2	up	200	1438	\N	t	162		2026-12-18 08:35:44.573154+00
246	1	up	200	1643	\N	t	162		2026-12-18 08:35:59.778081+00
247	2	up	200	355	\N	t	162		2026-12-18 08:36:03.490944+00
248	1	up	200	1925	\N	t	162		2026-12-18 08:36:20.055898+00
249	2	up	200	330	\N	t	162		2026-12-18 08:36:23.461716+00
250	1	up	200	1698	\N	t	162		2026-12-18 08:36:39.827242+00
251	2	up	200	423	\N	t	162		2026-12-18 08:36:43.55243+00
252	1	up	200	1592	\N	t	162		2026-12-18 08:36:59.721789+00
253	2	up	200	630	\N	t	162		2026-12-18 08:37:03.760438+00
255	2	up	200	394	\N	t	162		2026-12-18 08:37:23.523486+00
258	1	up	200	1611	\N	t	162		2026-12-18 08:37:59.734068+00
259	2	up	200	348	\N	t	162		2026-12-18 08:38:03.472486+00
260	1	up	200	1759	\N	t	162		2026-12-18 08:38:19.880406+00
261	2	up	200	357	\N	t	162		2026-12-18 08:38:23.479405+00
262	1	up	200	1580	\N	t	162		2026-12-18 08:38:39.700601+00
263	2	up	200	366	\N	t	162		2026-12-18 08:38:43.487128+00
266	1	up	200	1642	\N	t	162		2026-12-18 08:39:19.759876+00
267	2	up	200	1374	\N	t	162		2026-12-18 08:39:24.493414+00
270	1	up	200	561	\N	t	162		2026-12-18 08:39:58.675012+00
1275	11	up	200	136	\N	t	162		2026-12-18 09:27:18.033434+00
1280	17	up	200	168	\N	t	162		2026-12-18 09:27:18.06526+00
1294	27	up	200	131	\N	t	162		2026-12-18 09:27:23.011432+00
1295	79	up	200	140	\N	t	162		2026-12-18 09:27:23.021184+00
1296	91	up	200	146	\N	t	162		2026-12-18 09:27:23.027264+00
1310	49	up	200	104	\N	t	162		2026-12-18 09:27:23.242018+00
1311	62	up	200	128	\N	t	162		2026-12-18 09:27:23.286516+00
1312	67	up	200	110	\N	t	162		2026-12-18 09:27:23.325434+00
1313	56	up	200	182	\N	t	162		2026-12-18 09:27:23.349697+00
1314	63	up	200	113	\N	t	162		2026-12-18 09:27:23.441727+00
1315	34	up	200	181	\N	t	162		2026-12-18 09:27:23.471867+00
1316	85	up	200	196	\N	t	162		2026-12-18 09:27:23.549384+00
1317	78	up	200	136	\N	t	162		2026-12-18 09:27:23.592183+00
1318	84	up	200	118	\N	t	162		2026-12-18 09:27:23.599378+00
1319	71	up	200	112	\N	t	162		2026-12-18 09:27:23.70781+00
1320	40	up	200	169	\N	t	162		2026-12-18 09:27:23.722658+00
1321	83	up	200	117	\N	t	162		2026-12-18 09:27:23.828349+00
1322	89	up	200	109	\N	t	162		2026-12-18 09:27:23.834304+00
1323	87	up	200	97	\N	t	162		2026-12-18 09:27:23.935201+00
1324	81	up	200	122	\N	t	162		2026-12-18 09:27:23.954241+00
1325	14	up	200	125	\N	t	162		2026-12-18 09:27:24.063807+00
1326	15	up	200	113	\N	t	162		2026-12-18 09:27:24.070697+00
1327	65	up	200	109	\N	t	162		2026-12-18 09:27:24.176822+00
1328	7	up	200	1313	\N	t	162		2026-12-18 09:27:24.194207+00
1329	31	up	200	1325	\N	t	162		2026-12-18 09:27:24.205882+00
1330	58	up	200	1330	\N	t	162		2026-12-18 09:27:24.210776+00
1331	21	up	200	145	\N	t	162		2026-12-18 09:27:24.219445+00
1332	30	up	200	1364	\N	t	162		2026-12-18 09:27:24.245215+00
1333	24	up	200	1261	\N	t	162		2026-12-18 09:27:24.262402+00
1334	44	up	200	1324	\N	t	162		2026-12-18 09:27:24.332399+00
1335	18	up	200	1459	\N	t	162		2026-12-18 09:27:24.339918+00
1336	23	up	200	1112	\N	t	162		2026-12-18 09:27:24.358051+00
1337	52	up	200	1234	\N	t	162		2026-12-18 09:27:24.388853+00
1338	12	up	200	1264	\N	t	162		2026-12-18 09:27:24.395832+00
1339	29	up	200	1544	\N	t	162		2026-12-18 09:27:24.424899+00
1340	46	up	200	1320	\N	t	162		2026-12-18 09:27:24.523945+00
1341	32	up	200	1661	\N	t	162		2026-12-18 09:27:24.541888+00
1342	51	up	200	1432	\N	t	162		2026-12-18 09:27:24.678896+00
1343	13	up	200	1190	\N	t	162		2026-12-18 09:27:24.792445+00
1344	20	up	200	1268	\N	t	162		2026-12-18 09:27:25.449218+00
1345	99	up	200	2625	\N	t	162		2026-12-18 09:27:25.640672+00
1346	57	up	200	2856	\N	t	162		2026-12-18 09:27:25.737412+00
1347	9	up	200	3384	\N	t	162		2026-12-18 09:27:26.26509+00
1348	101	up	200	156	\N	t	162		2026-12-18 09:27:28.036827+00
1349	64	up	200	198	\N	t	162		2026-12-18 09:27:28.079118+00
1358	41	up	200	1340	\N	t	162		2026-12-18 09:27:29.221285+00
1360	35	up	200	1360	\N	t	162		2026-12-18 09:27:29.241346+00
1361	70	up	200	1386	\N	t	162		2026-12-18 09:27:29.267321+00
1363	36	up	200	1415	\N	t	162		2026-12-18 09:27:29.295805+00
1364	39	up	200	1466	\N	t	162		2026-12-18 09:27:29.346808+00
1365	61	up	200	1580	\N	t	162		2026-12-18 09:27:29.460613+00
1366	43	up	200	1591	\N	t	162		2026-12-18 09:27:29.472279+00
1367	42	up	200	1930	\N	t	162		2026-12-18 09:27:29.811126+00
1368	28	up	200	2375	\N	t	162		2026-12-18 09:27:30.256508+00
1369	22	up	200	2527	\N	t	162		2026-12-18 09:27:30.408428+00
1370	6	up	200	3268	\N	t	162		2026-12-18 09:27:31.148912+00
1371	25	up	200	3395	\N	t	162		2026-12-18 09:27:31.2761+00
1372	59	up	200	3460	\N	t	162		2026-12-18 09:27:31.34097+00
1373	102	up	200	3330	\N	t	162		2026-12-18 09:27:31.50228+00
1374	2	up	200	1406	\N	t	162		2026-12-18 09:27:39.288357+00
254	1	up	200	1649	\N	t	162		2026-12-18 08:37:19.773512+00
256	1	up	200	1652	\N	t	162		2026-12-18 08:37:39.776274+00
257	2	up	200	344	\N	t	162		2026-12-18 08:37:43.471478+00
264	1	up	200	1576	\N	t	162		2026-12-18 08:38:59.694242+00
265	2	up	200	458	\N	t	162		2026-12-18 08:39:03.579302+00
268	1	up	200	1644	\N	t	162		2026-12-18 08:39:39.757296+00
269	2	up	200	459	\N	t	162		2026-12-18 08:39:43.574325+00
271	2	up	200	685	\N	t	162		2026-12-18 08:40:03.80133+00
272	1	up	200	1856	\N	t	162		2026-12-18 08:40:19.967883+00
273	2	up	200	348	\N	t	162		2026-12-18 08:40:23.463947+00
274	1	up	200	1600	\N	t	162		2026-12-18 08:40:39.626553+00
275	3	up	200	355	\N	t	162		2026-12-18 08:40:41.636655+00
276	3	up	200	74	\N	t	162		2026-12-18 08:40:41.98805+00
277	3	up	200	76	\N	t	162		2026-12-18 08:40:42.33855+00
278	3	up	200	70	\N	t	162		2026-12-18 08:40:42.504999+00
279	3	up	200	75	\N	t	162		2026-12-18 08:40:42.68273+00
280	3	up	200	133	\N	t	162		2026-12-18 08:40:43.085358+00
281	3	up	200	79	\N	t	162		2026-12-18 08:40:43.385858+00
282	2	up	200	398	\N	t	162		2026-12-18 08:40:43.429455+00
283	3	up	200	77	\N	t	162		2026-12-18 08:40:43.758705+00
284	3	up	200	71	\N	t	162		2026-12-18 08:40:44.111146+00
285	3	up	200	85	\N	t	162		2026-12-18 08:40:44.327987+00
286	3	up	200	73	\N	t	162		2026-12-18 08:40:44.697856+00
287	3	up	200	68	\N	t	162		2026-12-18 08:40:45.076808+00
288	3	up	200	72	\N	t	162		2026-12-18 08:40:45.300267+00
289	3	up	200	105	\N	t	162		2026-12-18 08:40:45.538306+00
290	3	up	200	77	\N	t	162		2026-12-18 08:40:45.935347+00
291	3	up	200	392	\N	t	162		2026-12-18 08:40:46.480751+00
292	3	up	200	73	\N	t	162		2026-12-18 08:40:46.79799+00
293	3	up	200	69	\N	t	162		2026-12-18 08:40:47.005755+00
294	3	up	200	70	\N	t	162		2026-12-18 08:40:47.214392+00
295	3	up	200	74	\N	t	162		2026-12-18 08:40:47.422957+00
296	3	up	200	76	\N	t	162		2026-12-18 08:40:47.628939+00
297	3	up	200	70	\N	t	162		2026-12-18 08:40:47.822522+00
298	3	up	200	84	\N	t	162		2026-12-18 08:40:48.025213+00
299	3	up	200	79	\N	t	162		2026-12-18 08:40:48.40576+00
300	3	up	200	81	\N	t	162		2026-12-18 08:40:48.61014+00
301	3	up	200	81	\N	t	162		2026-12-18 08:40:48.805042+00
302	3	up	200	102	\N	t	162		2026-12-18 08:40:49.026822+00
303	3	up	200	104	\N	t	162		2026-12-18 08:40:49.415143+00
304	3	up	200	96	\N	t	162		2026-12-18 08:40:49.623288+00
305	3	up	200	83	\N	t	162		2026-12-18 08:40:49.815528+00
306	3	up	200	77	\N	t	162		2026-12-18 08:40:50.017666+00
307	3	up	200	352	\N	t	162		2026-12-18 08:40:51.493956+00
308	3	up	200	106	\N	t	162		2026-12-18 08:40:51.92537+00
309	3	up	200	209	\N	t	162		2026-12-18 08:40:52.414403+00
310	3	up	200	86	\N	t	162		2026-12-18 08:40:52.703638+00
311	3	up	200	76	\N	t	162		2026-12-18 08:40:52.895769+00
312	3	up	200	98	\N	t	162		2026-12-18 08:40:54.065502+00
313	3	up	200	87	\N	t	162		2026-12-18 08:40:54.434448+00
314	3	up	200	75	\N	t	162		2026-12-18 08:40:54.634722+00
315	3	up	200	78	\N	t	162		2026-12-18 08:40:54.858162+00
316	3	up	200	95	\N	t	162		2026-12-18 08:40:55.235269+00
317	3	up	200	76	\N	t	162		2026-12-18 08:40:55.618928+00
318	3	up	200	80	\N	t	162		2026-12-18 08:40:55.824988+00
319	3	up	200	87	\N	t	162		2026-12-18 08:40:56.029327+00
320	3	up	200	1358	\N	t	162		2026-12-18 08:40:57.505679+00
321	3	up	200	92	\N	t	162		2026-12-18 08:40:57.979782+00
322	3	up	200	85	\N	t	162		2026-12-18 08:40:58.180482+00
323	3	up	200	79	\N	t	162		2026-12-18 08:40:58.388795+00
324	3	up	200	77	\N	t	162		2026-12-18 08:40:58.589032+00
325	1	up	200	585	\N	t	162		2026-12-18 08:40:58.611556+00
326	3	up	200	80	\N	t	162		2026-12-18 08:40:58.815997+00
327	3	up	200	80	\N	t	162		2026-12-18 08:40:59.209579+00
328	3	up	200	72	\N	t	162		2026-12-18 08:40:59.399171+00
329	3	up	200	79	\N	t	162		2026-12-18 08:40:59.613977+00
330	3	up	200	80	\N	t	162		2026-12-18 08:41:00.046004+00
331	3	up	200	72	\N	t	162		2026-12-18 08:41:00.231915+00
332	3	up	200	76	\N	t	162		2026-12-18 08:41:00.43797+00
333	3	up	200	69	\N	t	162		2026-12-18 08:41:00.662313+00
334	3	up	200	78	\N	t	162		2026-12-18 08:41:00.888149+00
335	3	up	200	73	\N	t	162		2026-12-18 08:41:01.283434+00
336	3	up	200	76	\N	t	162		2026-12-18 08:41:01.49297+00
337	3	up	200	80	\N	t	162		2026-12-18 08:41:01.712033+00
338	3	up	200	90	\N	t	162		2026-12-18 08:41:01.909281+00
339	3	up	200	344	\N	t	162		2026-12-18 08:41:02.363739+00
342	3	up	200	73	\N	t	162		2026-12-18 08:41:03.299076+00
343	2	up	200	340	\N	t	162		2026-12-18 08:41:03.367247+00
344	3	up	200	79	\N	t	162		2026-12-18 08:41:03.503841+00
345	3	up	200	93	\N	t	162		2026-12-18 08:41:03.722337+00
352	1	up	200	1548	\N	t	162		2026-12-18 08:41:39.573756+00
353	2	up	200	343	\N	t	162		2026-12-18 08:41:43.366962+00
355	2	up	200	339	\N	t	162		2026-12-18 08:42:03.359938+00
358	1	up	200	1568	\N	t	162		2026-12-18 08:42:39.589366+00
359	2	up	200	348	\N	t	162		2026-12-18 08:42:43.364779+00
360	3	up	200	403	\N	t	162		2026-12-18 08:42:43.420132+00
361	1	up	200	601	\N	t	162		2026-12-18 08:42:58.618543+00
362	3	down	0	240	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:43:03.257264+00
363	2	up	200	400	\N	t	162		2026-12-18 08:43:03.417345+00
1279	4	up	200	152	\N	t	162		2026-12-18 09:27:18.048696+00
1287	10	up	200	193	\N	t	162		2026-12-18 09:27:18.097191+00
1288	3	up	200	1390	\N	t	162		2026-12-18 09:27:19.287598+00
1289	2	up	200	1473	\N	t	162		2026-12-18 09:27:19.376621+00
1290	1	up	200	1709	\N	t	162		2026-12-18 09:27:19.612406+00
1291	37	up	200	115	\N	t	162		2026-12-18 09:27:22.996532+00
1292	95	up	200	122	\N	t	162		2026-12-18 09:27:23.003587+00
1293	94	up	200	130	\N	t	162		2026-12-18 09:27:23.011514+00
1297	54	up	200	148	\N	t	162		2026-12-18 09:27:23.029312+00
1298	74	up	200	152	\N	t	162		2026-12-18 09:27:23.033345+00
1299	96	up	200	161	\N	t	162		2026-12-18 09:27:23.041405+00
1300	93	up	200	166	\N	t	162		2026-12-18 09:27:23.046715+00
1301	47	up	200	207	\N	t	162		2026-12-18 09:27:23.087649+00
1302	33	up	200	96	\N	t	162		2026-12-18 09:27:23.127241+00
1303	73	up	200	111	\N	t	162		2026-12-18 09:27:23.135342+00
1304	53	up	200	117	\N	t	162		2026-12-18 09:27:23.150696+00
1305	104	up	200	107	\N	t	162		2026-12-18 09:27:23.154786+00
1306	16	up	200	123	\N	t	162		2026-12-18 09:27:23.16169+00
1307	60	up	200	184	\N	t	162		2026-12-18 09:27:23.200771+00
1308	66	up	200	121	\N	t	162		2026-12-18 09:27:23.212184+00
1309	48	up	200	191	\N	t	162		2026-12-18 09:27:23.241819+00
1350	68	up	200	198	\N	t	162		2026-12-18 09:27:28.07926+00
1352	76	up	200	128	\N	t	162		2026-12-18 09:27:28.168766+00
1353	92	up	200	118	\N	t	162		2026-12-18 09:27:28.202509+00
1354	72	up	200	127	\N	t	162		2026-12-18 09:27:28.210563+00
1355	75	up	200	136	\N	t	162		2026-12-18 09:27:28.238327+00
1356	69	up	200	118	\N	t	162		2026-12-18 09:27:28.324099+00
1357	26	up	200	1327	\N	t	162		2026-12-18 09:27:29.207703+00
1359	38	up	200	1358	\N	t	162		2026-12-18 09:27:29.239785+00
1375	3	up	200	1414	\N	t	162		2026-12-18 09:27:39.296087+00
1376	1	up	200	1589	\N	t	162		2026-12-18 09:27:39.471448+00
1377	80	up	200	9185	\N	t	162		2026-12-18 09:27:47.066777+00
1379	3	up	200	1449	\N	t	162		2026-12-18 09:27:59.336062+00
1380	1	up	200	1628	\N	t	162		2026-12-18 09:27:59.515551+00
1381	103	up	200	104	\N	t	162		2026-12-18 09:28:17.978262+00
1382	3	up	200	1359	\N	t	162		2026-12-18 09:28:19.232992+00
1383	2	up	200	1390	\N	t	162		2026-12-18 09:28:19.26452+00
1384	1	up	200	1593	\N	t	162		2026-12-18 09:28:19.466816+00
1385	45	up	200	106	\N	t	162		2026-12-18 09:28:22.979859+00
1386	11	up	200	116	\N	t	162		2026-12-18 09:28:22.988238+00
1388	8	up	200	126	\N	t	162		2026-12-18 09:28:22.998723+00
1390	98	up	200	129	\N	t	162		2026-12-18 09:28:23.002708+00
1392	88	up	200	135	\N	t	162		2026-12-18 09:28:23.00867+00
1394	86	up	200	145	\N	t	162		2026-12-18 09:28:23.018326+00
1396	100	up	200	152	\N	t	162		2026-12-18 09:28:23.024469+00
1405	15	up	200	145	\N	t	162		2026-12-18 09:28:28.021579+00
1406	16	up	200	150	\N	t	162		2026-12-18 09:28:28.026504+00
1409	93	up	200	161	\N	t	162		2026-12-18 09:28:28.037026+00
1411	79	up	200	172	\N	t	162		2026-12-18 09:28:28.047805+00
1412	27	up	200	177	\N	t	162		2026-12-18 09:28:28.05327+00
1414	87	up	200	161	\N	t	162		2026-12-18 09:28:28.037502+00
1415	73	up	200	110	\N	t	162		2026-12-18 09:28:28.10508+00
1416	53	up	200	111	\N	t	162		2026-12-18 09:28:28.142247+00
1417	104	up	200	130	\N	t	162		2026-12-18 09:28:28.145966+00
1418	23	up	200	130	\N	t	162		2026-12-18 09:28:28.171371+00
1419	65	up	200	118	\N	t	162		2026-12-18 09:28:28.226072+00
1420	60	up	200	218	\N	t	162		2026-12-18 09:28:28.242663+00
1422	54	up	200	102	\N	t	162		2026-12-18 09:28:28.248421+00
1423	47	up	200	206	\N	t	162		2026-12-18 09:28:28.260393+00
1424	62	up	200	118	\N	t	162		2026-12-18 09:28:28.268271+00
340	3	up	200	74	\N	t	162		2026-12-18 08:41:02.69757+00
341	3	up	200	110	\N	t	162		2026-12-18 08:41:02.936745+00
346	3	up	200	92	\N	t	162		2026-12-18 08:41:04.110422+00
347	3	up	200	117	\N	t	162		2026-12-18 08:41:04.516008+00
348	3	up	200	140	\N	t	162		2026-12-18 08:41:04.936064+00
349	3	up	200	178	\N	t	162		2026-12-18 08:41:05.36621+00
350	1	up	200	1639	\N	t	162		2026-12-18 08:41:19.66352+00
351	2	up	200	509	\N	t	162		2026-12-18 08:41:23.538802+00
354	1	up	200	1671	\N	t	162		2026-12-18 08:41:59.696764+00
356	1	up	200	1579	\N	t	162		2026-12-18 08:42:19.598082+00
357	2	up	200	357	\N	t	162		2026-12-18 08:42:23.377307+00
364	1	up	200	598	\N	t	162		2026-12-18 08:43:18.75037+00
365	3	down	0	236	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:43:23.389551+00
366	2	up	200	380	\N	t	162		2026-12-18 08:43:23.533096+00
367	1	up	200	1579	\N	t	162		2026-12-18 08:43:39.731813+00
368	3	down	0	255	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:43:43.429023+00
369	2	up	200	410	\N	t	162		2026-12-18 08:43:43.584336+00
370	1	up	200	1563	\N	t	162		2026-12-18 08:43:59.718336+00
371	3	down	0	256	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:44:03.412457+00
372	2	up	200	375	\N	t	162		2026-12-18 08:44:03.531336+00
373	1	up	200	1666	\N	t	162		2026-12-18 08:44:19.816605+00
374	3	down	0	375	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:44:23.521611+00
375	2	up	200	764	\N	t	162		2026-12-18 08:44:23.911307+00
376	1	up	200	1624	\N	t	162		2026-12-18 08:44:39.77237+00
377	3	down	0	226	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:44:43.375514+00
378	2	up	200	342	\N	t	162		2026-12-18 08:44:43.491876+00
379	1	up	200	1681	\N	t	162		2026-12-18 08:44:59.828251+00
380	3	down	0	236	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:45:03.387522+00
381	2	up	200	348	\N	t	162		2026-12-18 08:45:03.49987+00
382	1	up	200	1620	\N	t	162		2026-12-18 08:45:19.765144+00
383	3	down	0	247	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:45:23.390783+00
384	2	up	200	385	\N	t	162		2026-12-18 08:45:23.527955+00
385	1	up	200	1600	\N	t	162		2026-12-18 08:45:39.740157+00
386	3	down	0	237	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:45:43.382542+00
387	2	up	200	368	\N	t	162		2026-12-18 08:45:43.513308+00
388	1	up	200	1603	\N	t	162		2026-12-18 08:45:59.742974+00
389	3	down	0	242	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:46:03.38694+00
390	2	up	200	368	\N	t	162		2026-12-18 08:46:03.513205+00
391	1	up	200	1623	\N	t	162		2026-12-18 08:46:19.766652+00
392	3	down	0	228	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:46:23.365546+00
393	2	up	200	361	\N	t	162		2026-12-18 08:46:23.498626+00
394	1	up	200	1593	\N	t	162		2026-12-18 08:46:39.728084+00
395	3	down	0	246	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:46:43.384184+00
396	2	up	200	375	\N	t	162		2026-12-18 08:46:43.512633+00
397	1	down	0	5421	\N	\N	\N	Get "https://baocao.angiang.gov.vn": EOF	2026-12-18 08:47:03.563767+00
398	3	down	0	1257	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:47:04.397121+00
399	2	up	200	1591	\N	t	162		2026-12-18 08:47:04.73055+00
400	3	down	0	1261	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:47:24.397004+00
401	2	up	200	1411	\N	t	162		2026-12-18 08:47:24.546353+00
402	1	up	200	1626	\N	t	162		2026-12-18 08:47:24.762096+00
403	3	down	0	1262	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:47:44.394424+00
404	2	up	200	1510	\N	t	162		2026-12-18 08:47:44.642635+00
405	1	up	200	1699	\N	t	162		2026-12-18 08:47:44.830804+00
406	3	down	0	1261	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:48:04.394418+00
407	2	up	200	1472	\N	t	162		2026-12-18 08:48:04.605944+00
408	1	up	200	1593	\N	t	162		2026-12-18 08:48:04.726148+00
409	3	down	0	1253	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:48:24.381591+00
410	2	up	200	1416	\N	t	162		2026-12-18 08:48:24.544072+00
411	1	up	200	1695	\N	t	162		2026-12-18 08:48:24.82312+00
412	3	down	0	1238	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:48:44.363084+00
413	2	up	200	1352	\N	t	162		2026-12-18 08:48:44.477442+00
414	1	up	200	1584	\N	t	162		2026-12-18 08:48:44.709364+00
415	3	down	0	1227	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:49:05.352195+00
416	2	up	200	1368	\N	t	162		2026-12-18 08:49:05.492822+00
417	1	up	200	1557	\N	t	162		2026-12-18 08:49:05.682342+00
418	3	down	0	1291	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:49:25.414185+00
419	2	up	200	1470	\N	t	162		2026-12-18 08:49:25.593311+00
420	1	up	200	1771	\N	t	162		2026-12-18 08:49:25.894625+00
421	3	down	0	1301	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:49:45.41998+00
422	2	up	200	1498	\N	t	162		2026-12-18 08:49:45.617956+00
423	1	up	200	1762	\N	t	162		2026-12-18 08:49:45.88183+00
424	3	down	0	265	\N	\N	\N	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:50:04.384065+00
425	2	up	200	454	\N	t	162		2026-12-18 08:50:04.572794+00
426	1	up	200	687	\N	t	162		2026-12-18 08:50:04.806365+00
427	3	up	200	1534	\N	t	162		2026-12-18 08:50:25.650083+00
428	1	up	200	1820	\N	t	162		2026-12-18 08:50:25.93626+00
429	2	up	200	1893	\N	t	162		2026-12-18 08:50:26.009178+00
430	2	up	200	1506	\N	t	162		2026-12-18 08:50:45.617701+00
431	3	up	200	1732	\N	t	162		2026-12-18 08:50:45.843888+00
432	1	up	200	1768	\N	t	162		2026-12-18 08:50:45.879086+00
433	2	up	200	1617	\N	t	162		2026-12-18 08:51:05.733248+00
434	3	up	200	1651	\N	t	162		2026-12-18 08:51:05.767452+00
435	1	up	200	1850	\N	t	162		2026-12-18 08:51:05.966402+00
436	3	up	200	396	\N	t	162		2026-12-18 08:51:23.867124+00
437	2	up	200	439	\N	t	162		2026-12-18 08:51:23.9094+00
438	1	up	200	685	\N	t	162		2026-12-18 08:51:24.15612+00
439	3	up	200	1385	\N	t	162		2026-12-18 08:51:44.85998+00
440	2	up	200	1409	\N	t	162		2026-12-18 08:51:44.88368+00
441	1	up	200	1558	\N	t	162		2026-12-18 08:51:45.033164+00
442	3	up	200	1407	\N	t	162		2026-12-18 08:52:04.879326+00
443	2	up	200	1420	\N	t	162		2026-12-18 08:52:04.892588+00
444	1	up	200	1913	\N	t	162		2026-12-18 08:52:05.385493+00
445	3	up	200	1341	\N	t	162		2026-12-18 08:52:24.814425+00
446	2	up	200	1382	\N	t	162		2026-12-18 08:52:24.85553+00
447	1	up	200	1566	\N	t	162		2026-12-18 08:52:25.039712+00
448	3	up	200	1346	\N	t	162		2026-12-18 08:52:44.819555+00
449	2	up	200	1364	\N	t	162		2026-12-18 08:52:44.837309+00
450	1	up	200	1595	\N	t	162		2026-12-18 08:52:45.067854+00
451	2	up	200	410	\N	t	162		2026-12-18 08:53:03.882682+00
452	3	up	200	426	\N	t	162		2026-12-18 08:53:03.897778+00
453	1	up	200	648	\N	t	162		2026-12-18 08:53:04.119574+00
454	3	up	200	1341	\N	t	162		2026-12-18 08:53:24.811+00
455	2	up	200	1402	\N	t	162		2026-12-18 08:53:24.871385+00
456	1	up	200	1584	\N	t	162		2026-12-18 08:53:25.053618+00
457	2	up	200	347	\N	t	162		2026-12-18 08:53:43.80859+00
458	3	up	200	423	\N	t	162		2026-12-18 08:53:43.883867+00
459	1	up	200	533	\N	t	162		2026-12-18 08:53:43.994538+00
460	3	up	200	359	\N	t	162		2026-12-18 08:54:01.915195+00
461	2	up	200	376	\N	t	162		2026-12-18 08:54:01.93264+00
462	1	up	200	918	\N	t	162		2026-12-18 08:54:02.474432+00
463	3	up	200	1333	\N	t	162		2026-12-18 08:54:22.894089+00
464	2	up	200	1386	\N	t	162		2026-12-18 08:54:22.946718+00
465	1	up	200	1567	\N	t	162		2026-12-18 08:54:23.127157+00
466	3	up	200	2235	\N	t	162		2026-12-18 08:54:43.789572+00
467	2	up	200	2297	\N	t	162		2026-12-18 08:54:43.852153+00
468	1	up	200	2474	\N	t	162		2026-12-18 08:54:44.02885+00
469	2	up	200	2223	\N	t	162		2026-12-18 08:55:03.779525+00
470	3	up	200	2224	\N	t	162		2026-12-18 08:55:03.779993+00
471	1	up	200	2449	\N	t	162		2026-12-18 08:55:04.004889+00
472	3	up	200	2228	\N	t	162		2026-12-18 08:55:23.782207+00
473	2	up	200	2306	\N	t	162		2026-12-18 08:55:23.860511+00
474	1	up	200	2444	\N	t	162		2026-12-18 08:55:23.998483+00
475	2	up	200	2224	\N	t	162		2026-12-18 08:55:43.778183+00
476	3	up	200	2233	\N	t	162		2026-12-18 08:55:43.787509+00
477	1	up	200	2435	\N	t	162		2026-12-18 08:55:43.989416+00
478	2	up	200	233	\N	t	162		2026-12-18 08:56:01.787571+00
479	3	up	200	244	\N	t	162		2026-12-18 08:56:01.798469+00
480	1	up	200	470	\N	t	162		2026-12-18 08:56:02.024167+00
481	2	up	200	1431	\N	t	162		2026-12-18 08:56:22.981596+00
482	3	up	200	1498	\N	t	162		2026-12-18 08:56:23.04877+00
483	1	up	200	1674	\N	t	162		2026-12-18 08:56:23.224391+00
484	2	up	200	1460	\N	t	162		2026-12-18 08:56:43.012008+00
485	3	up	200	1493	\N	t	162		2026-12-18 08:56:43.045706+00
486	1	up	200	1969	\N	t	162		2026-12-18 08:56:43.520815+00
487	3	up	200	1422	\N	t	162		2026-12-18 08:57:02.97178+00
488	2	up	200	1454	\N	t	162		2026-12-18 08:57:03.003164+00
489	1	up	200	1655	\N	t	162		2026-12-18 08:57:03.20417+00
493	3	up	200	1413	\N	t	162		2026-12-18 08:57:42.956719+00
494	2	up	200	1473	\N	t	162		2026-12-18 08:57:43.016737+00
495	1	up	200	1639	\N	t	162		2026-12-18 08:57:43.183021+00
496	2	up	200	1418	\N	t	162		2026-12-18 08:58:02.960819+00
497	3	up	200	1424	\N	t	162		2026-12-18 08:58:02.966529+00
498	1	up	200	1595	\N	t	162		2026-12-18 08:58:03.138181+00
499	3	up	200	1465	\N	t	162		2026-12-18 08:58:23.007857+00
500	2	up	200	1478	\N	t	162		2026-12-18 08:58:23.020721+00
501	1	up	200	1645	\N	t	162		2026-12-18 08:58:23.187583+00
502	2	up	200	1707	\N	t	162		2026-12-18 08:58:43.244109+00
503	3	up	200	1713	\N	t	162		2026-12-18 08:58:43.250141+00
504	1	up	200	2357	\N	t	162		2026-12-18 08:58:43.893711+00
1282	97	up	200	159	\N	t	162		2026-12-18 09:27:18.056897+00
1425	49	up	200	120	\N	t	162		2026-12-18 09:28:28.372595+00
1426	63	up	200	118	\N	t	162		2026-12-18 09:28:28.382526+00
1427	40	up	200	181	\N	t	162		2026-12-18 09:28:28.411545+00
1428	34	up	200	165	\N	t	162		2026-12-18 09:28:28.438379+00
1429	37	up	200	98	\N	t	162		2026-12-18 09:28:28.483604+00
1430	67	up	200	117	\N	t	162		2026-12-18 09:28:28.532412+00
1431	84	up	200	112	\N	t	162		2026-12-18 09:28:28.553639+00
1432	56	up	200	182	\N	t	162		2026-12-18 09:28:28.560276+00
1433	74	up	200	105	\N	t	162		2026-12-18 09:28:28.642271+00
1434	66	up	200	119	\N	t	162		2026-12-18 09:28:28.676833+00
1435	71	up	200	113	\N	t	162		2026-12-18 09:28:28.759536+00
1436	21	up	200	145	\N	t	162		2026-12-18 09:28:28.826803+00
1437	96	up	200	110	\N	t	162		2026-12-18 09:28:28.873862+00
1438	85	up	200	113	\N	t	162		2026-12-18 09:28:28.944509+00
1439	94	up	200	111	\N	t	162		2026-12-18 09:28:28.988647+00
1440	95	up	200	134	\N	t	162		2026-12-18 09:28:29.081633+00
1444	30	up	200	1421	\N	t	162		2026-12-18 09:28:29.297236+00
1445	7	up	200	1262	\N	t	162		2026-12-18 09:28:29.320301+00
1446	29	up	200	1511	\N	t	162		2026-12-18 09:28:29.387565+00
1460	68	up	200	161	\N	t	162		2026-12-18 09:28:33.033076+00
1461	92	up	200	167	\N	t	162		2026-12-18 09:28:33.039128+00
1462	72	up	200	174	\N	t	162		2026-12-18 09:28:33.046357+00
1463	77	up	200	182	\N	t	162		2026-12-18 09:28:33.053944+00
1465	101	up	200	197	\N	t	162		2026-12-18 09:28:33.068515+00
1470	35	up	200	1376	\N	t	162		2026-12-18 09:28:34.248545+00
1475	5	up	200	1246	\N	t	162		2026-12-18 09:28:34.318156+00
1476	70	up	200	1337	\N	t	162		2026-12-18 09:28:34.379497+00
1477	43	up	200	1538	\N	t	162		2026-12-18 09:28:34.409622+00
1478	42	up	200	1761	\N	t	162		2026-12-18 09:28:34.810945+00
1479	28	up	200	2248	\N	t	162		2026-12-18 09:28:35.119419+00
1480	22	up	200	2691	\N	t	162		2026-12-18 09:28:35.562953+00
1481	6	up	200	3362	\N	t	162		2026-12-18 09:28:36.233365+00
1482	25	up	200	3534	\N	t	162		2026-12-18 09:28:36.405652+00
1483	59	up	200	3639	\N	t	162		2026-12-18 09:28:36.511476+00
1484	102	up	200	3482	\N	t	162		2026-12-18 09:28:36.519588+00
1485	3	up	200	1390	\N	t	162		2026-12-18 09:28:39.25993+00
1486	2	up	200	1446	\N	t	162		2026-12-18 09:28:39.316862+00
1487	1	up	200	1600	\N	t	162		2026-12-18 09:28:39.470334+00
1488	80	up	200	2083	\N	t	162		2026-12-18 09:28:49.952886+00
1604	2	up	200	1449	\N	t	162		2026-12-18 09:30:19.306646+00
1605	1	up	200	1603	\N	t	162		2026-12-18 09:30:19.460013+00
1606	103	up	200	99	\N	t	162		2026-12-18 09:30:27.956927+00
1607	45	up	200	137	\N	t	162		2026-12-18 09:30:33.001557+00
1609	50	up	200	147	\N	t	162		2026-12-18 09:30:33.011877+00
1610	100	up	200	157	\N	t	162		2026-12-18 09:30:33.020514+00
1613	88	up	200	162	\N	t	162		2026-12-18 09:30:33.02717+00
1627	62	up	200	163	\N	t	162		2026-12-18 09:30:38.028193+00
1630	104	up	200	170	\N	t	162		2026-12-18 09:30:38.037883+00
1633	95	up	200	173	\N	t	162		2026-12-18 09:30:38.038165+00
1634	27	up	200	184	\N	t	162		2026-12-18 09:30:38.048405+00
1638	48	up	200	214	\N	t	162		2026-12-18 09:30:38.081849+00
1730	90	up	200	138	\N	t	162		2026-12-18 09:31:37.984548+00
1748	33	up	200	117	\N	t	162		2026-12-18 09:31:43.150334+00
1749	37	up	200	134	\N	t	162		2026-12-18 09:31:43.162805+00
490	2	up	200	1421	\N	t	162		2026-12-18 08:57:22.967836+00
491	3	up	200	1433	\N	t	162		2026-12-18 08:57:22.980091+00
492	1	up	200	1624	\N	t	162		2026-12-18 08:57:23.170568+00
505	3	up	200	431	\N	t	162		2026-12-18 08:59:01.362053+00
506	2	up	200	490	\N	t	162		2026-12-18 08:59:01.420847+00
507	1	up	200	1015	\N	t	162		2026-12-18 08:59:01.945932+00
508	3	up	200	440	\N	t	162		2026-12-18 08:59:21.37443+00
509	2	up	200	451	\N	t	162		2026-12-18 08:59:21.386108+00
510	1	up	200	692	\N	t	162		2026-12-18 08:59:21.627016+00
511	2	up	200	1417	\N	t	162		2026-12-18 08:59:42.351062+00
512	3	up	200	1464	\N	t	162		2026-12-18 08:59:42.397614+00
513	1	up	200	1623	\N	t	162		2026-12-18 08:59:42.5564+00
514	3	up	200	1394	\N	t	162		2026-12-18 09:00:02.326624+00
515	2	up	200	1450	\N	t	162		2026-12-18 09:00:02.382308+00
516	1	up	200	1640	\N	t	162		2026-12-18 09:00:02.573081+00
517	3	up	200	1403	\N	t	162		2026-12-18 09:00:22.332591+00
518	2	up	200	1430	\N	t	162		2026-12-18 09:00:22.359485+00
519	1	up	200	1687	\N	t	162		2026-12-18 09:00:22.616754+00
520	3	up	200	1433	\N	t	162		2026-12-18 09:00:42.360158+00
521	2	up	200	1489	\N	t	162		2026-12-18 09:00:42.416206+00
522	1	up	200	1712	\N	t	162		2026-12-18 09:00:42.639413+00
523	3	up	200	410	\N	t	162		2026-12-18 09:01:01.336499+00
524	2	up	200	501	\N	t	162		2026-12-18 09:01:01.42748+00
525	1	up	200	691	\N	t	162		2026-12-18 09:01:01.617654+00
526	2	up	200	456	\N	t	162		2026-12-18 09:01:18.894494+00
527	3	up	200	468	\N	t	162		2026-12-18 09:01:18.90583+00
528	1	up	200	669	\N	t	162		2026-12-18 09:01:19.106423+00
529	3	up	200	287	\N	t	162		2026-12-18 09:01:38.721688+00
530	2	up	200	343	\N	t	162		2026-12-18 09:01:38.77712+00
531	1	up	200	540	\N	t	162		2026-12-18 09:01:38.97443+00
532	3	up	200	1317	\N	t	162		2026-12-18 09:01:59.756467+00
533	2	up	200	1348	\N	t	162		2026-12-18 09:01:59.786604+00
534	1	up	200	1598	\N	t	162		2026-12-18 09:02:00.036883+00
535	3	up	200	1591	\N	t	162		2026-12-18 09:02:20.023344+00
536	1	up	200	1626	\N	t	162		2026-12-18 09:02:20.058004+00
537	2	up	200	2944	\N	t	162		2026-12-18 09:02:21.37625+00
538	3	up	200	380	\N	t	162		2026-12-18 09:02:38.815197+00
539	2	up	200	392	\N	t	162		2026-12-18 09:02:38.827566+00
540	1	up	200	552	\N	t	162		2026-12-18 09:02:38.986968+00
541	3	up	200	1390	\N	t	162		2026-12-18 09:02:59.824925+00
542	2	up	200	1396	\N	t	162		2026-12-18 09:02:59.831042+00
543	1	up	200	1736	\N	t	162		2026-12-18 09:03:00.170439+00
544	3	up	200	323	\N	t	162		2026-12-18 09:03:18.75611+00
545	2	up	200	359	\N	t	162		2026-12-18 09:03:18.791981+00
546	1	up	200	573	\N	t	162		2026-12-18 09:03:19.005315+00
547	3	up	200	1320	\N	t	162		2026-12-18 09:03:39.748248+00
548	2	up	200	1347	\N	t	162		2026-12-18 09:03:39.775731+00
549	1	up	200	1543	\N	t	162		2026-12-18 09:03:39.971144+00
550	3	up	200	311	\N	t	162		2026-12-18 09:03:58.739807+00
551	2	up	200	338	\N	t	162		2026-12-18 09:03:58.767137+00
552	1	up	200	576	\N	t	162		2026-12-18 09:03:59.004687+00
553	3	up	200	1397	\N	t	162		2026-12-18 09:04:19.825352+00
554	2	up	200	1406	\N	t	162		2026-12-18 09:04:19.833792+00
555	1	up	200	1606	\N	t	162		2026-12-18 09:04:20.033626+00
556	3	up	200	1373	\N	t	162		2026-12-18 09:04:39.797029+00
557	2	up	200	1493	\N	t	162		2026-12-18 09:04:39.917128+00
558	1	up	200	1603	\N	t	162		2026-12-18 09:04:40.027245+00
559	2	up	200	1394	\N	t	162		2026-12-18 09:04:59.820246+00
560	3	up	200	1405	\N	t	162		2026-12-18 09:04:59.831003+00
561	1	up	200	1598	\N	t	162		2026-12-18 09:05:00.024499+00
562	2	up	200	1900	\N	t	162		2026-12-18 09:05:20.323557+00
563	3	up	200	2286	\N	t	162		2026-12-18 09:05:20.709285+00
564	1	up	200	3039	\N	t	162		2026-12-18 09:05:21.462631+00
565	2	up	200	2610	\N	t	162		2026-12-18 09:05:41.029113+00
566	3	up	200	3406	\N	t	162		2026-12-18 09:05:41.825127+00
567	1	up	200	4371	\N	t	162		2026-12-18 09:05:42.790163+00
568	3	up	200	1346	\N	t	162		2026-12-18 09:05:59.768786+00
569	2	up	200	1363	\N	t	162		2026-12-18 09:05:59.785126+00
570	1	up	200	1565	\N	t	162		2026-12-18 09:05:59.98748+00
571	3	up	200	1383	\N	t	162		2026-12-18 09:06:19.803851+00
572	2	up	200	1509	\N	t	162		2026-12-18 09:06:19.929676+00
573	1	up	200	1662	\N	t	162		2026-12-18 09:06:20.0827+00
574	3	up	200	1428	\N	t	162		2026-12-18 09:06:39.842614+00
575	2	up	200	1470	\N	t	162		2026-12-18 09:06:39.884602+00
576	1	up	200	1625	\N	t	162		2026-12-18 09:06:40.039121+00
577	2	up	200	1428	\N	t	162		2026-12-18 09:06:59.846424+00
578	3	up	200	1444	\N	t	162		2026-12-18 09:06:59.861567+00
579	1	up	200	1651	\N	t	162		2026-12-18 09:07:00.069354+00
586	3	up	200	434	\N	t	162		2026-12-18 09:07:58.847318+00
587	2	up	200	504	\N	t	162		2026-12-18 09:07:58.91759+00
588	1	up	200	783	\N	t	162		2026-12-18 09:07:59.196509+00
589	2	up	200	428	\N	t	162		2026-12-18 09:08:18.833194+00
590	3	up	200	456	\N	t	162		2026-12-18 09:08:18.861435+00
591	1	up	200	706	\N	t	162		2026-12-18 09:08:19.110379+00
1283	86	up	200	157	\N	t	162		2026-12-18 09:27:18.061231+00
1489	3	up	200	1387	\N	t	162		2026-12-18 09:28:59.25629+00
1490	2	up	200	1445	\N	t	162		2026-12-18 09:28:59.314834+00
1491	1	up	200	1617	\N	t	162		2026-12-18 09:28:59.48633+00
1492	3	up	200	1398	\N	t	162		2026-12-18 09:29:19.267779+00
1493	2	up	200	1422	\N	t	162		2026-12-18 09:29:19.291547+00
1494	1	up	200	1621	\N	t	162		2026-12-18 09:29:19.490798+00
1495	103	up	200	106	\N	t	162		2026-12-18 09:29:22.972773+00
1496	50	up	200	125	\N	t	162		2026-12-18 09:29:27.989533+00
1497	100	up	200	134	\N	t	162		2026-12-18 09:29:27.999108+00
1498	55	up	200	146	\N	t	162		2026-12-18 09:29:28.010262+00
1499	11	up	200	148	\N	t	162		2026-12-18 09:29:28.013944+00
1501	45	up	200	154	\N	t	162		2026-12-18 09:29:28.018809+00
1503	4	up	200	157	\N	t	162		2026-12-18 09:29:28.021766+00
1505	17	up	200	161	\N	t	162		2026-12-18 09:29:28.025437+00
1506	19	up	200	164	\N	t	162		2026-12-18 09:29:28.02921+00
1514	65	up	200	140	\N	t	162		2026-12-18 09:29:33.007749+00
1516	94	up	200	157	\N	t	162		2026-12-18 09:29:33.024581+00
1517	91	up	200	163	\N	t	162		2026-12-18 09:29:33.031135+00
1518	14	up	200	170	\N	t	162		2026-12-18 09:29:33.0378+00
1519	67	up	200	173	\N	t	162		2026-12-18 09:29:33.040726+00
1520	85	up	200	178	\N	t	162		2026-12-18 09:29:33.045888+00
1521	54	up	200	186	\N	t	162		2026-12-18 09:29:33.054499+00
1532	84	up	200	117	\N	t	162		2026-12-18 09:29:33.239607+00
1535	53	up	200	121	\N	t	162		2026-12-18 09:29:33.322014+00
1537	33	up	200	81	\N	t	162		2026-12-18 09:29:33.325323+00
1538	78	up	200	151	\N	t	162		2026-12-18 09:29:33.336311+00
1539	23	up	200	126	\N	t	162		2026-12-18 09:29:33.340407+00
1540	79	up	200	114	\N	t	162		2026-12-18 09:29:33.356987+00
1541	73	up	200	134	\N	t	162		2026-12-18 09:29:33.43524+00
1542	16	up	200	131	\N	t	162		2026-12-18 09:29:33.456527+00
1543	104	up	200	135	\N	t	162		2026-12-18 09:29:33.460904+00
1544	60	up	200	172	\N	t	162		2026-12-18 09:29:33.512002+00
1545	48	up	200	182	\N	t	162		2026-12-18 09:29:33.541676+00
1546	71	up	200	112	\N	t	162		2026-12-18 09:29:33.576474+00
1547	96	up	200	110	\N	t	162		2026-12-18 09:29:33.625518+00
1548	74	up	200	113	\N	t	162		2026-12-18 09:29:33.657885+00
1549	83	up	200	112	\N	t	162		2026-12-18 09:29:33.691926+00
1550	66	up	200	123	\N	t	162		2026-12-18 09:29:33.752183+00
1551	40	up	200	180	\N	t	162		2026-12-18 09:29:33.840788+00
1552	12	up	200	1390	\N	t	162		2026-12-18 09:29:34.257408+00
1557	7	up	200	1510	\N	t	162		2026-12-18 09:29:34.377851+00
1558	18	up	200	1401	\N	t	162		2026-12-18 09:29:34.445809+00
1559	20	up	200	1438	\N	t	162		2026-12-18 09:29:34.479128+00
1560	29	up	200	1628	\N	t	162		2026-12-18 09:29:34.495798+00
1608	82	up	200	145	\N	t	162		2026-12-18 09:30:33.009836+00
1611	86	up	200	157	\N	t	162		2026-12-18 09:30:33.020471+00
1612	17	up	200	147	\N	t	162		2026-12-18 09:30:33.011743+00
1614	98	up	200	163	\N	t	162		2026-12-18 09:30:33.027263+00
1616	97	up	200	169	\N	t	162		2026-12-18 09:30:33.033642+00
1622	10	up	200	193	\N	t	162		2026-12-18 09:30:33.057929+00
1623	55	up	200	358	\N	t	162		2026-12-18 09:30:33.222523+00
1624	85	up	200	144	\N	t	162		2026-12-18 09:30:38.009927+00
1625	84	up	200	149	\N	t	162		2026-12-18 09:30:38.016998+00
1626	54	up	200	162	\N	t	162		2026-12-18 09:30:38.028039+00
1628	91	up	200	163	\N	t	162		2026-12-18 09:30:38.031193+00
1629	96	up	200	169	\N	t	162		2026-12-18 09:30:38.037606+00
1632	65	up	200	181	\N	t	162		2026-12-18 09:30:38.047334+00
1635	14	up	200	189	\N	t	162		2026-12-18 09:30:38.054197+00
1636	71	up	200	181	\N	t	162		2026-12-18 09:30:38.048822+00
1637	21	up	200	213	\N	t	162		2026-12-18 09:30:38.081612+00
1639	56	up	200	237	\N	t	162		2026-12-18 09:30:38.105585+00
1640	37	up	200	98	\N	t	162		2026-12-18 09:30:38.14132+00
1641	83	up	200	126	\N	t	162		2026-12-18 09:30:38.147443+00
1642	67	up	200	130	\N	t	162		2026-12-18 09:30:38.187042+00
1643	40	up	200	184	\N	t	162		2026-12-18 09:30:38.21898+00
580	3	up	200	1376	\N	t	162		2026-12-18 09:07:19.792257+00
581	1	up	200	1649	\N	t	162		2026-12-18 09:07:20.06579+00
582	2	up	200	1694	\N	t	162		2026-12-18 09:07:20.110506+00
583	3	up	200	1393	\N	t	162		2026-12-18 09:07:39.803272+00
584	2	up	200	1458	\N	t	162		2026-12-18 09:07:39.869036+00
585	1	up	200	1657	\N	t	162		2026-12-18 09:07:40.068156+00
592	3	up	200	404	\N	t	162		2026-12-18 09:08:39.239641+00
593	2	up	200	493	\N	t	162		2026-12-18 09:08:39.329563+00
594	1	up	200	613	\N	t	162		2026-12-18 09:08:39.447773+00
595	3	up	200	1440	\N	t	162		2026-12-18 09:09:00.266711+00
596	2	up	200	1461	\N	t	162		2026-12-18 09:09:00.287709+00
597	1	up	200	1617	\N	t	162		2026-12-18 09:09:00.444096+00
598	3	up	200	1396	\N	t	162		2026-12-18 09:09:20.2242+00
599	2	up	200	1426	\N	t	162		2026-12-18 09:09:20.25431+00
600	1	up	200	1678	\N	t	162		2026-12-18 09:09:20.506222+00
601	3	up	200	1561	\N	t	162		2026-12-18 09:09:40.387409+00
602	2	up	200	1591	\N	t	162		2026-12-18 09:09:40.416894+00
603	1	up	200	1795	\N	t	162		2026-12-18 09:09:40.621159+00
604	3	up	200	1365	\N	t	162		2026-12-18 09:10:00.188363+00
605	2	up	200	1480	\N	t	162		2026-12-18 09:10:00.303472+00
606	1	up	200	1680	\N	t	162		2026-12-18 09:10:00.503212+00
607	3	up	200	1531	\N	t	162		2026-12-18 09:10:20.351199+00
608	1	up	200	1795	\N	t	162		2026-12-18 09:10:20.614732+00
609	2	up	200	2542	\N	t	162		2026-12-18 09:10:21.361732+00
610	3	up	200	1380	\N	t	162		2026-12-18 09:10:40.199783+00
611	2	up	200	1418	\N	t	162		2026-12-18 09:10:40.237781+00
612	1	up	200	1620	\N	t	162		2026-12-18 09:10:40.439696+00
613	2	up	200	1432	\N	t	162		2026-12-18 09:11:00.254303+00
614	3	up	200	1461	\N	t	162		2026-12-18 09:11:00.28284+00
615	1	up	200	1644	\N	t	162		2026-12-18 09:11:00.465274+00
616	2	up	200	1467	\N	t	162		2026-12-18 09:11:20.281311+00
617	3	up	200	1490	\N	t	162		2026-12-18 09:11:20.30438+00
618	1	up	200	1665	\N	t	162		2026-12-18 09:11:20.479016+00
619	3	up	200	1376	\N	t	162		2026-12-18 09:11:40.191568+00
620	2	up	200	1409	\N	t	162		2026-12-18 09:11:40.224432+00
621	1	up	200	1629	\N	t	162		2026-12-18 09:11:40.443575+00
622	3	up	200	1443	\N	t	162		2026-12-18 09:12:00.260763+00
623	2	up	200	1478	\N	t	162		2026-12-18 09:12:00.295684+00
624	1	up	200	1617	\N	t	162		2026-12-18 09:12:00.433982+00
625	3	up	200	433	\N	t	162		2026-12-18 09:12:19.247897+00
626	2	up	200	471	\N	t	162		2026-12-18 09:12:19.286477+00
627	1	up	200	706	\N	t	162		2026-12-18 09:12:19.520566+00
628	2	up	200	1431	\N	t	162		2026-12-18 09:12:38.557887+00
629	3	up	200	1430	\N	t	162		2026-12-18 09:12:38.557773+00
630	1	up	200	1645	\N	t	162		2026-12-18 09:12:38.771986+00
631	2	up	200	1472	\N	t	162		2026-12-18 09:12:58.595962+00
632	3	up	200	1485	\N	t	162		2026-12-18 09:12:58.609503+00
633	1	up	200	1692	\N	t	162		2026-12-18 09:12:58.815862+00
634	3	up	200	1507	\N	t	162		2026-12-18 09:13:18.626249+00
635	2	up	200	1532	\N	t	162		2026-12-18 09:13:18.6513+00
636	1	up	200	1739	\N	t	162		2026-12-18 09:13:18.858325+00
637	2	up	200	1416	\N	t	162		2026-12-18 09:13:38.535726+00
638	3	up	200	1424	\N	t	162		2026-12-18 09:13:38.54381+00
639	1	up	200	1663	\N	t	162		2026-12-18 09:13:38.78269+00
640	2	up	200	417	\N	t	162		2026-12-18 09:13:57.536241+00
641	3	up	200	423	\N	t	162		2026-12-18 09:13:57.542051+00
642	1	up	200	660	\N	t	162		2026-12-18 09:13:57.779155+00
643	3	up	200	1417	\N	t	162		2026-12-18 09:14:18.533043+00
644	2	up	200	1528	\N	t	162		2026-12-18 09:14:18.644829+00
645	1	up	200	1749	\N	t	162		2026-12-18 09:14:18.864883+00
646	3	up	200	1398	\N	t	162		2026-12-18 09:14:38.510811+00
647	2	up	200	1477	\N	t	162		2026-12-18 09:14:38.589563+00
648	1	up	200	1664	\N	t	162		2026-12-18 09:14:38.776611+00
649	3	up	200	419	\N	t	162		2026-12-18 09:14:57.529573+00
650	2	up	200	476	\N	t	162		2026-12-18 09:14:57.586492+00
651	1	up	200	747	\N	t	162		2026-12-18 09:14:57.857605+00
652	3	up	200	1392	\N	t	162		2026-12-18 09:15:18.502308+00
653	2	up	200	1423	\N	t	162		2026-12-18 09:15:18.532481+00
654	1	up	200	1635	\N	t	162		2026-12-18 09:15:18.744987+00
655	3	up	200	1439	\N	t	162		2026-12-18 09:15:38.544521+00
656	2	up	200	1467	\N	t	162		2026-12-18 09:15:38.572765+00
657	1	up	200	1675	\N	t	162		2026-12-18 09:15:38.779326+00
658	2	up	200	1451	\N	t	162		2026-12-18 09:15:59.059623+00
659	3	up	200	1465	\N	t	162		2026-12-18 09:15:59.073556+00
660	1	up	200	1650	\N	t	162		2026-12-18 09:15:59.258729+00
661	3	up	200	1450	\N	t	162		2026-12-18 09:16:19.059793+00
662	1	up	200	1622	\N	t	162		2026-12-18 09:16:19.231635+00
663	2	up	200	1681	\N	t	162		2026-12-18 09:16:19.290104+00
665	2	up	200	1481	\N	t	162		2026-12-18 09:16:39.086301+00
666	1	up	200	1623	\N	t	162		2026-12-18 09:16:39.228337+00
668	2	up	200	1425	\N	t	162		2026-12-18 09:16:59.032437+00
669	1	up	200	1646	\N	t	162		2026-12-18 09:16:59.252668+00
673	3	up	200	1414	\N	t	162		2026-12-18 09:17:39.016937+00
674	2	up	200	1462	\N	t	162		2026-12-18 09:17:39.065073+00
675	1	up	200	1637	\N	t	162		2026-12-18 09:17:39.239684+00
676	2	up	200	2680	\N	t	162		2026-12-18 09:18:00.281869+00
677	3	up	200	3492	\N	t	162		2026-12-18 09:18:01.093724+00
678	1	up	200	4324	\N	t	162		2026-12-18 09:18:01.925901+00
706	3	up	200	1380	\N	t	162		2026-12-18 09:21:18.963653+00
707	2	up	200	1432	\N	t	162		2026-12-18 09:21:19.015764+00
708	1	up	200	1696	\N	t	162		2026-12-18 09:21:19.279796+00
709	3	up	200	377	\N	t	162		2026-12-18 09:21:37.960594+00
710	2	up	200	454	\N	t	162		2026-12-18 09:21:38.037701+00
711	1	up	200	661	\N	t	162		2026-12-18 09:21:38.244764+00
1285	98	up	200	166	\N	t	162		2026-12-18 09:27:18.063377+00
1500	82	up	200	151	\N	t	162		2026-12-18 09:29:28.015892+00
1502	88	up	200	154	\N	t	162		2026-12-18 09:29:28.019063+00
1504	86	up	200	159	\N	t	162		2026-12-18 09:29:28.023484+00
1507	90	up	200	166	\N	t	162		2026-12-18 09:29:28.030822+00
1512	10	up	200	186	\N	t	162		2026-12-18 09:29:28.051201+00
1615	4	up	200	147	\N	t	162		2026-12-18 09:30:33.011113+00
1644	15	up	200	132	\N	t	162		2026-12-18 09:30:38.219074+00
1645	47	up	200	202	\N	t	162		2026-12-18 09:30:38.26126+00
1646	34	up	200	187	\N	t	162		2026-12-18 09:30:38.296406+00
1647	66	up	200	118	\N	t	162		2026-12-18 09:30:38.340747+00
1648	74	up	200	124	\N	t	162		2026-12-18 09:30:38.346725+00
1649	23	up	200	120	\N	t	162		2026-12-18 09:30:38.385298+00
1650	63	up	200	115	\N	t	162		2026-12-18 09:30:38.414856+00
1651	81	up	200	111	\N	t	162		2026-12-18 09:30:38.460979+00
1655	94	up	200	116	\N	t	162		2026-12-18 09:30:38.649774+00
1656	89	up	200	110	\N	t	162		2026-12-18 09:30:38.762963+00
1657	33	up	200	89	\N	t	162		2026-12-18 09:30:38.855793+00
1658	51	up	200	1237	\N	t	162		2026-12-18 09:30:39.101532+00
1659	20	up	200	1268	\N	t	162		2026-12-18 09:30:39.13317+00
1660	12	up	200	1213	\N	t	162		2026-12-18 09:30:39.227345+00
1661	13	up	200	1378	\N	t	162		2026-12-18 09:30:39.243394+00
1662	46	up	200	1189	\N	t	162		2026-12-18 09:30:39.250483+00
1663	3	up	200	1409	\N	t	162		2026-12-18 09:30:39.273832+00
1664	93	up	200	175	\N	t	162		2026-12-18 09:30:39.312304+00
1667	78	up	200	112	\N	t	162		2026-12-18 09:30:39.365621+00
1669	87	up	200	105	\N	t	162		2026-12-18 09:30:39.381431+00
1683	57	up	200	3013	\N	t	162		2026-12-18 09:30:41.666413+00
1685	68	up	200	406	\N	t	162		2026-12-18 09:30:43.260216+00
1686	92	up	200	469	\N	t	162		2026-12-18 09:30:43.323295+00
1688	77	up	200	474	\N	t	162		2026-12-18 09:30:43.32684+00
1691	76	up	200	272	\N	t	162		2026-12-18 09:30:43.617486+00
1692	72	up	200	301	\N	t	162		2026-12-18 09:30:43.629493+00
1693	26	up	200	1567	\N	t	162		2026-12-18 09:30:44.419693+00
1694	41	up	200	1589	\N	t	162		2026-12-18 09:30:44.443121+00
1695	39	up	200	1597	\N	t	162		2026-12-18 09:30:44.449881+00
1696	38	up	200	1603	\N	t	162		2026-12-18 09:30:44.457296+00
1697	35	up	200	1656	\N	t	162		2026-12-18 09:30:44.508237+00
1698	61	up	200	6562	\N	t	162		2026-12-18 09:30:49.413426+00
1699	36	up	200	6568	\N	t	162		2026-12-18 09:30:49.42204+00
1701	70	up	200	6208	\N	t	162		2026-12-18 09:30:49.476618+00
1702	5	up	200	6208	\N	t	162		2026-12-18 09:30:49.537832+00
1703	42	up	200	6994	\N	t	162		2026-12-18 09:30:49.846264+00
1704	28	up	200	7134	\N	t	162		2026-12-18 09:30:50.460771+00
1705	22	up	200	7644	\N	t	162		2026-12-18 09:30:50.496085+00
1706	6	up	200	8518	\N	t	162		2026-12-18 09:30:51.370676+00
1707	25	up	200	8654	\N	t	162		2026-12-18 09:30:51.506494+00
1708	59	up	200	8689	\N	t	162		2026-12-18 09:30:51.541438+00
1709	102	up	200	8355	\N	t	162		2026-12-18 09:30:51.622857+00
1731	17	up	200	140	\N	t	162		2026-12-18 09:31:37.986226+00
1750	67	up	200	138	\N	t	162		2026-12-18 09:31:43.183831+00
1751	34	up	200	202	\N	t	162		2026-12-18 09:31:43.21995+00
1752	40	up	200	208	\N	t	162		2026-12-18 09:31:43.235876+00
1753	47	up	200	216	\N	t	162		2026-12-18 09:31:43.246106+00
1754	66	up	200	105	\N	t	162		2026-12-18 09:31:43.271094+00
1755	62	up	200	130	\N	t	162		2026-12-18 09:31:43.317495+00
664	3	up	200	1435	\N	t	162		2026-12-18 09:16:39.040702+00
667	3	up	200	1415	\N	t	162		2026-12-18 09:16:59.022364+00
670	3	up	200	369	\N	t	162		2026-12-18 09:17:17.972719+00
671	2	up	200	438	\N	t	162		2026-12-18 09:17:18.042574+00
672	1	up	200	596	\N	t	162		2026-12-18 09:17:18.200424+00
679	2	up	200	2721	\N	t	162		2026-12-18 09:18:20.318953+00
680	3	up	200	3727	\N	t	162		2026-12-18 09:18:21.324826+00
681	1	up	200	4616	\N	t	162		2026-12-18 09:18:22.214553+00
682	2	up	200	2571	\N	t	162		2026-12-18 09:18:40.166933+00
683	3	up	200	3299	\N	t	162		2026-12-18 09:18:40.894952+00
684	1	up	200	4361	\N	t	162		2026-12-18 09:18:41.956751+00
685	2	up	200	1612	\N	t	162		2026-12-18 09:18:59.207215+00
686	3	up	200	2522	\N	t	162		2026-12-18 09:19:00.116691+00
687	1	up	200	4536	\N	t	162		2026-12-18 09:19:02.130645+00
688	2	up	200	2675	\N	t	162		2026-12-18 09:19:20.269507+00
689	3	up	200	3400	\N	t	162		2026-12-18 09:19:20.994063+00
690	1	up	200	4279	\N	t	162		2026-12-18 09:19:21.872901+00
691	2	up	200	2672	\N	t	162		2026-12-18 09:19:40.263914+00
692	3	up	200	3467	\N	t	162		2026-12-18 09:19:41.059092+00
693	1	up	200	4291	\N	t	162		2026-12-18 09:19:41.882805+00
694	2	up	200	1631	\N	t	162		2026-12-18 09:19:59.223322+00
695	3	up	200	2260	\N	t	162		2026-12-18 09:19:59.853192+00
696	1	up	200	3167	\N	t	162		2026-12-18 09:20:00.759669+00
697	2	up	200	2835	\N	t	162		2026-12-18 09:20:20.426689+00
698	3	up	200	3322	\N	t	162		2026-12-18 09:20:20.913752+00
699	1	up	200	4356	\N	t	162		2026-12-18 09:20:21.948248+00
700	3	up	200	1457	\N	t	162		2026-12-18 09:20:39.044961+00
701	2	up	200	1486	\N	t	162		2026-12-18 09:20:39.073752+00
702	1	up	200	1710	\N	t	162		2026-12-18 09:20:39.297731+00
703	3	up	200	390	\N	t	162		2026-12-18 09:20:57.977575+00
704	2	up	200	413	\N	t	162		2026-12-18 09:20:58.000071+00
705	1	up	200	701	\N	t	162		2026-12-18 09:20:58.287516+00
712	45	up	200	1338	\N	t	162		2026-12-18 09:21:58.920204+00
713	33	up	200	1353	\N	t	162		2026-12-18 09:21:58.935271+00
714	16	up	200	1371	\N	t	162		2026-12-18 09:21:58.953846+00
715	8	up	200	1371	\N	t	162		2026-12-18 09:21:58.953704+00
716	82	up	200	1378	\N	t	162		2026-12-18 09:21:58.960636+00
717	11	up	200	1372	\N	t	162		2026-12-18 09:21:58.953825+00
718	14	up	200	1387	\N	t	162		2026-12-18 09:21:58.969736+00
719	83	up	200	1400	\N	t	162		2026-12-18 09:21:58.982809+00
720	97	up	200	1400	\N	t	162		2026-12-18 09:21:58.982687+00
721	105	down	0	1406	\N	\N	\N	Get "https://khukienhai.angiang.gov.vn": dial tcp: lookup khukienhai.angiang.gov.vn on 127.0.0.11:53: no such host	2026-12-18 09:21:58.98792+00
722	15	up	200	1407	\N	t	162		2026-12-18 09:21:58.989357+00
723	96	up	200	1412	\N	t	162		2026-12-18 09:21:58.994625+00
724	10	up	200	1416	\N	t	162		2026-12-18 09:21:58.998565+00
725	98	up	200	320	\N	t	162		2026-12-18 09:21:59.24691+00
726	84	up	200	345	\N	t	162		2026-12-18 09:21:59.3034+00
727	86	up	200	340	\N	t	162		2026-12-18 09:21:59.311126+00
728	50	up	200	329	\N	t	162		2026-12-18 09:21:59.323103+00
729	49	up	200	347	\N	t	162		2026-12-18 09:21:59.340223+00
730	85	up	200	347	\N	t	162		2026-12-18 09:21:59.311212+00
731	47	up	200	385	\N	t	162		2026-12-18 09:21:59.370971+00
732	48	up	200	403	\N	t	162		2026-12-18 09:21:59.389115+00
733	12	up	200	2418	\N	t	162		2026-12-18 09:22:00.000551+00
734	13	up	200	2491	\N	t	162		2026-12-18 09:22:00.072685+00
735	44	up	200	2529	\N	t	162		2026-12-18 09:22:00.11132+00
736	58	up	200	2567	\N	t	162		2026-12-18 09:22:00.14983+00
737	32	up	200	2744	\N	t	162		2026-12-18 09:22:00.32667+00
738	52	up	200	1362	\N	t	162		2026-12-18 09:22:00.363684+00
739	46	up	200	1482	\N	t	162		2026-12-18 09:22:00.454895+00
740	51	up	200	1466	\N	t	162		2026-12-18 09:22:00.464278+00
741	53	up	200	1314	\N	t	162		2026-12-18 09:22:00.574054+00
742	54	up	200	1362	\N	t	162		2026-12-18 09:22:00.676622+00
743	17	up	200	1354	\N	t	162		2026-12-18 09:22:00.701248+00
744	55	up	200	1371	\N	t	162		2026-12-18 09:22:00.70146+00
745	19	up	200	1334	\N	t	162		2026-12-18 09:22:00.709383+00
746	56	up	200	1386	\N	t	162		2026-12-18 09:22:00.726411+00
747	100	up	200	1978	\N	t	162		2026-12-18 09:22:00.934803+00
748	23	up	200	345	\N	t	162		2026-12-18 09:22:00.942538+00
749	40	up	200	329	\N	t	162		2026-12-18 09:22:01.2798+00
750	21	up	200	1364	\N	t	162		2026-12-18 09:22:01.37566+00
751	3	up	200	1383	\N	t	162		2026-12-18 09:22:01.459433+00
752	2	up	200	1409	\N	t	162		2026-12-18 09:22:01.524781+00
753	57	up	200	4106	\N	t	162		2026-12-18 09:22:01.688241+00
754	4	up	200	1350	\N	t	162		2026-12-18 09:22:01.688134+00
755	99	up	200	2763	\N	t	162		2026-12-18 09:22:01.702769+00
756	1	up	200	1591	\N	t	162		2026-12-18 09:22:01.744724+00
757	37	up	200	312	\N	t	162		2026-12-18 09:22:01.775306+00
758	18	up	200	2528	\N	t	162		2026-12-18 09:22:01.896214+00
759	20	up	200	2521	\N	t	162		2026-12-18 09:22:01.913654+00
760	24	up	200	1415	\N	t	162		2026-12-18 09:22:02.095399+00
761	87	up	200	339	\N	t	162		2026-12-18 09:22:02.117573+00
762	30	up	200	1435	\N	t	162		2026-12-18 09:22:02.164783+00
763	9	up	200	4597	\N	t	162		2026-12-18 09:22:02.179259+00
764	7	up	200	1501	\N	t	162		2026-12-18 09:22:02.205419+00
765	93	up	200	331	\N	t	162		2026-12-18 09:22:02.238081+00
766	94	up	200	326	\N	t	162		2026-12-18 09:22:02.244328+00
767	29	up	200	1667	\N	t	162		2026-12-18 09:22:02.379267+00
768	95	up	200	312	\N	t	162		2026-12-18 09:22:02.418893+00
769	31	up	200	1485	\N	t	162		2026-12-18 09:22:02.428245+00
770	89	up	200	309	\N	t	162		2026-12-18 09:22:02.435833+00
771	88	up	200	312	\N	t	162		2026-12-18 09:22:02.480279+00
772	90	up	200	317	\N	t	162		2026-12-18 09:22:02.558144+00
779	60	up	200	357	\N	t	162		2026-12-18 09:22:02.739963+00
780	5	up	200	2378	\N	t	162		2026-12-18 09:22:02.749718+00
782	64	up	200	304	\N	t	162		2026-12-18 09:22:02.78708+00
783	66	up	200	311	\N	t	162		2026-12-18 09:22:02.877044+00
784	68	up	200	295	\N	t	162		2026-12-18 09:22:02.885927+00
785	65	up	200	326	\N	t	162		2026-12-18 09:22:02.891086+00
786	67	up	200	323	\N	t	162		2026-12-18 09:22:02.903162+00
787	38	up	200	1411	\N	t	162		2026-12-18 09:22:02.940082+00
788	69	up	200	323	\N	t	162		2026-12-18 09:22:03.001632+00
789	27	up	200	316	\N	t	162		2026-12-18 09:22:03.060157+00
795	76	up	200	303	\N	t	162		2026-12-18 09:22:03.197675+00
800	79	up	200	313	\N	t	162		2026-12-18 09:22:03.377034+00
802	43	up	200	1708	\N	t	162		2026-12-18 09:22:03.400745+00
817	3	up	200	1392	\N	t	162		2026-12-18 09:22:18.972919+00
818	2	up	200	1416	\N	t	162		2026-12-18 09:22:18.996805+00
819	1	up	200	1638	\N	t	162		2026-12-18 09:22:19.219358+00
1286	90	up	200	167	\N	t	162		2026-12-18 09:27:18.069337+00
1508	105	up	200	157	\N	t	162		2026-12-18 09:29:28.021641+00
1617	8	up	200	155	\N	t	162		2026-12-18 09:30:33.02053+00
1652	53	up	200	117	\N	t	162		2026-12-18 09:30:38.461334+00
1653	16	up	200	135	\N	t	162		2026-12-18 09:30:38.523791+00
1654	60	up	200	179	\N	t	162		2026-12-18 09:30:38.648972+00
1665	73	up	200	198	\N	t	162		2026-12-18 09:30:39.312196+00
1666	58	up	200	1330	\N	t	162		2026-12-18 09:30:39.361697+00
1670	18	up	200	1309	\N	t	162		2026-12-18 09:30:39.381532+00
1671	52	up	200	1331	\N	t	162		2026-12-18 09:30:39.416489+00
1672	2	up	200	1422	\N	t	162		2026-12-18 09:30:39.505579+00
1673	30	up	200	1473	\N	t	162		2026-12-18 09:30:39.526615+00
1674	29	up	200	1639	\N	t	162		2026-12-18 09:30:39.673434+00
1675	7	up	200	1547	\N	t	162		2026-12-18 09:30:39.69778+00
1676	1	up	200	1661	\N	t	162		2026-12-18 09:30:39.703806+00
1677	32	up	200	1598	\N	t	162		2026-12-18 09:30:39.788385+00
1678	44	up	200	1553	\N	t	162		2026-12-18 09:30:40.022429+00
1679	31	up	200	1348	\N	t	162		2026-12-18 09:30:40.57957+00
1680	24	up	200	2521	\N	t	162		2026-12-18 09:30:40.939573+00
1681	9	up	200	3397	\N	t	162		2026-12-18 09:30:41.541743+00
1682	99	up	200	2805	\N	t	162		2026-12-18 09:30:41.66591+00
1684	69	up	200	404	\N	t	162		2026-12-18 09:30:43.256456+00
1687	101	up	200	469	\N	t	162		2026-12-18 09:30:43.323378+00
1700	43	up	200	6623	\N	t	162		2026-12-18 09:30:49.47671+00
1732	98	up	200	140	\N	t	162		2026-12-18 09:31:37.986697+00
1756	63	up	200	122	\N	t	162		2026-12-18 09:31:43.345172+00
1757	56	up	200	200	\N	t	162		2026-12-18 09:31:43.354746+00
1758	49	up	200	131	\N	t	162		2026-12-18 09:31:43.379604+00
1764	83	up	200	125	\N	t	162		2026-12-18 09:31:43.509747+00
1768	71	up	200	134	\N	t	162		2026-12-18 09:31:43.646836+00
1769	95	up	200	121	\N	t	162		2026-12-18 09:31:43.745326+00
1770	89	up	200	121	\N	t	162		2026-12-18 09:31:43.769885+00
1771	73	up	200	123	\N	t	162		2026-12-18 09:31:43.775016+00
1772	104	up	200	121	\N	t	162		2026-12-18 09:31:43.872189+00
1773	79	up	200	133	\N	t	162		2026-12-18 09:31:43.91424+00
1774	53	up	200	116	\N	t	162		2026-12-18 09:31:43.992831+00
1775	48	up	200	165	\N	t	162		2026-12-18 09:31:44.082885+00
1776	60	up	200	162	\N	t	162		2026-12-18 09:31:44.158226+00
1777	12	up	200	1350	\N	t	162		2026-12-18 09:31:44.200642+00
1778	13	up	200	1373	\N	t	162		2026-12-18 09:31:44.224514+00
773	71	up	200	311	\N	t	162		2026-12-18 09:22:02.558684+00
774	103	down	0	392	\N	\N	\N	Get "https://khuphuquoc.angiang.gov.vn": dial tcp: lookup khuphuquoc.angiang.gov.vn on 127.0.0.11:53: no such host	2026-12-18 09:22:02.573894+00
775	104	down	0	380	\N	\N	\N	Get "https://khuthochau.angiang.gov.vn": dial tcp: lookup khuthochau.angiang.gov.vn on 127.0.0.11:53: no such host	2026-12-18 09:22:02.588592+00
776	36	up	200	1286	\N	t	162		2026-12-18 09:22:02.674894+00
777	35	up	200	1393	\N	t	162		2026-12-18 09:22:02.683776+00
778	63	up	200	301	\N	t	162		2026-12-18 09:22:02.739532+00
781	62	up	200	310	\N	t	162		2026-12-18 09:22:02.741172+00
790	22	up	200	2596	\N	t	162		2026-12-18 09:22:03.063332+00
791	91	up	200	321	\N	t	162		2026-12-18 09:22:03.083385+00
792	77	up	200	326	\N	t	162		2026-12-18 09:22:03.116321+00
793	41	up	200	1481	\N	t	162		2026-12-18 09:22:03.187306+00
794	72	up	200	317	\N	t	162		2026-12-18 09:22:03.197658+00
796	78	up	200	297	\N	t	162		2026-12-18 09:22:03.204841+00
797	73	up	200	310	\N	t	162		2026-12-18 09:22:03.199096+00
798	39	up	200	1507	\N	t	162		2026-12-18 09:22:03.1992+00
799	74	up	200	319	\N	t	162		2026-12-18 09:22:03.262277+00
801	92	up	200	310	\N	t	162		2026-12-18 09:22:03.376939+00
803	101	up	200	316	\N	t	162		2026-12-18 09:22:03.402784+00
804	81	up	200	303	\N	t	162		2026-12-18 09:22:03.422679+00
805	75	up	200	295	\N	t	162		2026-12-18 09:22:03.503324+00
806	34	up	200	366	\N	t	162		2026-12-18 09:22:03.567664+00
807	42	up	200	1976	\N	t	162		2026-12-18 09:22:03.723625+00
808	6	up	200	3401	\N	t	162		2026-12-18 09:22:03.859831+00
809	61	up	200	1524	\N	t	162		2026-12-18 09:22:03.945752+00
810	70	up	200	1391	\N	t	162		2026-12-18 09:22:04.078375+00
811	26	up	200	1383	\N	t	162		2026-12-18 09:22:04.126668+00
812	25	up	200	3596	\N	t	162		2026-12-18 09:22:04.301093+00
813	28	up	200	2422	\N	t	162		2026-12-18 09:22:05.175093+00
814	59	up	200	3521	\N	t	162		2026-12-18 09:22:06.712953+00
815	102	up	200	3722	\N	t	162		2026-12-18 09:22:06.920822+00
816	80	up	200	7030	\N	t	162		2026-12-18 09:22:10.033676+00
820	3	up	200	1434	\N	t	162		2026-12-18 09:22:39.010042+00
821	2	up	200	1512	\N	t	162		2026-12-18 09:22:39.08815+00
822	1	up	200	1619	\N	t	162		2026-12-18 09:22:39.195154+00
823	3	up	200	1421	\N	t	162		2026-12-18 09:22:58.987569+00
824	2	up	200	1431	\N	t	162		2026-12-18 09:22:58.997942+00
825	1	up	200	1598	\N	t	162		2026-12-18 09:22:59.164193+00
826	103	down	0	335	\N	\N	\N	Get "https://khuphuquoc.angiang.gov.vn": dial tcp: lookup khuphuquoc.angiang.gov.vn on 127.0.0.11:53: no such host	2026-12-18 09:22:59.830369+00
827	49	up	200	126	\N	t	162		2026-12-18 09:23:02.694032+00
828	19	up	200	126	\N	t	162		2026-12-18 09:23:02.693937+00
829	89	up	200	141	\N	t	162		2026-12-18 09:23:02.709135+00
830	4	up	200	150	\N	t	162		2026-12-18 09:23:02.71769+00
831	53	up	200	150	\N	t	162		2026-12-18 09:23:02.717535+00
832	50	up	200	154	\N	t	162		2026-12-18 09:23:02.721963+00
833	94	up	200	152	\N	t	162		2026-12-18 09:23:02.719313+00
834	95	up	200	179	\N	t	162		2026-12-18 09:23:02.746357+00
835	21	up	200	192	\N	t	162		2026-12-18 09:23:02.759842+00
836	48	up	200	228	\N	t	162		2026-12-18 09:23:02.795229+00
837	47	up	200	232	\N	t	162		2026-12-18 09:23:02.799127+00
838	23	up	200	112	\N	t	162		2026-12-18 09:23:02.809576+00
839	71	up	200	112	\N	t	162		2026-12-18 09:23:02.839862+00
840	88	up	200	121	\N	t	162		2026-12-18 09:23:02.846325+00
841	105	up	200	336	\N	t	162		2026-12-18 09:23:02.90349+00
842	54	up	200	118	\N	t	162		2026-12-18 09:23:02.961502+00
843	55	up	200	125	\N	t	162		2026-12-18 09:23:02.974731+00
844	56	up	200	164	\N	t	162		2026-12-18 09:23:03.071909+00
845	37	up	200	99	\N	t	162		2026-12-18 09:23:03.077426+00
846	40	up	200	178	\N	t	162		2026-12-18 09:23:03.142668+00
847	83	up	200	109	\N	t	162		2026-12-18 09:23:03.185186+00
848	96	up	200	108	\N	t	162		2026-12-18 09:23:03.190139+00
849	98	up	200	104	\N	t	162		2026-12-18 09:23:03.250033+00
850	84	up	200	106	\N	t	162		2026-12-18 09:23:03.294842+00
851	86	up	200	107	\N	t	162		2026-12-18 09:23:03.301415+00
852	85	up	200	107	\N	t	162		2026-12-18 09:23:03.360569+00
853	11	up	200	84	\N	t	162		2026-12-18 09:23:03.389035+00
854	15	up	200	98	\N	t	162		2026-12-18 09:23:03.396687+00
855	14	up	200	130	\N	t	162		2026-12-18 09:23:03.493948+00
856	93	up	200	111	\N	t	162		2026-12-18 09:23:03.510709+00
857	10	up	200	175	\N	t	162		2026-12-18 09:23:03.567456+00
858	100	up	200	98	\N	t	162		2026-12-18 09:23:03.59631+00
859	87	up	200	89	\N	t	162		2026-12-18 09:23:03.602833+00
860	16	up	200	117	\N	t	162		2026-12-18 09:23:03.688113+00
861	45	up	200	97	\N	t	162		2026-12-18 09:23:03.696938+00
868	12	up	200	1343	\N	t	162		2026-12-18 09:23:03.91041+00
870	44	up	200	1370	\N	t	162		2026-12-18 09:23:03.937724+00
871	90	up	200	110	\N	t	162		2026-12-18 09:23:03.951134+00
875	7	up	200	1208	\N	t	162		2026-12-18 09:23:04.00721+00
876	46	up	200	1228	\N	t	162		2026-12-18 09:23:04.031937+00
877	18	up	200	1502	\N	t	162		2026-12-18 09:23:04.06995+00
878	51	up	200	1269	\N	t	162		2026-12-18 09:23:04.08124+00
879	20	up	200	1354	\N	t	162		2026-12-18 09:23:04.102066+00
880	30	up	200	1362	\N	t	162		2026-12-18 09:23:04.114738+00
881	29	up	200	1659	\N	t	162		2026-12-18 09:23:04.226286+00
882	32	up	200	1464	\N	t	162		2026-12-18 09:23:05.169284+00
887	101	up	200	130	\N	t	162		2026-12-18 09:23:07.694566+00
888	76	up	200	134	\N	t	162		2026-12-18 09:23:07.699456+00
890	81	up	200	156	\N	t	162		2026-12-18 09:23:07.721114+00
891	77	up	200	163	\N	t	162		2026-12-18 09:23:07.728053+00
894	72	up	200	171	\N	t	162		2026-12-18 09:23:07.73553+00
902	65	up	200	117	\N	t	162		2026-12-18 09:23:07.875804+00
903	104	up	200	328	\N	t	162		2026-12-18 09:23:07.892847+00
904	67	up	200	113	\N	t	162		2026-12-18 09:23:07.925132+00
905	75	up	200	126	\N	t	162		2026-12-18 09:23:08.023517+00
906	74	up	200	114	\N	t	162		2026-12-18 09:23:08.043215+00
907	60	up	200	189	\N	t	162		2026-12-18 09:23:08.068169+00
912	26	up	200	1346	\N	t	162		2026-12-18 09:23:08.910852+00
913	39	up	200	1137	\N	t	162		2026-12-18 09:23:08.988918+00
914	35	up	200	1302	\N	t	162		2026-12-18 09:23:09.02722+00
915	36	up	200	1328	\N	t	162		2026-12-18 09:23:09.046786+00
916	41	up	200	1268	\N	t	162		2026-12-18 09:23:09.092393+00
917	61	up	200	1563	\N	t	162		2026-12-18 09:23:09.127854+00
918	5	up	200	1291	\N	t	162		2026-12-18 09:23:09.170879+00
919	43	up	200	1315	\N	t	162		2026-12-18 09:23:09.174244+00
920	42	up	200	1854	\N	t	162		2026-12-18 09:23:09.419283+00
921	22	up	200	2610	\N	t	162		2026-12-18 09:23:10.174736+00
922	28	up	200	2273	\N	t	162		2026-12-18 09:23:10.320687+00
923	102	up	200	3426	\N	t	162		2026-12-18 09:23:10.99104+00
924	6	up	200	3455	\N	t	162		2026-12-18 09:23:11.020437+00
925	59	up	200	3576	\N	t	162		2026-12-18 09:23:11.140888+00
926	25	up	200	3555	\N	t	162		2026-12-18 09:23:11.258447+00
927	80	up	200	1978	\N	t	162		2026-12-18 09:23:14.546338+00
928	3	up	200	1416	\N	t	162		2026-12-18 09:23:18.985613+00
929	2	up	200	1440	\N	t	162		2026-12-18 09:23:19.009847+00
930	1	up	200	1667	\N	t	162		2026-12-18 09:23:19.237132+00
931	2	up	200	407	\N	t	162		2026-12-18 09:23:37.970125+00
932	3	up	200	430	\N	t	162		2026-12-18 09:23:37.992161+00
933	1	up	200	605	\N	t	162		2026-12-18 09:23:38.167459+00
934	3	up	200	1383	\N	t	162		2026-12-18 09:23:58.949906+00
935	2	up	200	1485	\N	t	162		2026-12-18 09:23:59.051277+00
936	1	up	200	1599	\N	t	162		2026-12-18 09:23:59.166144+00
937	103	up	200	322	\N	t	162		2026-12-18 09:24:02.887769+00
938	17	up	200	150	\N	t	162		2026-12-18 09:24:07.712531+00
945	86	up	200	183	\N	t	162		2026-12-18 09:24:07.746021+00
1351	77	up	200	198	\N	t	162		2026-12-18 09:27:28.079283+00
1509	97	up	200	161	\N	t	162		2026-12-18 09:29:28.025638+00
1618	11	up	200	155	\N	t	162		2026-12-18 09:30:33.020603+00
1668	79	up	200	119	\N	t	162		2026-12-18 09:30:39.365666+00
1733	105	up	200	152	\N	t	162		2026-12-18 09:31:37.998179+00
1779	18	up	200	1379	\N	t	162		2026-12-18 09:31:44.229138+00
1796	64	up	200	127	\N	t	162		2026-12-18 09:31:47.973716+00
1797	72	up	200	135	\N	t	162		2026-12-18 09:31:47.98118+00
1798	69	up	200	142	\N	t	162		2026-12-18 09:31:47.987597+00
1801	77	up	200	149	\N	t	162		2026-12-18 09:31:47.995047+00
1808	26	up	200	1243	\N	t	162		2026-12-18 09:31:49.089445+00
1835	45	up	200	127	\N	t	162		2026-12-18 09:32:42.966382+00
1837	8	up	200	139	\N	t	162		2026-12-18 09:32:42.978503+00
1839	90	up	200	144	\N	t	162		2026-12-18 09:32:42.983244+00
1840	82	up	200	150	\N	t	162		2026-12-18 09:32:42.989418+00
1844	17	up	200	155	\N	t	162		2026-12-18 09:32:42.995288+00
1845	4	up	200	162	\N	t	162		2026-12-18 09:32:43.001563+00
1846	105	up	200	168	\N	t	162		2026-12-18 09:32:43.007622+00
1847	10	up	200	205	\N	t	162		2026-12-18 09:32:43.045037+00
1848	88	up	200	345	\N	t	162		2026-12-18 09:32:43.185011+00
1849	33	up	200	132	\N	t	162		2026-12-18 09:32:47.976665+00
1850	83	up	200	166	\N	t	162		2026-12-18 09:32:48.009727+00
1852	49	up	200	168	\N	t	162		2026-12-18 09:32:48.013874+00
1855	62	up	200	179	\N	t	162		2026-12-18 09:32:48.025632+00
862	33	up	200	94	\N	t	162		2026-12-18 09:23:03.699575+00
863	8	up	200	107	\N	t	162		2026-12-18 09:23:03.805643+00
864	17	up	200	104	\N	t	162		2026-12-18 09:23:03.810985+00
865	52	up	200	1271	\N	t	162		2026-12-18 09:23:03.838589+00
866	13	up	200	1287	\N	t	162		2026-12-18 09:23:03.855146+00
867	82	up	200	101	\N	t	162		2026-12-18 09:23:03.909917+00
869	58	up	200	1370	\N	t	162		2026-12-18 09:23:03.937775+00
873	31	up	200	1388	\N	t	162		2026-12-18 09:23:03.955135+00
872	97	up	200	101	\N	t	162		2026-12-18 09:23:03.915521+00
874	24	up	200	1278	\N	t	162		2026-12-18 09:23:03.999414+00
883	99	up	200	2469	\N	t	162		2026-12-18 09:23:05.182141+00
884	57	up	200	2877	\N	t	162		2026-12-18 09:23:05.577906+00
885	9	up	200	3551	\N	t	162		2026-12-18 09:23:06.314259+00
886	79	up	200	129	\N	t	162		2026-12-18 09:23:07.69427+00
889	27	up	200	132	\N	t	162		2026-12-18 09:23:07.696945+00
892	73	up	200	164	\N	t	162		2026-12-18 09:23:07.729593+00
893	78	up	200	170	\N	t	162		2026-12-18 09:23:07.735124+00
895	68	up	200	172	\N	t	162		2026-12-18 09:23:07.736895+00
896	69	up	200	109	\N	t	162		2026-12-18 09:23:07.808061+00
897	91	up	200	122	\N	t	162		2026-12-18 09:23:07.821389+00
898	63	up	200	116	\N	t	162		2026-12-18 09:23:07.8491+00
899	66	up	200	114	\N	t	162		2026-12-18 09:23:07.855575+00
900	64	up	200	128	\N	t	162		2026-12-18 09:23:07.868331+00
901	62	up	200	142	\N	t	162		2026-12-18 09:23:07.875621+00
908	34	up	200	196	\N	t	162		2026-12-18 09:23:08.068308+00
909	92	up	200	129	\N	t	162		2026-12-18 09:23:08.159361+00
910	38	up	200	1292	\N	t	162		2026-12-18 09:23:08.856606+00
911	70	up	200	1323	\N	t	162		2026-12-18 09:23:08.888344+00
939	85	up	200	149	\N	t	162		2026-12-18 09:24:07.711943+00
940	15	up	200	151	\N	t	162		2026-12-18 09:24:07.713021+00
941	82	up	200	168	\N	t	162		2026-12-18 09:24:07.731134+00
942	23	up	200	150	\N	t	162		2026-12-18 09:24:07.713006+00
943	93	up	200	160	\N	t	162		2026-12-18 09:24:07.723498+00
944	71	up	200	178	\N	t	162		2026-12-18 09:24:07.741263+00
946	21	up	200	187	\N	t	162		2026-12-18 09:24:07.749223+00
947	84	up	200	215	\N	t	162		2026-12-18 09:24:07.777593+00
948	14	up	200	213	\N	t	162		2026-12-18 09:24:07.775686+00
949	10	up	200	239	\N	t	162		2026-12-18 09:24:07.80162+00
950	97	up	200	141	\N	t	162		2026-12-18 09:24:07.865933+00
951	88	up	200	140	\N	t	162		2026-12-18 09:24:07.866158+00
952	33	up	200	149	\N	t	162		2026-12-18 09:24:07.900205+00
953	45	up	200	150	\N	t	162		2026-12-18 09:24:07.900077+00
954	19	up	200	141	\N	t	162		2026-12-18 09:24:07.908512+00
955	105	up	200	172	\N	t	162		2026-12-18 09:24:07.908512+00
956	4	up	200	162	\N	t	162		2026-12-18 09:24:07.915948+00
957	8	up	200	113	\N	t	162		2026-12-18 09:24:07.983542+00
958	50	up	200	105	\N	t	162		2026-12-18 09:24:08.010467+00
959	54	up	200	121	\N	t	162		2026-12-18 09:24:08.033238+00
960	47	up	200	169	\N	t	162		2026-12-18 09:24:08.073181+00
961	55	up	200	112	\N	t	162		2026-12-18 09:24:08.126026+00
962	37	up	200	112	\N	t	162		2026-12-18 09:24:08.188298+00
963	56	up	200	171	\N	t	162		2026-12-18 09:24:08.207596+00
964	49	up	200	115	\N	t	162		2026-12-18 09:24:08.32577+00
965	40	up	200	180	\N	t	162		2026-12-18 09:24:08.371734+00
966	96	up	200	117	\N	t	162		2026-12-18 09:24:08.447732+00
967	87	up	200	99	\N	t	162		2026-12-18 09:24:08.474467+00
968	98	up	200	120	\N	t	162		2026-12-18 09:24:08.579309+00
969	90	up	200	116	\N	t	162		2026-12-18 09:24:08.595656+00
970	100	up	200	122	\N	t	162		2026-12-18 09:24:08.711548+00
971	95	up	200	130	\N	t	162		2026-12-18 09:24:08.736694+00
972	83	up	200	172	\N	t	162		2026-12-18 09:24:08.897221+00
973	94	up	200	153	\N	t	162		2026-12-18 09:24:08.901295+00
974	20	up	200	1341	\N	t	162		2026-12-18 09:24:08.903698+00
975	12	up	200	1356	\N	t	162		2026-12-18 09:24:08.919184+00
976	31	up	200	1358	\N	t	162		2026-12-18 09:24:08.920455+00
977	13	up	200	1378	\N	t	162		2026-12-18 09:24:08.940947+00
978	24	up	200	1382	\N	t	162		2026-12-18 09:24:08.944604+00
979	11	up	200	1188	\N	t	162		2026-12-18 09:24:08.948142+00
980	44	up	200	1453	\N	t	162		2026-12-18 09:24:09.01552+00
981	89	up	200	151	\N	t	162		2026-12-18 09:24:09.062943+00
982	53	up	200	144	\N	t	162		2026-12-18 09:24:09.072432+00
983	16	up	200	141	\N	t	162		2026-12-18 09:24:09.080007+00
984	7	up	200	1227	\N	t	162		2026-12-18 09:24:09.09814+00
985	30	up	200	1368	\N	t	162		2026-12-18 09:24:09.135609+00
986	18	up	200	1353	\N	t	162		2026-12-18 09:24:09.142007+00
987	48	up	200	205	\N	t	162		2026-12-18 09:24:09.155908+00
988	51	up	200	1243	\N	t	162		2026-12-18 09:24:09.163447+00
989	46	up	200	1306	\N	t	162		2026-12-18 09:24:09.219751+00
990	58	up	200	1247	\N	t	162		2026-12-18 09:24:09.233925+00
991	52	up	200	1194	\N	t	162		2026-12-18 09:24:09.324215+00
992	29	up	200	1564	\N	t	162		2026-12-18 09:24:09.351532+00
993	32	up	200	1599	\N	t	162		2026-12-18 09:24:09.405808+00
994	57	up	200	2875	\N	t	162		2026-12-18 09:24:10.437512+00
995	9	up	200	3423	\N	t	162		2026-12-18 09:24:10.986303+00
996	99	up	200	2502	\N	t	162		2026-12-18 09:24:11.458865+00
997	67	up	200	132	\N	t	162		2026-12-18 09:24:12.697894+00
999	27	up	200	136	\N	t	162		2026-12-18 09:24:12.702926+00
1001	66	up	200	139	\N	t	162		2026-12-18 09:24:12.705572+00
1004	69	up	200	160	\N	t	162		2026-12-18 09:24:12.726498+00
1005	92	up	200	166	\N	t	162		2026-12-18 09:24:12.732601+00
1007	72	up	200	171	\N	t	162		2026-12-18 09:24:12.737579+00
1012	79	up	200	115	\N	t	162		2026-12-18 09:24:12.824293+00
1013	73	up	200	114	\N	t	162		2026-12-18 09:24:12.828372+00
1014	78	up	200	108	\N	t	162		2026-12-18 09:24:12.852829+00
1015	104	up	200	129	\N	t	162		2026-12-18 09:24:12.858022+00
1042	3	up	200	1394	\N	t	162		2026-12-18 09:24:38.951832+00
1043	2	up	200	1453	\N	t	162		2026-12-18 09:24:39.010787+00
1044	1	up	200	1671	\N	t	162		2026-12-18 09:24:39.228507+00
1362	5	up	200	1366	\N	t	162		2026-12-18 09:27:29.24706+00
1510	98	up	200	167	\N	t	162		2026-12-18 09:29:28.031265+00
1513	27	up	200	140	\N	t	162		2026-12-18 09:29:33.007633+00
1522	63	up	200	186	\N	t	162		2026-12-18 09:29:33.054598+00
1523	81	up	200	202	\N	t	162		2026-12-18 09:29:33.070083+00
1524	21	up	200	220	\N	t	162		2026-12-18 09:29:33.087371+00
1525	56	up	200	251	\N	t	162		2026-12-18 09:29:33.119119+00
1526	37	up	200	126	\N	t	162		2026-12-18 09:29:33.160834+00
1527	62	up	200	169	\N	t	162		2026-12-18 09:29:33.182248+00
1528	49	up	200	137	\N	t	162		2026-12-18 09:29:33.194421+00
1529	15	up	200	148	\N	t	162		2026-12-18 09:29:33.197438+00
1530	95	up	200	121	\N	t	162		2026-12-18 09:29:33.211468+00
1531	47	up	200	215	\N	t	162		2026-12-18 09:29:33.228721+00
1533	34	up	200	210	\N	t	162		2026-12-18 09:29:33.239668+00
1534	89	up	200	133	\N	t	162		2026-12-18 09:29:33.296937+00
1536	93	up	200	124	\N	t	162		2026-12-18 09:29:33.322015+00
1553	58	up	200	1397	\N	t	162		2026-12-18 09:29:34.265348+00
1555	51	up	200	1332	\N	t	162		2026-12-18 09:29:34.360055+00
1556	52	up	200	1319	\N	t	162		2026-12-18 09:29:34.37771+00
1561	32	up	200	1628	\N	t	162		2026-12-18 09:29:34.496034+00
1562	44	up	200	1468	\N	t	162		2026-12-18 09:29:34.54136+00
1563	24	up	200	1381	\N	t	162		2026-12-18 09:29:34.613069+00
1564	31	up	200	1210	\N	t	162		2026-12-18 09:29:34.669138+00
1565	13	up	200	1296	\N	t	162		2026-12-18 09:29:34.735182+00
1566	46	up	200	1327	\N	t	162		2026-12-18 09:29:35.022029+00
1567	99	up	200	2564	\N	t	162		2026-12-18 09:29:35.892502+00
1568	9	up	200	3497	\N	t	162		2026-12-18 09:29:36.365217+00
1569	57	up	200	3027	\N	t	162		2026-12-18 09:29:36.372438+00
1570	101	up	200	135	\N	t	162		2026-12-18 09:29:37.995187+00
1571	69	up	200	155	\N	t	162		2026-12-18 09:29:38.01566+00
1572	75	up	200	163	\N	t	162		2026-12-18 09:29:38.023163+00
1573	92	up	200	172	\N	t	162		2026-12-18 09:29:38.032489+00
1574	64	up	200	184	\N	t	162		2026-12-18 09:29:38.043753+00
1575	68	up	200	139	\N	t	162		2026-12-18 09:29:38.16553+00
1576	72	up	200	130	\N	t	162		2026-12-18 09:29:38.177263+00
1577	76	up	200	104	\N	t	162		2026-12-18 09:29:38.273029+00
1578	77	up	200	101	\N	t	162		2026-12-18 09:29:38.281525+00
1579	41	up	200	1267	\N	t	162		2026-12-18 09:29:39.127948+00
1580	35	up	200	1314	\N	t	162		2026-12-18 09:29:39.174009+00
1581	36	up	200	1355	\N	t	162		2026-12-18 09:29:39.215423+00
1582	39	up	200	1375	\N	t	162		2026-12-18 09:29:39.235718+00
1583	3	up	200	1418	\N	t	162		2026-12-18 09:29:39.278344+00
1584	26	up	200	1427	\N	t	162		2026-12-18 09:29:39.286987+00
1585	2	up	200	1512	\N	t	162		2026-12-18 09:29:39.371879+00
1586	70	up	200	1378	\N	t	162		2026-12-18 09:29:39.397381+00
1587	43	up	200	1570	\N	t	162		2026-12-18 09:29:39.429838+00
1588	38	up	200	1404	\N	t	162		2026-12-18 09:29:39.439657+00
1589	1	up	200	1660	\N	t	162		2026-12-18 09:29:39.520301+00
1590	61	up	200	1686	\N	t	162		2026-12-18 09:29:39.546801+00
1591	5	up	200	1340	\N	t	162		2026-12-18 09:29:39.616531+00
1592	42	up	200	1854	\N	t	162		2026-12-18 09:29:39.853631+00
1593	28	up	200	2266	\N	t	162		2026-12-18 09:29:40.550676+00
998	63	up	200	134	\N	t	162		2026-12-18 09:24:12.700853+00
1000	91	up	200	139	\N	t	162		2026-12-18 09:24:12.705386+00
1002	74	up	200	142	\N	t	162		2026-12-18 09:24:12.708747+00
1003	81	up	200	157	\N	t	162		2026-12-18 09:24:12.723526+00
1006	65	up	200	168	\N	t	162		2026-12-18 09:24:12.73432+00
1008	62	up	200	174	\N	t	162		2026-12-18 09:24:12.7402+00
1009	34	up	200	190	\N	t	162		2026-12-18 09:24:12.756805+00
1010	77	up	200	115	\N	t	162		2026-12-18 09:24:12.817158+00
1011	76	up	200	113	\N	t	162		2026-12-18 09:24:12.822906+00
1016	75	up	200	118	\N	t	162		2026-12-18 09:24:12.860475+00
1017	60	up	200	188	\N	t	162		2026-12-18 09:24:12.89324+00
1018	68	up	200	138	\N	t	162		2026-12-18 09:24:12.898868+00
1019	101	up	200	111	\N	t	162		2026-12-18 09:24:12.97322+00
1020	64	up	200	127	\N	t	162		2026-12-18 09:24:13.023694+00
1021	26	up	200	1302	\N	t	162		2026-12-18 09:24:13.868205+00
1022	41	up	200	1325	\N	t	162		2026-12-18 09:24:13.891614+00
1023	70	up	200	1383	\N	t	162		2026-12-18 09:24:13.949858+00
1024	36	up	200	1404	\N	t	162		2026-12-18 09:24:13.970116+00
1025	5	up	200	1270	\N	t	162		2026-12-18 09:24:14.000777+00
1026	38	up	200	1309	\N	t	162		2026-12-18 09:24:14.015498+00
1027	35	up	200	1226	\N	t	162		2026-12-18 09:24:14.053132+00
1028	39	up	200	1289	\N	t	162		2026-12-18 09:24:14.110342+00
1029	43	up	200	1397	\N	t	162		2026-12-18 09:24:14.253255+00
1030	61	up	200	1443	\N	t	162		2026-12-18 09:24:14.268997+00
1031	42	up	200	1873	\N	t	162		2026-12-18 09:24:14.610485+00
1032	22	up	200	2639	\N	t	162		2026-12-18 09:24:15.205327+00
1033	28	up	200	2576	\N	t	162		2026-12-18 09:24:15.315387+00
1034	6	up	200	3347	\N	t	162		2026-12-18 09:24:15.913616+00
1035	59	up	200	3364	\N	t	162		2026-12-18 09:24:16.196623+00
1036	102	up	200	3643	\N	t	162		2026-12-18 09:24:16.209666+00
1037	25	up	200	3458	\N	t	162		2026-12-18 09:24:16.321092+00
1038	3	up	200	1369	\N	t	162		2026-12-18 09:24:18.932924+00
1039	2	up	200	1420	\N	t	162		2026-12-18 09:24:18.984847+00
1040	1	up	200	1605	\N	t	162		2026-12-18 09:24:19.169894+00
1041	80	up	200	1883	\N	t	162		2026-12-18 09:24:19.447674+00
1045	3	up	200	1391	\N	t	162		2026-12-18 09:24:58.953458+00
1046	2	up	200	1424	\N	t	162		2026-12-18 09:24:58.986544+00
1047	1	up	200	1626	\N	t	162		2026-12-18 09:24:59.188496+00
1048	103	up	200	93	\N	t	162		2026-12-18 09:25:07.649292+00
1049	54	up	200	195	\N	t	162		2026-12-18 09:25:12.761854+00
1050	93	up	200	212	\N	t	162		2026-12-18 09:25:12.778687+00
1051	84	up	200	213	\N	t	162		2026-12-18 09:25:12.778595+00
1052	49	up	200	222	\N	t	162		2026-12-18 09:25:12.788659+00
1053	37	up	200	223	\N	t	162		2026-12-18 09:25:12.788758+00
1054	82	up	200	214	\N	t	162		2026-12-18 09:25:12.781123+00
1055	98	up	200	232	\N	t	162		2026-12-18 09:25:12.7985+00
1056	17	up	200	222	\N	t	162		2026-12-18 09:25:12.788759+00
1057	14	up	200	238	\N	t	162		2026-12-18 09:25:12.805098+00
1058	16	up	200	247	\N	t	162		2026-12-18 09:25:12.813583+00
1059	48	up	200	280	\N	t	162		2026-12-18 09:25:12.847745+00
1060	56	up	200	296	\N	t	162		2026-12-18 09:25:12.863614+00
1061	47	up	200	304	\N	t	162		2026-12-18 09:25:12.870895+00
1062	100	up	200	128	\N	t	162		2026-12-18 09:25:12.90182+00
1063	83	up	200	135	\N	t	162		2026-12-18 09:25:12.918194+00
1064	85	up	200	121	\N	t	162		2026-12-18 09:25:12.922926+00
1065	94	up	200	131	\N	t	162		2026-12-18 09:25:12.926291+00
1066	95	up	200	170	\N	t	162		2026-12-18 09:25:12.951676+00
1067	33	up	200	101	\N	t	162		2026-12-18 09:25:12.95195+00
1068	55	up	200	144	\N	t	162		2026-12-18 09:25:12.953244+00
1069	89	up	200	184	\N	t	162		2026-12-18 09:25:12.979112+00
1070	88	up	200	138	\N	t	162		2026-12-18 09:25:12.956804+00
1071	97	up	200	186	\N	t	162		2026-12-18 09:25:13.001995+00
1072	86	up	200	437	\N	t	162		2026-12-18 09:25:13.002655+00
1073	8	up	200	160	\N	t	162		2026-12-18 09:25:13.028085+00
1074	105	up	200	156	\N	t	162		2026-12-18 09:25:13.030112+00
1075	45	up	200	233	\N	t	162		2026-12-18 09:25:13.180913+00
1076	23	up	200	222	\N	t	162		2026-12-18 09:25:13.196285+00
1077	50	up	200	160	\N	t	162		2026-12-18 09:25:13.196172+00
1078	53	up	200	235	\N	t	162		2026-12-18 09:25:13.196297+00
1079	71	up	200	210	\N	t	162		2026-12-18 09:25:13.196654+00
1080	21	up	200	216	\N	t	162		2026-12-18 09:25:13.215597+00
1081	40	up	200	213	\N	t	162		2026-12-18 09:25:13.256793+00
1082	87	up	200	118	\N	t	162		2026-12-18 09:25:13.307562+00
1083	19	up	200	112	\N	t	162		2026-12-18 09:25:13.359182+00
1084	96	up	200	171	\N	t	162		2026-12-18 09:25:13.374811+00
1085	90	up	200	186	\N	t	162		2026-12-18 09:25:13.390061+00
1086	15	up	200	119	\N	t	162		2026-12-18 09:25:13.430377+00
1087	10	up	200	209	\N	t	162		2026-12-18 09:25:13.442964+00
1088	11	up	200	1297	\N	t	162		2026-12-18 09:25:13.864188+00
1089	46	up	200	1473	\N	t	162		2026-12-18 09:25:14.039663+00
1090	20	up	200	1511	\N	t	162		2026-12-18 09:25:14.078107+00
1091	31	up	200	1524	\N	t	162		2026-12-18 09:25:14.089662+00
1092	52	up	200	1320	\N	t	162		2026-12-18 09:25:14.331807+00
1093	29	up	200	1819	\N	t	162		2026-12-18 09:25:14.384779+00
1094	13	up	200	1382	\N	t	162		2026-12-18 09:25:14.390161+00
1095	24	up	200	1500	\N	t	162		2026-12-18 09:25:14.412686+00
1096	44	up	200	1503	\N	t	162		2026-12-18 09:25:14.444442+00
1097	51	up	200	1489	\N	t	162		2026-12-18 09:25:14.500497+00
1098	7	up	200	1288	\N	t	162		2026-12-18 09:25:14.510708+00
1099	4	up	200	1310	\N	t	162		2026-12-18 09:25:14.572238+00
1100	12	up	200	1250	\N	t	162		2026-12-18 09:25:14.614478+00
1101	58	up	200	1211	\N	t	162		2026-12-18 09:25:14.658271+00
1102	30	up	200	1344	\N	t	162		2026-12-18 09:25:14.728487+00
1103	18	up	200	1376	\N	t	162		2026-12-18 09:25:14.772697+00
1104	32	up	200	1578	\N	t	162		2026-12-18 09:25:15.015894+00
1105	99	up	200	2642	\N	t	162		2026-12-18 09:25:15.615485+00
1106	57	up	200	3058	\N	t	162		2026-12-18 09:25:15.87105+00
1107	9	up	200	3793	\N	t	162		2026-12-18 09:25:16.359715+00
1108	27	up	200	123	\N	t	162		2026-12-18 09:25:17.681139+00
1109	91	up	200	129	\N	t	162		2026-12-18 09:25:17.686908+00
1110	74	up	200	137	\N	t	162		2026-12-18 09:25:17.694366+00
1111	68	up	200	141	\N	t	162		2026-12-18 09:25:17.698942+00
1112	67	up	200	156	\N	t	162		2026-12-18 09:25:17.713816+00
1113	62	up	200	160	\N	t	162		2026-12-18 09:25:17.717878+00
1114	65	up	200	166	\N	t	162		2026-12-18 09:25:17.723517+00
1115	66	up	200	182	\N	t	162		2026-12-18 09:25:17.73952+00
1116	63	up	200	119	\N	t	162		2026-12-18 09:25:17.816787+00
1117	92	up	200	121	\N	t	162		2026-12-18 09:25:17.842158+00
1118	64	up	200	124	\N	t	162		2026-12-18 09:25:17.8509+00
1119	34	up	200	167	\N	t	162		2026-12-18 09:25:17.869885+00
1120	72	up	200	137	\N	t	162		2026-12-18 09:25:17.958881+00
1121	75	up	200	118	\N	t	162		2026-12-18 09:25:17.964691+00
1123	2	up	200	417	\N	t	162		2026-12-18 09:25:17.974456+00
1124	101	up	200	133	\N	t	162		2026-12-18 09:25:17.991754+00
1125	73	up	200	116	\N	t	162		2026-12-18 09:25:18.07862+00
1128	104	up	200	125	\N	t	162		2026-12-18 09:25:18.095217+00
1136	35	up	200	1314	\N	t	162		2026-12-18 09:25:18.872489+00
1144	38	up	200	1249	\N	t	162		2026-12-18 09:25:19.347873+00
1145	42	up	200	1773	\N	t	162		2026-12-18 09:25:19.871605+00
1146	22	up	200	2651	\N	t	162		2026-12-18 09:25:20.209058+00
1147	28	up	200	2302	\N	t	162		2026-12-18 09:25:20.460271+00
1148	59	up	200	3380	\N	t	162		2026-12-18 09:25:21.065031+00
1149	102	up	200	3601	\N	t	162		2026-12-18 09:25:21.158574+00
1150	6	up	200	3716	\N	t	162		2026-12-18 09:25:21.274239+00
1151	25	up	200	3929	\N	t	162		2026-12-18 09:25:21.486682+00
1378	2	up	200	1442	\N	t	162		2026-12-18 09:27:59.329454+00
1387	19	up	200	117	\N	t	162		2026-12-18 09:28:22.990138+00
1389	97	up	200	125	\N	t	162		2026-12-18 09:28:22.998591+00
1391	17	up	200	136	\N	t	162		2026-12-18 09:28:23.00931+00
1397	82	up	200	156	\N	t	162		2026-12-18 09:28:23.028332+00
1511	8	up	200	169	\N	t	162		2026-12-18 09:29:28.033624+00
1619	19	up	200	161	\N	t	162		2026-12-18 09:30:33.026594+00
1689	75	up	200	470	\N	t	162		2026-12-18 09:30:43.323486+00
1740	94	up	200	154	\N	t	162		2026-12-18 09:31:43.004918+00
1745	15	up	200	175	\N	t	162		2026-12-18 09:31:43.02587+00
1809	5	up	200	1189	\N	t	162		2026-12-18 09:31:54.046465+00
1810	70	up	200	1204	\N	t	162		2026-12-18 09:31:54.062558+00
1811	36	up	200	1281	\N	t	162		2026-12-18 09:31:54.139231+00
1812	43	up	200	1366	\N	t	162		2026-12-18 09:31:54.222985+00
1813	61	up	200	1379	\N	t	162		2026-12-18 09:31:54.236492+00
1814	42	up	200	1851	\N	t	162		2026-12-18 09:31:54.709372+00
1815	28	up	200	2307	\N	t	162		2026-12-18 09:31:55.16399+00
1816	22	up	200	2543	\N	t	162		2026-12-18 09:31:55.400946+00
1817	6	up	200	3241	\N	t	162		2026-12-18 09:31:56.098803+00
1818	102	up	200	3385	\N	t	162		2026-12-18 09:31:56.24374+00
1819	59	up	200	3402	\N	t	162		2026-12-18 09:31:56.260446+00
1820	25	up	200	3443	\N	t	162		2026-12-18 09:31:56.30034+00
1821	3	up	200	1379	\N	t	162		2026-12-18 09:31:59.224133+00
1822	2	up	200	1402	\N	t	162		2026-12-18 09:31:59.247428+00
1823	1	up	200	1679	\N	t	162		2026-12-18 09:31:59.524761+00
1122	3	up	200	407	\N	t	162		2026-12-18 09:25:17.964912+00
1126	77	up	200	103	\N	t	162		2026-12-18 09:25:18.081272+00
1127	81	up	200	126	\N	t	162		2026-12-18 09:25:18.095324+00
1129	79	up	200	244	\N	t	162		2026-12-18 09:25:18.118152+00
1130	60	up	200	159	\N	t	162		2026-12-18 09:25:18.155426+00
1131	69	up	200	109	\N	t	162		2026-12-18 09:25:18.19225+00
1132	78	up	200	102	\N	t	162		2026-12-18 09:25:18.224637+00
1133	76	up	200	111	\N	t	162		2026-12-18 09:25:18.30648+00
1134	1	up	200	651	\N	t	162		2026-12-18 09:25:18.394071+00
1135	26	up	200	1250	\N	t	162		2026-12-18 09:25:18.808616+00
1137	41	up	200	1314	\N	t	162		2026-12-18 09:25:18.872224+00
1138	36	up	200	1323	\N	t	162		2026-12-18 09:25:18.880891+00
1139	70	up	200	1170	\N	t	162		2026-12-18 09:25:18.888232+00
1140	39	up	200	1262	\N	t	162		2026-12-18 09:25:18.952795+00
1141	43	up	200	1526	\N	t	162		2026-12-18 09:25:19.083996+00
1142	61	up	200	1619	\N	t	162		2026-12-18 09:25:19.17645+00
1143	5	up	200	1262	\N	t	162		2026-12-18 09:25:19.345846+00
1152	80	up	200	6654	\N	t	162		2026-12-18 09:25:29.210963+00
1153	2	up	200	1663	\N	t	162		2026-12-18 09:25:39.217421+00
1154	3	up	200	1668	\N	t	162		2026-12-18 09:25:39.222116+00
1155	1	up	200	2202	\N	t	162		2026-12-18 09:25:39.756343+00
1156	3	up	200	3401	\N	t	162		2026-12-18 09:26:00.957222+00
1157	2	up	200	3412	\N	t	162		2026-12-18 09:26:00.968004+00
1158	1	up	200	3600	\N	t	162		2026-12-18 09:26:01.155825+00
1159	103	up	200	128	\N	t	162		2026-12-18 09:26:12.689027+00
1160	45	up	200	95	\N	t	162		2026-12-18 09:26:17.651092+00
1161	19	up	200	119	\N	t	162		2026-12-18 09:26:17.674371+00
1162	11	up	200	131	\N	t	162		2026-12-18 09:26:17.686415+00
1163	8	up	200	135	\N	t	162		2026-12-18 09:26:17.691162+00
1164	88	up	200	140	\N	t	162		2026-12-18 09:26:17.696268+00
1165	55	up	200	150	\N	t	162		2026-12-18 09:26:17.705675+00
1166	86	up	200	151	\N	t	162		2026-12-18 09:26:17.707917+00
1167	90	up	200	170	\N	t	162		2026-12-18 09:26:17.725832+00
1168	105	up	200	178	\N	t	162		2026-12-18 09:26:17.733748+00
1169	10	up	200	232	\N	t	162		2026-12-18 09:26:17.78788+00
1170	82	up	200	116	\N	t	162		2026-12-18 09:26:17.805935+00
1171	4	up	200	111	\N	t	162		2026-12-18 09:26:17.811733+00
1172	97	up	200	111	\N	t	162		2026-12-18 09:26:17.820524+00
1173	98	up	200	116	\N	t	162		2026-12-18 09:26:17.829356+00
1174	17	up	200	111	\N	t	162		2026-12-18 09:26:17.840361+00
1175	100	up	200	127	\N	t	162		2026-12-18 09:26:17.864337+00
1176	50	up	200	90	\N	t	162		2026-12-18 09:26:17.881982+00
1177	84	up	200	108	\N	t	162		2026-12-18 09:26:17.918625+00
1178	49	up	200	117	\N	t	162		2026-12-18 09:26:17.932769+00
1179	87	up	200	93	\N	t	162		2026-12-18 09:26:17.937881+00
1180	95	up	200	114	\N	t	162		2026-12-18 09:26:17.938112+00
1181	14	up	200	124	\N	t	162		2026-12-18 09:26:17.991555+00
1182	15	up	200	114	\N	t	162		2026-12-18 09:26:17.999638+00
1183	23	up	200	110	\N	t	162		2026-12-18 09:26:18.031653+00
1184	89	up	200	111	\N	t	162		2026-12-18 09:26:18.047395+00
1185	93	up	200	110	\N	t	162		2026-12-18 09:26:18.051897+00
1186	21	up	200	271	\N	t	162		2026-12-18 09:26:18.274318+00
1187	48	up	200	333	\N	t	162		2026-12-18 09:26:18.274543+00
1188	33	up	200	297	\N	t	162		2026-12-18 09:26:18.352451+00
1189	16	up	200	115	\N	t	162		2026-12-18 09:26:18.393773+00
1190	83	up	200	114	\N	t	162		2026-12-18 09:26:18.393632+00
1191	85	up	200	101	\N	t	162		2026-12-18 09:26:18.457031+00
1192	53	up	200	108	\N	t	162		2026-12-18 09:26:18.505242+00
1193	94	up	200	107	\N	t	162		2026-12-18 09:26:18.505108+00
1194	13	up	200	1224	\N	t	162		2026-12-18 09:26:18.779458+00
1195	20	up	200	1258	\N	t	162		2026-12-18 09:26:18.814097+00
1196	52	up	200	1270	\N	t	162		2026-12-18 09:26:18.825965+00
1197	12	up	200	1322	\N	t	162		2026-12-18 09:26:18.878706+00
1198	30	up	200	1344	\N	t	162		2026-12-18 09:26:18.899902+00
1199	18	up	200	1370	\N	t	162		2026-12-18 09:26:18.925306+00
1200	56	up	200	164	\N	t	162		2026-12-18 09:26:18.947485+00
1201	2	up	200	1411	\N	t	162		2026-12-18 09:26:18.967332+00
1202	3	up	200	1421	\N	t	162		2026-12-18 09:26:18.979303+00
1203	7	up	200	1287	\N	t	162		2026-12-18 09:26:18.981924+00
1204	47	up	200	168	\N	t	162		2026-12-18 09:26:18.985679+00
1205	54	up	200	114	\N	t	162		2026-12-18 09:26:19.042895+00
1206	40	up	200	160	\N	t	162		2026-12-18 09:26:19.042994+00
1207	37	up	200	100	\N	t	162		2026-12-18 09:26:19.052237+00
1208	96	up	200	107	\N	t	162		2026-12-18 09:26:19.077912+00
1209	29	up	200	1562	\N	t	162		2026-12-18 09:26:19.11751+00
1210	71	up	200	1103	\N	t	162		2026-12-18 09:26:19.153415+00
1211	32	up	200	1609	\N	t	162		2026-12-18 09:26:19.286496+00
1212	51	up	200	1339	\N	t	162		2026-12-18 09:26:19.334399+00
1213	1	up	200	1606	\N	t	162		2026-12-18 09:26:19.438735+00
1214	46	up	200	1439	\N	t	162		2026-12-18 09:26:19.473204+00
1215	24	up	200	1225	\N	t	162		2026-12-18 09:26:19.734773+00
1216	44	up	200	1355	\N	t	162		2026-12-18 09:26:19.863704+00
1217	58	up	200	1100	\N	t	162		2026-12-18 09:26:20.005677+00
1218	31	up	200	1262	\N	t	162		2026-12-18 09:26:20.091404+00
1219	57	up	200	2669	\N	t	162		2026-12-18 09:26:20.225278+00
1220	99	up	200	2477	\N	t	162		2026-12-18 09:26:20.937395+00
1221	9	up	200	3348	\N	t	162		2026-12-18 09:26:21.00381+00
1223	27	up	200	142	\N	t	162		2026-12-18 09:26:22.69604+00
1225	78	up	200	148	\N	t	162		2026-12-18 09:26:22.701933+00
1229	104	up	200	173	\N	t	162		2026-12-18 09:26:22.726192+00
1230	34	up	200	213	\N	t	162		2026-12-18 09:26:22.766375+00
1231	60	up	200	232	\N	t	162		2026-12-18 09:26:22.785607+00
1232	63	up	200	128	\N	t	162		2026-12-18 09:26:22.834036+00
1233	67	up	200	136	\N	t	162		2026-12-18 09:26:22.841436+00
1234	66	up	200	126	\N	t	162		2026-12-18 09:26:22.844483+00
1235	81	up	200	124	\N	t	162		2026-12-18 09:26:22.854087+00
1240	69	up	200	138	\N	t	162		2026-12-18 09:26:22.975408+00
1242	77	up	200	116	\N	t	162		2026-12-18 09:26:23.02301+00
1243	92	up	200	113	\N	t	162		2026-12-18 09:26:23.083625+00
1244	76	up	200	119	\N	t	162		2026-12-18 09:26:23.098188+00
1245	68	up	200	117	\N	t	162		2026-12-18 09:26:23.121323+00
1246	39	up	200	1226	\N	t	162		2026-12-18 09:26:23.779853+00
1247	26	up	200	1359	\N	t	162		2026-12-18 09:26:23.913122+00
1250	5	up	200	1231	\N	t	162		2026-12-18 09:26:23.959372+00
1251	38	up	200	1442	\N	t	162		2026-12-18 09:26:23.995179+00
1252	61	up	200	1514	\N	t	162		2026-12-18 09:26:24.067258+00
1253	70	up	200	1264	\N	t	162		2026-12-18 09:26:24.107865+00
1254	41	up	200	1263	\N	t	162		2026-12-18 09:26:24.291769+00
1255	43	up	200	1534	\N	t	162		2026-12-18 09:26:24.303249+00
1256	42	up	200	2046	\N	t	162		2026-12-18 09:26:24.60015+00
1257	28	up	200	2506	\N	t	162		2026-12-18 09:26:25.060236+00
1258	22	up	200	2653	\N	t	162		2026-12-18 09:26:25.207434+00
1259	25	up	200	3419	\N	t	162		2026-12-18 09:26:25.972962+00
1261	59	up	200	3450	\N	t	162		2026-12-18 09:26:26.004418+00
1262	102	up	200	3398	\N	t	162		2026-12-18 09:26:26.380731+00
1263	80	up	200	1940	\N	t	162		2026-12-18 09:26:34.495201+00
1264	3	up	200	379	\N	t	162		2026-12-18 09:26:37.932319+00
1265	2	up	200	469	\N	t	162		2026-12-18 09:26:38.021867+00
1266	1	up	200	595	\N	t	162		2026-12-18 09:26:38.148213+00
1393	50	up	200	129	\N	t	162		2026-12-18 09:28:23.001848+00
1399	105	up	200	159	\N	t	162		2026-12-18 09:28:23.033131+00
1515	87	up	200	140	\N	t	162		2026-12-18 09:29:33.007771+00
1620	90	up	200	163	\N	t	162		2026-12-18 09:30:33.026833+00
1690	64	up	200	471	\N	t	162		2026-12-18 09:30:43.32344+00
1741	96	up	200	155	\N	t	162		2026-12-18 09:31:43.005467+00
1824	80	up	200	2020	\N	t	162		2026-12-18 09:32:04.867762+00
1825	3	up	200	1360	\N	t	162		2026-12-18 09:32:19.203521+00
1826	2	up	200	1431	\N	t	162		2026-12-18 09:32:19.274451+00
1827	1	up	200	1623	\N	t	162		2026-12-18 09:32:19.466174+00
1828	103	up	200	117	\N	t	162		2026-12-18 09:32:37.954191+00
1829	3	up	200	1392	\N	t	162		2026-12-18 09:32:39.229775+00
1830	2	up	200	1435	\N	t	162		2026-12-18 09:32:39.272381+00
1831	1	up	200	1827	\N	t	162		2026-12-18 09:32:39.664804+00
1832	50	up	200	111	\N	t	162		2026-12-18 09:32:42.950911+00
1833	11	up	200	116	\N	t	162		2026-12-18 09:32:42.956137+00
1834	86	up	200	127	\N	t	162		2026-12-18 09:32:42.966262+00
1836	100	up	200	139	\N	t	162		2026-12-18 09:32:42.978408+00
1838	55	up	200	142	\N	t	162		2026-12-18 09:32:42.981371+00
1841	97	up	200	152	\N	t	162		2026-12-18 09:32:42.991235+00
1843	98	up	200	155	\N	t	162		2026-12-18 09:32:42.994989+00
1851	67	up	200	163	\N	t	162		2026-12-18 09:32:48.009966+00
1853	65	up	200	171	\N	t	162		2026-12-18 09:32:48.01373+00
1854	94	up	200	181	\N	t	162		2026-12-18 09:32:48.023435+00
1856	66	up	200	172	\N	t	162		2026-12-18 09:32:48.014309+00
1857	73	up	200	173	\N	t	162		2026-12-18 09:32:48.018559+00
1860	96	up	200	180	\N	t	162		2026-12-18 09:32:48.025919+00
1867	60	up	200	174	\N	t	162		2026-12-18 09:32:48.160168+00
1868	15	up	200	111	\N	t	162		2026-12-18 09:32:48.167728+00
1869	84	up	200	121	\N	t	162		2026-12-18 09:32:48.173725+00
1870	48	up	200	187	\N	t	162		2026-12-18 09:32:48.226978+00
1222	91	up	200	142	\N	t	162		2026-12-18 09:26:22.695949+00
1224	79	up	200	148	\N	t	162		2026-12-18 09:26:22.701813+00
1226	73	up	200	157	\N	t	162		2026-12-18 09:26:22.711353+00
1227	74	up	200	165	\N	t	162		2026-12-18 09:26:22.71825+00
1228	65	up	200	170	\N	t	162		2026-12-18 09:26:22.724207+00
1236	62	up	200	131	\N	t	162		2026-12-18 09:26:22.854187+00
1237	75	up	200	115	\N	t	162		2026-12-18 09:26:22.903791+00
1238	72	up	200	120	\N	t	162		2026-12-18 09:26:22.967425+00
1239	101	up	200	118	\N	t	162		2026-12-18 09:26:22.975266+00
1241	64	up	200	118	\N	t	162		2026-12-18 09:26:22.975387+00
1248	35	up	200	1226	\N	t	162		2026-12-18 09:26:23.926903+00
1249	36	up	200	1398	\N	t	162		2026-12-18 09:26:23.952434+00
1260	6	up	200	3295	\N	t	162		2026-12-18 09:26:25.995213+00
1267	3	up	200	376	\N	t	162		2026-12-18 09:26:57.930544+00
1268	2	up	200	407	\N	t	162		2026-12-18 09:26:57.961077+00
1395	55	up	200	139	\N	t	162		2026-12-18 09:28:23.012341+00
1400	10	up	200	186	\N	t	162		2026-12-18 09:28:23.058667+00
1401	90	up	200	324	\N	t	162		2026-12-18 09:28:23.196361+00
1402	33	up	200	108	\N	t	162		2026-12-18 09:28:27.984405+00
1403	83	up	200	134	\N	t	162		2026-12-18 09:28:28.010238+00
1404	81	up	200	145	\N	t	162		2026-12-18 09:28:28.021392+00
1407	89	up	200	153	\N	t	162		2026-12-18 09:28:28.029352+00
1408	78	up	200	158	\N	t	162		2026-12-18 09:28:28.034722+00
1410	91	up	200	164	\N	t	162		2026-12-18 09:28:28.040713+00
1421	48	up	200	192	\N	t	162		2026-12-18 09:28:28.242802+00
1441	12	up	200	1206	\N	t	162		2026-12-18 09:28:29.081776+00
1442	13	up	200	1293	\N	t	162		2026-12-18 09:28:29.16918+00
1443	24	up	200	1418	\N	t	162		2026-12-18 09:28:29.294818+00
1447	58	up	200	1215	\N	t	162		2026-12-18 09:28:29.389852+00
1448	20	up	200	1323	\N	t	162		2026-12-18 09:28:29.403784+00
1449	32	up	200	1550	\N	t	162		2026-12-18 09:28:29.426206+00
1450	51	up	200	1227	\N	t	162		2026-12-18 09:28:29.4732+00
1451	44	up	200	1447	\N	t	162		2026-12-18 09:28:29.480896+00
1452	18	up	200	1413	\N	t	162		2026-12-18 09:28:29.488389+00
1453	46	up	200	1248	\N	t	162		2026-12-18 09:28:29.494761+00
1454	52	up	200	1282	\N	t	162		2026-12-18 09:28:29.769068+00
1455	31	up	200	1325	\N	t	162		2026-12-18 09:28:29.889421+00
1456	99	up	200	2604	\N	t	162		2026-12-18 09:28:30.629661+00
1457	57	up	200	2878	\N	t	162		2026-12-18 09:28:30.926096+00
1458	9	up	200	3281	\N	t	162		2026-12-18 09:28:31.157203+00
1459	69	up	200	155	\N	t	162		2026-12-18 09:28:33.026778+00
1464	64	up	200	197	\N	t	162		2026-12-18 09:28:33.068629+00
1466	75	up	200	120	\N	t	162		2026-12-18 09:28:33.158382+00
1467	76	up	200	118	\N	t	162		2026-12-18 09:28:33.175042+00
1468	26	up	200	1302	\N	t	162		2026-12-18 09:28:34.1735+00
1469	39	up	200	1376	\N	t	162		2026-12-18 09:28:34.248158+00
1471	36	up	200	1407	\N	t	162		2026-12-18 09:28:34.27819+00
1472	61	up	200	1418	\N	t	162		2026-12-18 09:28:34.289397+00
1473	41	up	200	1430	\N	t	162		2026-12-18 09:28:34.301629+00
1474	38	up	200	1444	\N	t	162		2026-12-18 09:28:34.316356+00
1554	30	up	200	1400	\N	t	162		2026-12-18 09:29:34.267716+00
1621	105	up	200	164	\N	t	162		2026-12-18 09:30:33.027717+00
1710	3	up	200	1402	\N	t	162		2026-12-18 09:30:59.256893+00
1711	2	up	200	1444	\N	t	162		2026-12-18 09:30:59.298209+00
1712	1	up	200	1685	\N	t	162		2026-12-18 09:30:59.540118+00
1713	80	up	200	2167	\N	t	162		2026-12-18 09:31:00.021417+00
1714	3	up	200	1378	\N	t	162		2026-12-18 09:31:19.230398+00
1715	2	up	200	1471	\N	t	162		2026-12-18 09:31:19.323348+00
1716	1	up	200	1611	\N	t	162		2026-12-18 09:31:19.463134+00
1717	103	up	200	125	\N	t	162		2026-12-18 09:31:32.985634+00
1718	45	up	200	100	\N	t	162		2026-12-18 09:31:37.946803+00
1719	19	up	200	113	\N	t	162		2026-12-18 09:31:37.959345+00
1722	86	up	200	123	\N	t	162		2026-12-18 09:31:37.96962+00
1723	88	up	200	127	\N	t	162		2026-12-18 09:31:37.973379+00
1725	100	up	200	138	\N	t	162		2026-12-18 09:31:37.984594+00
1727	55	up	200	144	\N	t	162		2026-12-18 09:31:37.990775+00
1728	97	up	200	148	\N	t	162		2026-12-18 09:31:37.994187+00
1734	10	up	200	184	\N	t	162		2026-12-18 09:31:38.030335+00
1735	3	up	200	1375	\N	t	162		2026-12-18 09:31:39.221337+00
1736	2	up	200	1461	\N	t	162		2026-12-18 09:31:39.307627+00
1737	1	up	200	1633	\N	t	162		2026-12-18 09:31:39.479205+00
1738	27	up	200	153	\N	t	162		2026-12-18 09:31:43.004003+00
1742	91	up	200	154	\N	t	162		2026-12-18 09:31:43.00547+00
1744	93	up	200	174	\N	t	162		2026-12-18 09:31:43.025374+00
1747	14	up	200	191	\N	t	162		2026-12-18 09:31:43.04199+00
1879	54	up	200	246	\N	t	162		2026-12-18 09:32:48.574411+00
1882	104	up	200	277	\N	t	162		2026-12-18 09:32:48.67789+00
1883	81	up	200	122	\N	t	162		2026-12-18 09:32:48.808609+00
1884	78	up	200	131	\N	t	162		2026-12-18 09:32:48.820652+00
1885	74	up	200	130	\N	t	162		2026-12-18 09:32:48.950707+00
1886	87	up	200	138	\N	t	162		2026-12-18 09:32:48.970211+00
1887	89	up	200	112	\N	t	162		2026-12-18 09:32:49.069471+00
1888	7	up	200	1234	\N	t	162		2026-12-18 09:32:49.081134+00
1889	51	up	200	1463	\N	t	162		2026-12-18 09:32:49.309829+00
1891	32	up	200	1587	\N	t	162		2026-12-18 09:32:49.433978+00
1908	75	up	200	135	\N	t	162		2026-12-18 09:32:52.988805+00
1910	101	up	200	141	\N	t	162		2026-12-18 09:32:52.994926+00
1913	72	up	200	146	\N	t	162		2026-12-18 09:32:53.000992+00
1937	2	up	200	406	\N	t	162		2026-12-18 09:33:18.24129+00
1938	1	up	200	615	\N	t	162		2026-12-18 09:33:18.450838+00
1939	3	up	200	1380	\N	t	162		2026-12-18 09:33:39.210167+00
1940	2	up	200	1412	\N	t	162		2026-12-18 09:33:39.242128+00
1941	1	up	200	1605	\N	t	162		2026-12-18 09:33:39.4355+00
1942	103	up	200	105	\N	t	162		2026-12-18 09:33:42.94229+00
1943	11	up	200	108	\N	t	162		2026-12-18 09:33:47.94604+00
1945	19	up	200	134	\N	t	162		2026-12-18 09:33:47.972125+00
1949	17	up	200	138	\N	t	162		2026-12-18 09:33:47.977742+00
1952	98	up	200	153	\N	t	162		2026-12-18 09:33:47.988587+00
2830	2	up	200	1476	\N	t	162		2026-12-18 09:41:59.254618+00
2831	1	up	200	1615	\N	t	162		2026-12-18 09:41:59.393745+00
2832	3	up	200	1710	\N	t	162		2026-12-18 09:41:59.488966+00
2833	2	up	200	1424	\N	t	162		2026-12-18 09:42:19.201665+00
2838	19	up	200	115	\N	t	162		2026-12-18 09:42:27.893215+00
2839	55	up	200	129	\N	t	162		2026-12-18 09:42:27.907351+00
2841	82	up	200	133	\N	t	162		2026-12-18 09:42:27.911657+00
2842	98	up	200	138	\N	t	162		2026-12-18 09:42:27.916027+00
2843	86	up	200	143	\N	t	162		2026-12-18 09:42:27.922009+00
2846	17	up	200	150	\N	t	162		2026-12-18 09:42:27.928666+00
2847	50	up	200	156	\N	t	162		2026-12-18 09:42:27.934994+00
2856	81	up	200	142	\N	t	162		2026-12-18 09:42:32.933188+00
2861	27	up	200	162	\N	t	162		2026-12-18 09:42:32.951832+00
2863	14	up	200	176	\N	t	162		2026-12-18 09:42:32.967214+00
2864	34	up	200	232	\N	t	162		2026-12-18 09:42:33.021715+00
2865	89	up	200	120	\N	t	162		2026-12-18 09:42:33.037373+00
2866	33	up	200	106	\N	t	162		2026-12-18 09:42:33.045819+00
2867	73	up	200	120	\N	t	162		2026-12-18 09:42:33.07847+00
2868	23	up	200	130	\N	t	162		2026-12-18 09:42:33.095614+00
2869	16	up	200	140	\N	t	162		2026-12-18 09:42:33.101969+00
2870	48	up	200	187	\N	t	162		2026-12-18 09:42:33.124694+00
2871	104	up	200	144	\N	t	162		2026-12-18 09:42:33.169118+00
2872	71	up	200	135	\N	t	162		2026-12-18 09:42:33.184032+00
2873	31	up	200	88	\N	t	162		2026-12-18 09:42:33.192596+00
2874	60	up	200	227	\N	t	162		2026-12-18 09:42:33.204679+00
2875	93	up	200	114	\N	t	162		2026-12-18 09:42:33.212696+00
2876	56	up	200	150	\N	t	162		2026-12-18 09:42:33.231731+00
2877	21	up	200	141	\N	t	162		2026-12-18 09:42:33.26892+00
2878	67	up	200	120	\N	t	162		2026-12-18 09:42:33.307152+00
2879	49	up	200	119	\N	t	162		2026-12-18 09:42:33.315903+00
2880	47	up	200	148	\N	t	162		2026-12-18 09:42:33.320835+00
2881	54	up	200	120	\N	t	162		2026-12-18 09:42:33.327915+00
2882	63	up	200	110	\N	t	162		2026-12-18 09:42:33.345301+00
2883	66	up	200	129	\N	t	162		2026-12-18 09:42:33.400742+00
2884	40	up	200	193	\N	t	162		2026-12-18 09:42:33.409666+00
2885	65	up	200	113	\N	t	162		2026-12-18 09:42:33.436918+00
2886	37	up	200	120	\N	t	162		2026-12-18 09:42:33.469466+00
2887	62	up	200	112	\N	t	162		2026-12-18 09:42:33.515938+00
2888	74	up	200	105	\N	t	162		2026-12-18 09:42:33.546205+00
2889	95	up	200	115	\N	t	162		2026-12-18 09:42:33.588381+00
2890	87	up	200	105	\N	t	162		2026-12-18 09:42:33.624617+00
2891	83	up	200	115	\N	t	162		2026-12-18 09:42:33.663981+00
2892	85	up	200	109	\N	t	162		2026-12-18 09:42:33.700959+00
2893	91	up	200	115	\N	t	162		2026-12-18 09:42:33.74325+00
2894	11	up	200	1350	\N	t	162		2026-12-18 09:42:34.141081+00
2895	12	up	200	1380	\N	t	162		2026-12-18 09:42:34.169794+00
2896	30	up	200	1432	\N	t	162		2026-12-18 09:42:34.222839+00
2912	76	up	200	142	\N	t	162		2026-12-18 09:42:37.919451+00
2915	77	up	200	157	\N	t	162		2026-12-18 09:42:37.93427+00
2916	64	up	200	165	\N	t	162		2026-12-18 09:42:37.942452+00
2920	69	up	200	1130	\N	t	162		2026-12-18 09:42:38.90779+00
2922	26	up	200	1223	\N	t	162		2026-12-18 09:42:38.999994+00
1880	56	up	200	301	\N	t	162		2026-12-18 09:32:48.576485+00
1881	79	up	200	270	\N	t	162		2026-12-18 09:32:48.674854+00
1890	13	up	200	1468	\N	t	162		2026-12-18 09:32:49.310238+00
1892	52	up	200	1369	\N	t	162		2026-12-18 09:32:49.434309+00
1896	31	up	200	1208	\N	t	162		2026-12-18 09:32:49.452178+00
2834	3	up	200	1430	\N	t	162		2026-12-18 09:42:19.208062+00
2835	1	up	200	1585	\N	t	162		2026-12-18 09:42:19.363546+00
2836	103	up	200	119	\N	t	162		2026-12-18 09:42:22.898111+00
2837	45	up	200	114	\N	t	162		2026-12-18 09:42:27.893089+00
2840	90	up	200	131	\N	t	162		2026-12-18 09:42:27.909668+00
2844	100	up	200	145	\N	t	162		2026-12-18 09:42:27.923229+00
2845	8	up	200	148	\N	t	162		2026-12-18 09:42:27.926628+00
2848	4	up	200	157	\N	t	162		2026-12-18 09:42:27.93577+00
2850	97	up	200	167	\N	t	162		2026-12-18 09:42:27.945681+00
2852	10	up	200	185	\N	t	162		2026-12-18 09:42:27.963918+00
2951	82	up	200	138	\N	t	162		2026-12-18 09:43:32.913619+00
2955	88	up	200	153	\N	t	162		2026-12-18 09:43:32.928807+00
2957	90	up	200	161	\N	t	162		2026-12-18 09:43:32.937658+00
2961	8	up	200	170	\N	t	162		2026-12-18 09:43:32.946687+00
2962	105	up	200	177	\N	t	162		2026-12-18 09:43:32.953125+00
3024	57	up	200	2890	\N	t	162		2026-12-18 09:43:40.855133+00
3025	75	up	200	130	\N	t	162		2026-12-18 09:43:42.909287+00
3030	92	up	200	159	\N	t	162		2026-12-18 09:43:42.939455+00
3034	41	up	200	1150	\N	t	162		2026-12-18 09:43:43.929765+00
3035	39	up	200	1210	\N	t	162		2026-12-18 09:43:43.990109+00
3036	26	up	200	1222	\N	t	162		2026-12-18 09:43:44.001561+00
3037	38	up	200	1230	\N	t	162		2026-12-18 09:43:44.009058+00
3038	35	up	200	1281	\N	t	162		2026-12-18 09:43:44.060956+00
3039	70	up	200	1192	\N	t	162		2026-12-18 09:43:48.960126+00
3040	36	up	200	1205	\N	t	162		2026-12-18 09:43:48.972824+00
3041	5	up	200	1221	\N	t	162		2026-12-18 09:43:48.98864+00
3042	61	up	200	1347	\N	t	162		2026-12-18 09:43:49.114343+00
3043	43	up	200	1435	\N	t	162		2026-12-18 09:43:49.202832+00
3044	42	up	200	1753	\N	t	162		2026-12-18 09:43:49.520499+00
3045	22	up	200	2398	\N	t	162		2026-12-18 09:43:50.165873+00
3046	28	up	200	2475	\N	t	162		2026-12-18 09:43:50.242816+00
3047	6	up	200	3264	\N	t	162		2026-12-18 09:43:51.031876+00
3048	59	up	200	3328	\N	t	162		2026-12-18 09:43:51.095124+00
3049	102	up	200	3347	\N	t	162		2026-12-18 09:43:51.115306+00
3050	25	up	200	3533	\N	t	162		2026-12-18 09:43:51.300393+00
3069	50	up	200	151	\N	t	162		2026-12-18 09:44:37.912756+00
3075	2	up	200	1426	\N	t	162		2026-12-18 09:44:39.188008+00
3076	3	up	200	1516	\N	t	162		2026-12-18 09:44:39.278068+00
3077	1	up	200	1687	\N	t	162		2026-12-18 09:44:39.448552+00
3078	74	up	200	124	\N	t	162		2026-12-18 09:44:42.885569+00
3079	94	up	200	133	\N	t	162		2026-12-18 09:44:42.89493+00
3080	15	up	200	150	\N	t	162		2026-12-18 09:44:42.910738+00
3081	27	up	200	163	\N	t	162		2026-12-18 09:44:42.924877+00
3084	78	up	200	185	\N	t	162		2026-12-18 09:44:42.946091+00
3085	81	up	200	205	\N	t	162		2026-12-18 09:44:42.966781+00
3086	48	up	200	240	\N	t	162		2026-12-18 09:44:43.001343+00
3087	73	up	200	123	\N	t	162		2026-12-18 09:44:43.012831+00
3088	31	up	200	102	\N	t	162		2026-12-18 09:44:43.017789+00
3105	54	up	200	121	\N	t	162		2026-12-18 09:44:43.304995+00
3106	66	up	200	126	\N	t	162		2026-12-18 09:44:43.313102+00
3107	79	up	200	121	\N	t	162		2026-12-18 09:44:43.348881+00
3108	89	up	200	107	\N	t	162		2026-12-18 09:44:43.373064+00
3109	84	up	200	114	\N	t	162		2026-12-18 09:44:43.385038+00
3110	87	up	200	110	\N	t	162		2026-12-18 09:44:43.418783+00
3111	83	up	200	119	\N	t	162		2026-12-18 09:44:43.42942+00
3112	63	up	200	118	\N	t	162		2026-12-18 09:44:43.436782+00
3113	49	up	200	102	\N	t	162		2026-12-18 09:44:43.491169+00
3122	46	up	200	1343	\N	t	162		2026-12-18 09:44:44.10483+00
3123	18	up	200	1361	\N	t	162		2026-12-18 09:44:44.121834+00
3124	30	up	200	1391	\N	t	162		2026-12-18 09:44:44.152384+00
3125	20	up	200	1440	\N	t	162		2026-12-18 09:44:44.20132+00
3126	7	up	200	1466	\N	t	162		2026-12-18 09:44:44.227531+00
3137	92	up	200	135	\N	t	162		2026-12-18 09:44:47.894344+00
3138	68	up	200	139	\N	t	162		2026-12-18 09:44:47.898143+00
3140	76	up	200	147	\N	t	162		2026-12-18 09:44:47.906261+00
3141	75	up	200	152	\N	t	162		2026-12-18 09:44:47.911453+00
3142	77	up	200	157	\N	t	162		2026-12-18 09:44:47.916883+00
3144	101	up	200	162	\N	t	162		2026-12-18 09:44:47.922127+00
3192	73	up	200	150	\N	t	162		2026-12-18 09:45:43.276916+00
3200	95	up	200	175	\N	t	162		2026-12-18 09:45:43.30227+00
1893	18	up	200	1590	\N	t	162		2026-12-18 09:32:49.434413+00
1894	20	up	200	1382	\N	t	162		2026-12-18 09:32:49.43434+00
1895	30	up	200	1276	\N	t	162		2026-12-18 09:32:49.43689+00
1897	12	up	200	1315	\N	t	162		2026-12-18 09:32:49.493286+00
1898	44	up	200	1388	\N	t	162		2026-12-18 09:32:49.538179+00
1899	58	up	200	1531	\N	t	162		2026-12-18 09:32:49.552728+00
1900	29	up	200	1489	\N	t	162		2026-12-18 09:32:49.783538+00
1901	24	up	200	1229	\N	t	162		2026-12-18 09:32:49.823293+00
1902	46	up	200	1365	\N	t	162		2026-12-18 09:32:49.961906+00
1903	99	up	200	2630	\N	t	162		2026-12-18 09:32:50.473264+00
1904	57	up	200	3009	\N	t	162		2026-12-18 09:32:51.030127+00
1905	9	up	200	3407	\N	t	162		2026-12-18 09:32:51.419945+00
1906	69	up	200	122	\N	t	162		2026-12-18 09:32:52.975611+00
1907	92	up	200	135	\N	t	162		2026-12-18 09:32:52.988906+00
1909	77	up	200	139	\N	t	162		2026-12-18 09:32:52.993286+00
1911	76	up	200	144	\N	t	162		2026-12-18 09:32:52.99708+00
1912	64	up	200	147	\N	t	162		2026-12-18 09:32:53.000723+00
1914	68	up	200	150	\N	t	162		2026-12-18 09:32:53.00342+00
1915	41	up	200	1113	\N	t	162		2026-12-18 09:32:53.96757+00
1916	35	up	200	1175	\N	t	162		2026-12-18 09:32:54.028202+00
1917	39	up	200	1201	\N	t	162		2026-12-18 09:32:54.055293+00
1918	26	up	200	1216	\N	t	162		2026-12-18 09:32:54.069925+00
1919	38	up	200	1400	\N	t	162		2026-12-18 09:32:54.254051+00
1920	70	up	200	1160	\N	t	162		2026-12-18 09:32:58.998828+00
1921	36	up	200	1186	\N	t	162		2026-12-18 09:32:59.02549+00
1922	5	up	200	1203	\N	t	162		2026-12-18 09:32:59.041856+00
1923	61	up	200	1327	\N	t	162		2026-12-18 09:32:59.166476+00
1924	2	up	200	1459	\N	t	162		2026-12-18 09:32:59.298302+00
1925	3	up	200	1492	\N	t	162		2026-12-18 09:32:59.3311+00
1926	43	up	200	1539	\N	t	162		2026-12-18 09:32:59.377948+00
1927	1	up	200	1668	\N	t	162		2026-12-18 09:32:59.507332+00
1928	42	up	200	1720	\N	t	162		2026-12-18 09:32:59.558964+00
1929	28	up	200	2209	\N	t	162		2026-12-18 09:33:00.048146+00
1930	22	up	200	2463	\N	t	162		2026-12-18 09:33:00.302173+00
1931	6	up	200	3283	\N	t	162		2026-12-18 09:33:01.122303+00
1932	59	up	200	3364	\N	t	162		2026-12-18 09:33:01.202727+00
1933	25	up	200	3379	\N	t	162		2026-12-18 09:33:01.218217+00
1934	102	up	200	3425	\N	t	162		2026-12-18 09:33:01.263495+00
1935	80	up	200	3614	\N	t	162		2026-12-18 09:33:11.44958+00
1936	3	up	200	394	\N	t	162		2026-12-18 09:33:18.229616+00
1944	50	up	200	115	\N	t	162		2026-12-18 09:33:47.957409+00
1946	86	up	200	137	\N	t	162		2026-12-18 09:33:47.972162+00
1948	45	up	200	142	\N	t	162		2026-12-18 09:33:47.977185+00
1947	8	up	200	124	\N	t	162		2026-12-18 09:33:47.959087+00
1950	55	up	200	117	\N	t	162		2026-12-18 09:33:47.958671+00
1951	97	up	200	147	\N	t	162		2026-12-18 09:33:47.988587+00
1953	88	up	200	138	\N	t	162		2026-12-18 09:33:47.977796+00
1954	100	up	200	138	\N	t	162		2026-12-18 09:33:47.979614+00
1956	82	up	200	159	\N	t	162		2026-12-18 09:33:47.994346+00
1955	90	up	200	146	\N	t	162		2026-12-18 09:33:47.981193+00
1957	4	up	200	152	\N	t	162		2026-12-18 09:33:47.994342+00
1958	105	up	200	154	\N	t	162		2026-12-18 09:33:47.991709+00
1959	10	up	200	197	\N	t	162		2026-12-18 09:33:48.032218+00
1960	27	up	200	156	\N	t	162		2026-12-18 09:33:53.000502+00
1961	87	up	200	156	\N	t	162		2026-12-18 09:33:53.001001+00
1962	81	up	200	170	\N	t	162		2026-12-18 09:33:53.015461+00
1963	66	up	200	175	\N	t	162		2026-12-18 09:33:53.020746+00
1964	74	up	200	180	\N	t	162		2026-12-18 09:33:53.025158+00
1965	96	up	200	183	\N	t	162		2026-12-18 09:33:53.027648+00
1967	62	up	200	199	\N	t	162		2026-12-18 09:33:53.044199+00
1966	91	up	200	187	\N	t	162		2026-12-18 09:33:53.03215+00
1968	84	up	200	183	\N	t	162		2026-12-18 09:33:53.027252+00
1969	83	up	200	188	\N	t	162		2026-12-18 09:33:53.032194+00
1970	60	up	200	226	\N	t	162		2026-12-18 09:33:53.071125+00
1971	40	up	200	245	\N	t	162		2026-12-18 09:33:53.089478+00
1972	56	up	200	246	\N	t	162		2026-12-18 09:33:53.090444+00
1973	15	up	200	122	\N	t	162		2026-12-18 09:33:53.163697+00
1974	14	up	200	196	\N	t	162		2026-12-18 09:33:53.232694+00
1975	49	up	200	169	\N	t	162		2026-12-18 09:33:53.244924+00
1976	23	up	200	151	\N	t	162		2026-12-18 09:33:53.245027+00
1977	63	up	200	185	\N	t	162		2026-12-18 09:33:53.245128+00
1978	47	up	200	175	\N	t	162		2026-12-18 09:33:53.267328+00
1979	34	up	200	201	\N	t	162		2026-12-18 09:33:53.270787+00
1980	37	up	200	103	\N	t	162		2026-12-18 09:33:53.353462+00
1981	67	up	200	127	\N	t	162		2026-12-18 09:33:53.364726+00
1982	54	up	200	118	\N	t	162		2026-12-18 09:33:53.394047+00
1985	53	up	200	171	\N	t	162		2026-12-18 09:33:53.548833+00
1986	65	up	200	105	\N	t	162		2026-12-18 09:33:53.554128+00
2006	58	up	200	1317	\N	t	162		2026-12-18 09:33:54.383909+00
2007	44	up	200	1597	\N	t	162		2026-12-18 09:33:54.441954+00
2008	30	up	200	1423	\N	t	162		2026-12-18 09:33:54.472858+00
2009	29	up	200	1696	\N	t	162		2026-12-18 09:33:54.540863+00
2010	46	up	200	1191	\N	t	162		2026-12-18 09:33:54.603325+00
2018	77	up	200	134	\N	t	162		2026-12-18 09:33:57.964965+00
2020	92	up	200	145	\N	t	162		2026-12-18 09:33:57.97583+00
2022	69	up	200	154	\N	t	162		2026-12-18 09:33:57.984188+00
2849	88	up	200	151	\N	t	162		2026-12-18 09:42:27.929549+00
2953	17	up	200	138	\N	t	162		2026-12-18 09:43:32.913779+00
3032	64	up	200	159	\N	t	162		2026-12-18 09:43:42.939448+00
3072	90	up	200	162	\N	t	162		2026-12-18 09:44:37.923564+00
3194	31	up	200	155	\N	t	162		2026-12-18 09:45:43.281892+00
3216	14	up	200	205	\N	t	162		2026-12-18 09:45:48.326492+00
3289	4	up	200	148	\N	t	162		2026-12-18 09:46:43.276957+00
3301	15	up	200	142	\N	t	162		2026-12-18 09:46:48.272185+00
3304	94	up	200	153	\N	t	162		2026-12-18 09:46:48.284454+00
3307	71	up	200	164	\N	t	162		2026-12-18 09:46:48.294002+00
3308	104	up	200	171	\N	t	162		2026-12-18 09:46:48.300748+00
3311	81	up	200	163	\N	t	162		2026-12-18 09:46:48.293742+00
3315	60	up	200	212	\N	t	162		2026-12-18 09:46:48.343532+00
3317	21	up	200	227	\N	t	162		2026-12-18 09:46:48.357496+00
3360	30	up	200	1439	\N	t	162		2026-12-18 09:46:54.568476+00
3407	55	up	200	143	\N	t	162		2026-12-18 09:47:48.254244+00
3406	17	up	200	142	\N	t	162		2026-12-18 09:47:48.253732+00
3439	101	up	200	170	\N	t	162		2026-12-18 09:47:58.283787+00
3476	51	up	200	1273	\N	t	162		2026-12-18 09:47:59.791498+00
3477	18	up	200	1251	\N	t	162		2026-12-18 09:47:59.808361+00
3478	29	up	200	1478	\N	t	162		2026-12-18 09:47:59.835717+00
3479	1	up	200	2161	\N	t	162		2026-12-18 09:48:00.275184+00
3480	57	up	200	2845	\N	t	162		2026-12-18 09:48:01.209792+00
3481	26	up	200	1191	\N	t	162		2026-12-18 09:48:04.303529+00
3482	41	up	200	1236	\N	t	162		2026-12-18 09:48:04.348604+00
3483	39	up	200	1250	\N	t	162		2026-12-18 09:48:04.362346+00
3485	35	up	200	1256	\N	t	162		2026-12-18 09:48:04.368394+00
3486	36	up	200	131	\N	t	162		2026-12-18 09:48:08.237533+00
3487	5	up	200	325	\N	t	162		2026-12-18 09:48:08.432026+00
3488	70	up	200	1112	\N	t	162		2026-12-18 09:48:09.218627+00
3489	61	up	200	1342	\N	t	162		2026-12-18 09:48:09.448425+00
3496	59	up	200	3311	\N	t	162		2026-12-18 09:48:11.417816+00
3497	25	up	200	3431	\N	t	162		2026-12-18 09:48:11.537972+00
3498	80	up	200	115	\N	t	162		2026-12-18 09:48:18.225502+00
3499	3	up	200	370	\N	t	162		2026-12-18 09:48:18.481614+00
3500	2	up	200	395	\N	t	162		2026-12-18 09:48:18.505916+00
3501	1	up	200	613	\N	t	162		2026-12-18 09:48:18.723747+00
3502	3	up	200	1399	\N	t	162		2026-12-18 09:48:39.502765+00
3503	2	up	200	1439	\N	t	162		2026-12-18 09:48:39.542258+00
3504	1	up	200	1709	\N	t	162		2026-12-18 09:48:39.812466+00
3505	103	up	200	94	\N	t	162		2026-12-18 09:48:48.202326+00
3506	82	up	200	127	\N	t	162		2026-12-18 09:48:53.232727+00
3507	100	up	200	129	\N	t	162		2026-12-18 09:48:53.234665+00
3508	4	up	200	132	\N	t	162		2026-12-18 09:48:53.237874+00
3509	8	up	200	135	\N	t	162		2026-12-18 09:48:53.240082+00
3510	17	up	200	138	\N	t	162		2026-12-18 09:48:53.243369+00
3511	90	up	200	154	\N	t	162		2026-12-18 09:48:53.260082+00
3512	88	up	200	155	\N	t	162		2026-12-18 09:48:53.260394+00
3513	105	up	200	163	\N	t	162		2026-12-18 09:48:53.268288+00
3514	98	up	200	165	\N	t	162		2026-12-18 09:48:53.27024+00
3515	55	up	200	156	\N	t	162		2026-12-18 09:48:53.262054+00
3516	97	up	200	157	\N	t	162		2026-12-18 09:48:53.263116+00
3518	45	up	200	158	\N	t	162		2026-12-18 09:48:53.263325+00
3517	50	up	200	157	\N	t	162		2026-12-18 09:48:53.262201+00
3519	86	up	200	165	\N	t	162		2026-12-18 09:48:53.270701+00
3520	10	up	200	223	\N	t	162		2026-12-18 09:48:53.328672+00
3521	19	up	200	1270	\N	t	162		2026-12-18 09:48:54.375423+00
3522	27	up	200	109	\N	t	162		2026-12-18 09:48:58.21303+00
3523	71	up	200	121	\N	t	162		2026-12-18 09:48:58.224897+00
3524	94	up	200	126	\N	t	162		2026-12-18 09:48:58.230063+00
3525	93	up	200	126	\N	t	162		2026-12-18 09:48:58.230209+00
3526	78	up	200	137	\N	t	162		2026-12-18 09:48:58.240757+00
3527	9	up	200	142	\N	t	162		2026-12-18 09:48:58.246157+00
3528	95	up	200	142	\N	t	162		2026-12-18 09:48:58.245962+00
1983	73	up	200	120	\N	t	162		2026-12-18 09:33:53.394071+00
1984	48	up	200	242	\N	t	162		2026-12-18 09:33:53.410271+00
1987	79	up	200	135	\N	t	162		2026-12-18 09:33:53.551452+00
1988	33	up	200	84	\N	t	162		2026-12-18 09:33:53.636676+00
1989	104	up	200	112	\N	t	162		2026-12-18 09:33:53.671571+00
1990	16	up	200	112	\N	t	162		2026-12-18 09:33:53.687829+00
1991	93	up	200	110	\N	t	162		2026-12-18 09:33:53.753107+00
1992	71	up	200	119	\N	t	162		2026-12-18 09:33:53.810689+00
1993	21	up	200	156	\N	t	162		2026-12-18 09:33:53.83216+00
1994	94	up	200	137	\N	t	162		2026-12-18 09:33:53.95957+00
1995	78	up	200	134	\N	t	162		2026-12-18 09:33:53.980127+00
1996	89	up	200	137	\N	t	162		2026-12-18 09:33:54.10787+00
1997	85	up	200	129	\N	t	162		2026-12-18 09:33:54.11952+00
1998	52	up	200	1324	\N	t	162		2026-12-18 09:33:54.168531+00
1999	12	up	200	1378	\N	t	162		2026-12-18 09:33:54.22294+00
2000	95	up	200	138	\N	t	162		2026-12-18 09:33:54.259169+00
2001	24	up	200	1426	\N	t	162		2026-12-18 09:33:54.271445+00
2002	18	up	200	1444	\N	t	162		2026-12-18 09:33:54.288692+00
2003	31	up	200	1459	\N	t	162		2026-12-18 09:33:54.302893+00
2004	20	up	200	1302	\N	t	162		2026-12-18 09:33:54.325643+00
2005	7	up	200	1343	\N	t	162		2026-12-18 09:33:54.374376+00
2011	32	up	200	1591	\N	t	162		2026-12-18 09:33:54.607291+00
2012	51	up	200	1405	\N	t	162		2026-12-18 09:33:54.770141+00
2013	13	up	200	1146	\N	t	162		2026-12-18 09:33:54.903075+00
2014	99	up	200	2474	\N	t	162		2026-12-18 09:33:55.723627+00
2015	57	up	200	2871	\N	t	162		2026-12-18 09:33:56.152433+00
2016	9	up	200	3289	\N	t	162		2026-12-18 09:33:56.301673+00
2017	101	up	200	126	\N	t	162		2026-12-18 09:33:57.956983+00
2019	75	up	200	144	\N	t	162		2026-12-18 09:33:57.975046+00
2023	76	up	200	153	\N	t	162		2026-12-18 09:33:57.984356+00
2021	72	up	200	134	\N	t	162		2026-12-18 09:33:57.965177+00
2024	64	up	200	140	\N	t	162		2026-12-18 09:33:57.970672+00
2025	68	up	200	138	\N	t	162		2026-12-18 09:33:57.968525+00
2026	39	up	200	1104	\N	t	162		2026-12-18 09:33:58.934685+00
2027	26	up	200	1114	\N	t	162		2026-12-18 09:33:58.944478+00
2028	41	up	200	1122	\N	t	162		2026-12-18 09:33:58.952068+00
2029	35	up	200	1129	\N	t	162		2026-12-18 09:33:58.959603+00
2030	38	up	200	1173	\N	t	162		2026-12-18 09:33:59.003425+00
2031	3	up	200	1388	\N	t	162		2026-12-18 09:33:59.2185+00
2032	2	up	200	1499	\N	t	162		2026-12-18 09:33:59.329588+00
2033	1	up	200	1693	\N	t	162		2026-12-18 09:33:59.523605+00
2034	70	up	200	1152	\N	t	162		2026-12-18 09:34:03.984468+00
2035	5	up	200	1161	\N	t	162		2026-12-18 09:34:03.992983+00
2036	36	up	200	1298	\N	t	162		2026-12-18 09:34:04.129916+00
2037	61	up	200	1365	\N	t	162		2026-12-18 09:34:04.196936+00
2038	43	up	200	1376	\N	t	162		2026-12-18 09:34:04.208446+00
2039	42	up	200	1769	\N	t	162		2026-12-18 09:34:04.601661+00
2040	28	up	200	2171	\N	t	162		2026-12-18 09:34:05.002425+00
2041	22	up	200	2452	\N	t	162		2026-12-18 09:34:05.284924+00
2042	6	up	200	3203	\N	t	162		2026-12-18 09:34:06.03541+00
2043	25	up	200	3287	\N	t	162		2026-12-18 09:34:06.118915+00
2044	59	up	200	3314	\N	t	162		2026-12-18 09:34:06.147052+00
2045	102	up	200	3385	\N	t	162		2026-12-18 09:34:06.217514+00
2046	80	up	200	4547	\N	t	162		2026-12-18 09:34:17.378812+00
2047	3	up	200	1471	\N	t	162		2026-12-18 09:34:19.298321+00
2048	2	up	200	1563	\N	t	162		2026-12-18 09:34:19.39056+00
2049	1	up	200	1666	\N	t	162		2026-12-18 09:34:19.493297+00
2050	3	up	200	2407	\N	t	162		2026-12-18 09:34:40.235018+00
2051	2	up	200	2491	\N	t	162		2026-12-18 09:34:40.31917+00
2052	1	up	200	2670	\N	t	162		2026-12-18 09:34:40.498558+00
2053	103	up	200	153	\N	t	162		2026-12-18 09:34:47.979767+00
2054	50	up	200	101	\N	t	162		2026-12-18 09:34:52.926998+00
2055	100	up	200	114	\N	t	162		2026-12-18 09:34:52.93966+00
2056	88	up	200	123	\N	t	162		2026-12-18 09:34:52.94897+00
2057	45	up	200	123	\N	t	162		2026-12-18 09:34:52.948855+00
2058	4	up	200	132	\N	t	162		2026-12-18 09:34:52.957368+00
2059	11	up	200	133	\N	t	162		2026-12-18 09:34:52.958941+00
2060	98	up	200	138	\N	t	162		2026-12-18 09:34:52.9641+00
2061	86	up	200	148	\N	t	162		2026-12-18 09:34:52.973873+00
2062	55	up	200	149	\N	t	162		2026-12-18 09:34:52.974117+00
2063	19	up	200	155	\N	t	162		2026-12-18 09:34:52.981197+00
2064	8	up	200	156	\N	t	162		2026-12-18 09:34:52.981359+00
2065	90	up	200	159	\N	t	162		2026-12-18 09:34:52.983921+00
2066	97	up	200	162	\N	t	162		2026-12-18 09:34:52.987154+00
2067	105	up	200	166	\N	t	162		2026-12-18 09:34:52.992103+00
2068	17	up	200	156	\N	t	162		2026-12-18 09:34:52.981496+00
2069	82	up	200	158	\N	t	162		2026-12-18 09:34:52.984217+00
2851	105	up	200	159	\N	t	162		2026-12-18 09:42:27.937955+00
2853	94	up	200	114	\N	t	162		2026-12-18 09:42:32.905482+00
2854	9	up	200	125	\N	t	162		2026-12-18 09:42:32.916733+00
2855	96	up	200	142	\N	t	162		2026-12-18 09:42:32.933057+00
2857	84	up	200	151	\N	t	162		2026-12-18 09:42:32.941976+00
2860	15	up	200	158	\N	t	162		2026-12-18 09:42:32.949621+00
2897	20	up	200	1437	\N	t	162		2026-12-18 09:42:34.226263+00
2898	7	up	200	1453	\N	t	162		2026-12-18 09:42:34.245296+00
2899	24	up	200	1366	\N	t	162		2026-12-18 09:42:34.313137+00
2900	13	up	200	1311	\N	t	162		2026-12-18 09:42:34.351627+00
2901	44	up	200	1422	\N	t	162		2026-12-18 09:42:34.376503+00
2902	32	up	200	1637	\N	t	162		2026-12-18 09:42:34.429005+00
2903	58	up	200	1134	\N	t	162		2026-12-18 09:42:34.452585+00
2904	51	up	200	1270	\N	t	162		2026-12-18 09:42:34.580762+00
2905	29	up	200	1805	\N	t	162		2026-12-18 09:42:34.596109+00
2906	52	up	200	1204	\N	t	162		2026-12-18 09:42:34.617863+00
2907	46	up	200	1317	\N	t	162		2026-12-18 09:42:34.647274+00
2908	18	up	200	2332	\N	t	162		2026-12-18 09:42:35.122386+00
2909	99	up	200	2523	\N	t	162		2026-12-18 09:42:35.443622+00
2910	57	up	200	2968	\N	t	162		2026-12-18 09:42:35.93821+00
2911	92	up	200	134	\N	t	162		2026-12-18 09:42:37.911565+00
2913	68	up	200	146	\N	t	162		2026-12-18 09:42:37.923729+00
2914	75	up	200	155	\N	t	162		2026-12-18 09:42:37.93259+00
2919	38	up	200	1131	\N	t	162		2026-12-18 09:42:38.907963+00
2921	39	up	200	1222	\N	t	162		2026-12-18 09:42:38.999768+00
2923	35	up	200	1235	\N	t	162		2026-12-18 09:42:39.011333+00
2924	41	up	200	1261	\N	t	162		2026-12-18 09:42:39.038601+00
2925	3	up	200	1441	\N	t	162		2026-12-18 09:42:39.217376+00
2926	2	up	200	1481	\N	t	162		2026-12-18 09:42:39.258328+00
2927	1	up	200	1631	\N	t	162		2026-12-18 09:42:39.407939+00
2928	70	up	200	1664	\N	t	162		2026-12-18 09:42:44.444379+00
2929	36	up	200	1860	\N	t	162		2026-12-18 09:42:44.639562+00
2932	43	up	200	2095	\N	t	162		2026-12-18 09:42:44.874487+00
2933	42	up	200	2241	\N	t	162		2026-12-18 09:42:45.021434+00
2934	28	up	200	2785	\N	t	162		2026-12-18 09:42:45.564333+00
2935	22	up	200	3137	\N	t	162		2026-12-18 09:42:45.917332+00
2936	102	up	200	3692	\N	t	162		2026-12-18 09:42:46.471249+00
2940	80	up	200	98	\N	t	162		2026-12-18 09:42:57.872603+00
2941	2	up	200	1439	\N	t	162		2026-12-18 09:42:59.214451+00
2956	4	up	200	144	\N	t	162		2026-12-18 09:43:32.92004+00
3033	76	up	200	160	\N	t	162		2026-12-18 09:43:42.939462+00
3074	8	up	200	180	\N	t	162		2026-12-18 09:44:37.941418+00
3195	27	up	200	156	\N	t	162		2026-12-18 09:45:43.282278+00
3217	54	up	200	212	\N	t	162		2026-12-18 09:45:48.333672+00
3292	98	up	200	157	\N	t	162		2026-12-18 09:46:43.285129+00
3312	93	up	200	164	\N	t	162		2026-12-18 09:46:48.294844+00
3376	36	up	200	131	\N	t	162		2026-12-18 09:47:03.257939+00
3377	70	up	200	1175	\N	t	162		2026-12-18 09:47:04.301363+00
3378	61	up	200	1399	\N	t	162		2026-12-18 09:47:04.526377+00
3379	43	up	200	1498	\N	t	162		2026-12-18 09:47:04.624298+00
3380	42	up	200	1751	\N	t	162		2026-12-18 09:47:04.877527+00
3381	22	up	200	2691	\N	t	162		2026-12-18 09:47:05.818033+00
3384	59	up	200	3348	\N	t	162		2026-12-18 09:47:06.474169+00
3397	82	up	200	116	\N	t	162		2026-12-18 09:47:48.227329+00
3398	19	up	200	128	\N	t	162		2026-12-18 09:47:48.23933+00
3399	45	up	200	138	\N	t	162		2026-12-18 09:47:48.249312+00
3401	105	up	200	141	\N	t	162		2026-12-18 09:47:48.252266+00
3404	98	up	200	147	\N	t	162		2026-12-18 09:47:48.258074+00
3408	50	up	200	151	\N	t	162		2026-12-18 09:47:48.262151+00
3410	10	up	200	207	\N	t	162		2026-12-18 09:47:48.318149+00
3411	74	up	200	127	\N	t	162		2026-12-18 09:47:53.241898+00
3412	71	up	200	132	\N	t	162		2026-12-18 09:47:53.246552+00
3413	15	up	200	138	\N	t	162		2026-12-18 09:47:53.251801+00
3416	104	up	200	143	\N	t	162		2026-12-18 09:47:53.257564+00
3418	9	up	200	149	\N	t	162		2026-12-18 09:47:53.262932+00
3420	95	up	200	154	\N	t	162		2026-12-18 09:47:53.268992+00
3422	78	up	200	169	\N	t	162		2026-12-18 09:47:53.283103+00
3424	93	up	200	180	\N	t	162		2026-12-18 09:47:53.294139+00
3425	60	up	200	205	\N	t	162		2026-12-18 09:47:53.319981+00
3431	20	up	200	137	\N	t	162		2026-12-18 09:47:58.250634+00
3432	89	up	200	140	\N	t	162		2026-12-18 09:47:58.255195+00
3433	79	up	200	150	\N	t	162		2026-12-18 09:47:58.265363+00
3434	14	up	200	164	\N	t	162		2026-12-18 09:47:58.278678+00
2070	10	up	200	194	\N	t	162		2026-12-18 09:34:53.020139+00
2071	65	up	200	321	\N	t	162		2026-12-18 09:34:58.144032+00
2072	79	up	200	330	\N	t	162		2026-12-18 09:34:58.153289+00
2073	94	up	200	332	\N	t	162		2026-12-18 09:34:58.155349+00
2074	23	up	200	343	\N	t	162		2026-12-18 09:34:58.166496+00
2075	16	up	200	334	\N	t	162		2026-12-18 09:34:58.156937+00
2076	14	up	200	348	\N	t	162		2026-12-18 09:34:58.171794+00
2078	95	up	200	348	\N	t	162		2026-12-18 09:34:58.171669+00
2077	89	up	200	334	\N	t	162		2026-12-18 09:34:58.156892+00
2079	81	up	200	355	\N	t	162		2026-12-18 09:34:58.178733+00
2080	53	up	200	362	\N	t	162		2026-12-18 09:34:58.1851+00
2081	73	up	200	362	\N	t	162		2026-12-18 09:34:58.18535+00
2082	48	up	200	386	\N	t	162		2026-12-18 09:34:58.209264+00
2083	60	up	200	399	\N	t	162		2026-12-18 09:34:58.221989+00
2084	96	up	200	150	\N	t	162		2026-12-18 09:34:58.308362+00
2085	33	up	200	114	\N	t	162		2026-12-18 09:34:58.312178+00
2086	71	up	200	157	\N	t	162		2026-12-18 09:34:58.31766+00
2087	104	up	200	127	\N	t	162		2026-12-18 09:34:58.325973+00
2088	93	up	200	146	\N	t	162		2026-12-18 09:34:58.326088+00
2089	2	up	200	509	\N	t	162		2026-12-18 09:34:58.331965+00
2090	27	up	200	118	\N	t	162		2026-12-18 09:34:58.332113+00
2091	21	up	200	164	\N	t	162		2026-12-18 09:34:58.362776+00
2092	34	up	200	223	\N	t	162		2026-12-18 09:34:58.401352+00
2093	15	up	200	139	\N	t	162		2026-12-18 09:34:58.475554+00
2094	37	up	200	93	\N	t	162		2026-12-18 09:34:58.497615+00
2095	67	up	200	132	\N	t	162		2026-12-18 09:34:58.635093+00
2096	3	up	200	371	\N	t	162		2026-12-18 09:34:58.687893+00
2097	63	up	200	116	\N	t	162		2026-12-18 09:34:58.755099+00
2098	54	up	200	98	\N	t	162		2026-12-18 09:34:58.790316+00
2099	49	up	200	106	\N	t	162		2026-12-18 09:34:58.900045+00
2100	56	up	200	169	\N	t	162		2026-12-18 09:34:58.927922+00
2101	78	up	200	130	\N	t	162		2026-12-18 09:34:59.034535+00
2102	40	up	200	175	\N	t	162		2026-12-18 09:34:59.21458+00
2103	52	up	200	1439	\N	t	162		2026-12-18 09:34:59.262319+00
2104	62	up	200	116	\N	t	162		2026-12-18 09:34:59.335389+00
2105	66	up	200	115	\N	t	162		2026-12-18 09:34:59.380615+00
2106	18	up	200	1578	\N	t	162		2026-12-18 09:34:59.401838+00
2107	13	up	200	1613	\N	t	162		2026-12-18 09:34:59.436131+00
2108	74	up	200	103	\N	t	162		2026-12-18 09:34:59.442848+00
2109	87	up	200	99	\N	t	162		2026-12-18 09:34:59.482578+00
2110	1	up	200	1296	\N	t	162		2026-12-18 09:34:59.522001+00
2111	24	up	200	1717	\N	t	162		2026-12-18 09:34:59.540429+00
2112	85	up	200	136	\N	t	162		2026-12-18 09:34:59.540986+00
2113	51	up	200	1718	\N	t	162		2026-12-18 09:34:59.541411+00
2114	91	up	200	131	\N	t	162		2026-12-18 09:34:59.57783+00
2115	7	up	200	1379	\N	t	162		2026-12-18 09:34:59.577847+00
2116	31	up	200	1402	\N	t	162		2026-12-18 09:34:59.586263+00
2117	46	up	200	1250	\N	t	162		2026-12-18 09:34:59.72924+00
2118	44	up	200	1580	\N	t	162		2026-12-18 09:34:59.729444+00
2119	30	up	200	1407	\N	t	162		2026-12-18 09:34:59.729372+00
2120	20	up	200	1400	\N	t	162		2026-12-18 09:34:59.729601+00
2121	12	up	200	1392	\N	t	162		2026-12-18 09:34:59.729621+00
2122	47	up	200	290	\N	t	162		2026-12-18 09:34:59.729532+00
2123	83	up	200	323	\N	t	162		2026-12-18 09:34:59.808843+00
2124	84	up	200	284	\N	t	162		2026-12-18 09:34:59.809656+00
2125	32	up	200	1526	\N	t	162		2026-12-18 09:34:59.893362+00
2126	29	up	200	1653	\N	t	162		2026-12-18 09:34:59.982153+00
2127	58	up	200	1198	\N	t	162		2026-12-18 09:35:00.130246+00
2128	99	up	200	2759	\N	t	162		2026-12-18 09:35:00.931776+00
2129	57	up	200	3678	\N	t	162		2026-12-18 09:35:01.500967+00
2130	9	up	200	3339	\N	t	162		2026-12-18 09:35:01.651668+00
2131	68	up	200	131	\N	t	162		2026-12-18 09:35:02.965189+00
2132	77	up	200	131	\N	t	162		2026-12-18 09:35:02.965386+00
2133	76	up	200	152	\N	t	162		2026-12-18 09:35:02.986939+00
2134	75	up	200	158	\N	t	162		2026-12-18 09:35:02.993562+00
2135	72	up	200	170	\N	t	162		2026-12-18 09:35:03.003874+00
2136	92	up	200	138	\N	t	162		2026-12-18 09:35:02.972646+00
2137	64	up	200	146	\N	t	162		2026-12-18 09:35:02.981166+00
2138	69	up	200	164	\N	t	162		2026-12-18 09:35:02.998672+00
2139	101	up	200	171	\N	t	162		2026-12-18 09:35:03.005218+00
2140	38	up	200	1439	\N	t	162		2026-12-18 09:35:04.273038+00
2141	26	up	200	1535	\N	t	162		2026-12-18 09:35:04.369404+00
2142	35	up	200	1531	\N	t	162		2026-12-18 09:35:04.369392+00
2143	39	up	200	1534	\N	t	162		2026-12-18 09:35:04.36939+00
2144	41	up	200	1534	\N	t	162		2026-12-18 09:35:04.370039+00
2145	70	up	200	1382	\N	t	162		2026-12-18 09:35:09.20782+00
2146	36	up	200	1395	\N	t	162		2026-12-18 09:35:09.231407+00
2165	45	up	200	156	\N	t	162		2026-12-18 09:35:57.986564+00
2167	97	up	200	167	\N	t	162		2026-12-18 09:35:57.999071+00
2169	55	up	200	175	\N	t	162		2026-12-18 09:35:58.0054+00
2177	105	up	200	202	\N	t	162		2026-12-18 09:35:58.032535+00
2182	2	up	200	475	\N	t	162		2026-12-18 09:35:58.305791+00
2183	1	up	200	690	\N	t	162		2026-12-18 09:35:58.522021+00
2184	63	up	200	144	\N	t	162		2026-12-18 09:36:02.973697+00
2186	54	up	200	160	\N	t	162		2026-12-18 09:36:02.990937+00
2193	56	up	200	227	\N	t	162		2026-12-18 09:36:03.059279+00
2194	53	up	200	116	\N	t	162		2026-12-18 09:36:03.110923+00
2195	71	up	200	120	\N	t	162		2026-12-18 09:36:03.11548+00
2196	87	up	200	109	\N	t	162		2026-12-18 09:36:03.129979+00
2197	93	up	200	136	\N	t	162		2026-12-18 09:36:03.154165+00
2198	94	up	200	115	\N	t	162		2026-12-18 09:36:03.177691+00
2199	40	up	200	189	\N	t	162		2026-12-18 09:36:03.1948+00
2200	16	up	200	122	\N	t	162		2026-12-18 09:36:03.241068+00
2209	65	up	200	122	\N	t	162		2026-12-18 09:36:03.565843+00
2210	84	up	200	135	\N	t	162		2026-12-18 09:36:03.704406+00
2213	11	up	200	6272	\N	t	162		2026-12-18 09:36:04.103671+00
2215	7	up	200	1342	\N	t	162		2026-12-18 09:36:04.172389+00
2216	52	up	200	1221	\N	t	162		2026-12-18 09:36:04.206386+00
2219	13	up	200	1242	\N	t	162		2026-12-18 09:36:04.22656+00
2220	74	up	200	133	\N	t	162		2026-12-18 09:36:04.250903+00
2221	31	up	200	1427	\N	t	162		2026-12-18 09:36:04.25458+00
2222	89	up	200	148	\N	t	162		2026-12-18 09:36:04.26227+00
2226	30	up	200	1510	\N	t	162		2026-12-18 09:36:04.339757+00
2228	83	up	200	115	\N	t	162		2026-12-18 09:36:04.346572+00
2230	81	up	200	119	\N	t	162		2026-12-18 09:36:04.351263+00
2243	64	up	200	152	\N	t	162		2026-12-18 09:36:07.974639+00
2265	102	up	200	3367	\N	t	162		2026-12-18 09:36:16.18587+00
2858	79	up	200	144	\N	t	162		2026-12-18 09:42:32.936185+00
2958	86	up	200	145	\N	t	162		2026-12-18 09:43:32.92094+00
3051	3	up	200	435	\N	t	162		2026-12-18 09:43:58.199579+00
3139	64	up	200	134	\N	t	162		2026-12-18 09:44:47.894467+00
3161	102	up	200	3332	\N	t	162		2026-12-18 09:44:56.09206+00
3197	93	up	200	155	\N	t	162		2026-12-18 09:45:43.282112+00
3218	66	up	200	211	\N	t	162		2026-12-18 09:45:48.331992+00
3295	86	up	200	157	\N	t	162		2026-12-18 09:46:43.285312+00
3316	56	up	200	213	\N	t	162		2026-12-18 09:46:48.343645+00
3318	87	up	200	147	\N	t	162		2026-12-18 09:46:53.275139+00
3320	69	up	200	154	\N	t	162		2026-12-18 09:46:53.282205+00
3323	14	up	200	172	\N	t	162		2026-12-18 09:46:53.297922+00
3324	62	up	200	176	\N	t	162		2026-12-18 09:46:53.302795+00
3382	28	up	200	2698	\N	t	162		2026-12-18 09:47:05.824836+00
3383	6	up	200	3171	\N	t	162		2026-12-18 09:47:06.29732+00
3385	25	up	200	3346	\N	t	162		2026-12-18 09:47:06.474053+00
3386	102	up	200	3376	\N	t	162		2026-12-18 09:47:06.501873+00
3387	80	up	200	424	\N	t	162		2026-12-18 09:47:13.544144+00
3409	8	up	200	151	\N	t	162		2026-12-18 09:47:48.262003+00
3446	66	up	200	119	\N	t	162		2026-12-18 09:47:58.387309+00
3447	54	up	200	106	\N	t	162		2026-12-18 09:47:58.393318+00
3448	85	up	200	111	\N	t	162		2026-12-18 09:47:58.404328+00
3449	72	up	200	120	\N	t	162		2026-12-18 09:47:58.409469+00
3451	92	up	200	119	\N	t	162		2026-12-18 09:47:58.414646+00
3452	87	up	200	101	\N	t	162		2026-12-18 09:47:58.474551+00
3453	23	up	200	115	\N	t	162		2026-12-18 09:47:58.511855+00
3454	75	up	200	123	\N	t	162		2026-12-18 09:47:58.515036+00
3455	84	up	200	111	\N	t	162		2026-12-18 09:47:58.528905+00
3456	68	up	200	141	\N	t	162		2026-12-18 09:47:58.554191+00
3457	65	up	200	102	\N	t	162		2026-12-18 09:47:58.581571+00
3458	47	up	200	186	\N	t	162		2026-12-18 09:47:58.605339+00
3459	62	up	200	112	\N	t	162		2026-12-18 09:47:58.696828+00
3460	83	up	200	105	\N	t	162		2026-12-18 09:47:58.713083+00
3461	91	up	200	113	\N	t	162		2026-12-18 09:47:58.813568+00
3462	69	up	200	123	\N	t	162		2026-12-18 09:47:58.839135+00
3463	13	up	200	1261	\N	t	162		2026-12-18 09:47:59.374693+00
3464	24	up	200	1331	\N	t	162		2026-12-18 09:47:59.444843+00
3465	7	up	200	1340	\N	t	162		2026-12-18 09:47:59.45494+00
3466	12	up	200	1178	\N	t	162		2026-12-18 09:47:59.500641+00
3471	46	up	200	1172	\N	t	162		2026-12-18 09:47:59.579728+00
3472	58	up	200	1136	\N	t	162		2026-12-18 09:47:59.669532+00
3473	44	up	200	1417	\N	t	162		2026-12-18 09:47:59.6757+00
3474	52	up	200	1169	\N	t	162		2026-12-18 09:47:59.684391+00
2147	5	up	200	1412	\N	t	162		2026-12-18 09:35:09.2331+00
2148	61	up	200	1445	\N	t	162		2026-12-18 09:35:09.266654+00
2149	43	up	200	1620	\N	t	162		2026-12-18 09:35:09.440721+00
2150	42	up	200	1891	\N	t	162		2026-12-18 09:35:09.726513+00
2151	22	up	200	2658	\N	t	162		2026-12-18 09:35:10.483101+00
2152	28	up	200	2674	\N	t	162		2026-12-18 09:35:10.498102+00
2153	6	up	200	3445	\N	t	162		2026-12-18 09:35:11.281984+00
2154	59	up	200	3512	\N	t	162		2026-12-18 09:35:11.332555+00
2155	102	up	200	3537	\N	t	162		2026-12-18 09:35:11.37238+00
2156	25	up	200	3575	\N	t	162		2026-12-18 09:35:11.400497+00
2157	2	up	200	1418	\N	t	162		2026-12-18 09:35:19.240876+00
2158	3	up	200	1440	\N	t	162		2026-12-18 09:35:19.262551+00
2159	1	up	200	1611	\N	t	162		2026-12-18 09:35:19.433791+00
2160	80	up	200	1921	\N	t	162		2026-12-18 09:35:19.74371+00
2161	3	up	200	1408	\N	t	162		2026-12-18 09:35:39.234759+00
2162	2	up	200	1457	\N	t	162		2026-12-18 09:35:39.282512+00
2163	1	up	200	1673	\N	t	162		2026-12-18 09:35:39.498447+00
2164	103	up	200	103	\N	t	162		2026-12-18 09:35:52.923189+00
2166	50	up	200	156	\N	t	162		2026-12-18 09:35:57.986459+00
2168	100	up	200	177	\N	t	162		2026-12-18 09:35:58.007918+00
2171	19	up	200	163	\N	t	162		2026-12-18 09:35:57.994665+00
2170	82	up	200	167	\N	t	162		2026-12-18 09:35:57.998362+00
2172	86	up	200	170	\N	t	162		2026-12-18 09:35:58.00153+00
2173	4	up	200	192	\N	t	162		2026-12-18 09:35:58.022555+00
2175	98	up	200	182	\N	t	162		2026-12-18 09:35:58.014344+00
2174	90	up	200	178	\N	t	162		2026-12-18 09:35:58.008561+00
2176	8	up	200	199	\N	t	162		2026-12-18 09:35:58.030529+00
2178	17	up	200	210	\N	t	162		2026-12-18 09:35:58.04208+00
2179	88	up	200	211	\N	t	162		2026-12-18 09:35:58.04314+00
2180	10	up	200	233	\N	t	162		2026-12-18 09:35:58.064652+00
2181	3	up	200	473	\N	t	162		2026-12-18 09:35:58.304061+00
2185	67	up	200	146	\N	t	162		2026-12-18 09:36:02.973688+00
2187	49	up	200	160	\N	t	162		2026-12-18 09:36:02.991064+00
2188	15	up	200	155	\N	t	162		2026-12-18 09:36:02.982367+00
2189	27	up	200	165	\N	t	162		2026-12-18 09:36:02.992925+00
2190	14	up	200	162	\N	t	162		2026-12-18 09:36:02.992852+00
2191	104	up	200	178	\N	t	162		2026-12-18 09:36:03.011939+00
2192	47	up	200	228	\N	t	162		2026-12-18 09:36:03.057432+00
2201	48	up	200	180	\N	t	162		2026-12-18 09:36:03.241188+00
2202	66	up	200	117	\N	t	162		2026-12-18 09:36:03.274464+00
2203	60	up	200	185	\N	t	162		2026-12-18 09:36:03.301357+00
2204	37	up	200	85	\N	t	162		2026-12-18 09:36:03.330171+00
2205	23	up	200	105	\N	t	162		2026-12-18 09:36:03.348916+00
2206	62	up	200	119	\N	t	162		2026-12-18 09:36:03.42393+00
2207	73	up	200	101	\N	t	162		2026-12-18 09:36:03.433714+00
2208	79	up	200	128	\N	t	162		2026-12-18 09:36:03.562716+00
2211	21	up	200	147	\N	t	162		2026-12-18 09:36:03.714473+00
2212	95	up	200	377	\N	t	162		2026-12-18 09:36:04.101843+00
2214	34	up	200	390	\N	t	162		2026-12-18 09:36:04.107159+00
2217	20	up	200	1382	\N	t	162		2026-12-18 09:36:04.211644+00
2218	58	up	200	1209	\N	t	162		2026-12-18 09:36:04.226749+00
2223	12	up	200	1437	\N	t	162		2026-12-18 09:36:04.264554+00
2224	96	up	200	129	\N	t	162		2026-12-18 09:36:04.312022+00
2225	78	up	200	132	\N	t	162		2026-12-18 09:36:04.327468+00
2227	91	up	200	122	\N	t	162		2026-12-18 09:36:04.339876+00
2229	85	up	200	125	\N	t	162		2026-12-18 09:36:04.339889+00
2231	33	up	200	92	\N	t	162		2026-12-18 09:36:04.352762+00
2232	18	up	200	1546	\N	t	162		2026-12-18 09:36:04.378204+00
2233	29	up	200	1581	\N	t	162		2026-12-18 09:36:04.412578+00
2234	32	up	200	1599	\N	t	162		2026-12-18 09:36:04.430164+00
2235	24	up	200	1336	\N	t	162		2026-12-18 09:36:04.469227+00
2236	51	up	200	1392	\N	t	162		2026-12-18 09:36:04.590511+00
2237	44	up	200	1433	\N	t	162		2026-12-18 09:36:04.613637+00
2238	46	up	200	2248	\N	t	162		2026-12-18 09:36:05.600389+00
2239	99	up	200	2462	\N	t	162		2026-12-18 09:36:05.739746+00
2240	9	up	200	3448	\N	t	162		2026-12-18 09:36:06.280215+00
2241	57	up	200	2801	\N	t	162		2026-12-18 09:36:07.05063+00
2242	92	up	200	145	\N	t	162		2026-12-18 09:36:07.968246+00
2244	101	up	200	166	\N	t	162		2026-12-18 09:36:07.989692+00
2245	75	up	200	156	\N	t	162		2026-12-18 09:36:07.978059+00
2246	76	up	200	161	\N	t	162		2026-12-18 09:36:07.982667+00
2247	72	up	200	162	\N	t	162		2026-12-18 09:36:07.984224+00
2248	77	up	200	159	\N	t	162		2026-12-18 09:36:07.982349+00
2249	68	up	200	161	\N	t	162		2026-12-18 09:36:07.983976+00
2250	69	up	200	203	\N	t	162		2026-12-18 09:36:08.026816+00
2251	26	up	200	1138	\N	t	162		2026-12-18 09:36:08.960325+00
2252	41	up	200	1171	\N	t	162		2026-12-18 09:36:08.993565+00
2253	35	up	200	1212	\N	t	162		2026-12-18 09:36:09.034354+00
2254	38	up	200	1237	\N	t	162		2026-12-18 09:36:09.060575+00
2255	39	up	200	1249	\N	t	162		2026-12-18 09:36:09.07224+00
2256	5	up	200	1230	\N	t	162		2026-12-18 09:36:14.049545+00
2257	36	up	200	1246	\N	t	162		2026-12-18 09:36:14.066105+00
2258	70	up	200	1258	\N	t	162		2026-12-18 09:36:14.076954+00
2259	61	up	200	1331	\N	t	162		2026-12-18 09:36:14.150531+00
2260	43	up	200	1387	\N	t	162		2026-12-18 09:36:14.205161+00
2261	42	up	200	1820	\N	t	162		2026-12-18 09:36:14.638736+00
2262	28	up	200	2428	\N	t	162		2026-12-18 09:36:15.246909+00
2263	22	up	200	2455	\N	t	162		2026-12-18 09:36:15.273651+00
2264	59	up	200	3367	\N	t	162		2026-12-18 09:36:16.185952+00
2266	25	up	200	3442	\N	t	162		2026-12-18 09:36:16.261172+00
2267	6	up	200	3462	\N	t	162		2026-12-18 09:36:16.280331+00
2268	2	up	200	1474	\N	t	162		2026-12-18 09:36:19.291585+00
2269	3	up	200	1485	\N	t	162		2026-12-18 09:36:19.302924+00
2270	1	up	200	1644	\N	t	162		2026-12-18 09:36:19.462095+00
2271	80	up	200	6749	\N	t	162		2026-12-18 09:36:29.567295+00
2272	2	up	200	1425	\N	t	162		2026-12-18 09:36:39.245695+00
2273	3	up	200	1442	\N	t	162		2026-12-18 09:36:39.263339+00
2274	1	up	200	1673	\N	t	162		2026-12-18 09:36:39.493081+00
2275	103	up	200	122	\N	t	162		2026-12-18 09:36:57.930992+00
2276	3	up	200	1470	\N	t	162		2026-12-18 09:36:59.278602+00
2277	2	up	200	1489	\N	t	162		2026-12-18 09:36:59.297707+00
2278	1	up	200	1662	\N	t	162		2026-12-18 09:36:59.470331+00
2279	45	up	200	129	\N	t	162		2026-12-18 09:37:02.942078+00
2280	55	up	200	130	\N	t	162		2026-12-18 09:37:02.942257+00
2281	100	up	200	134	\N	t	162		2026-12-18 09:37:02.945894+00
2282	19	up	200	137	\N	t	162		2026-12-18 09:37:02.949113+00
2283	90	up	200	138	\N	t	162		2026-12-18 09:37:02.949406+00
2285	82	up	200	150	\N	t	162		2026-12-18 09:37:02.963631+00
2286	50	up	200	152	\N	t	162		2026-12-18 09:37:02.963759+00
2284	4	up	200	140	\N	t	162		2026-12-18 09:37:02.951942+00
2287	97	up	200	157	\N	t	162		2026-12-18 09:37:02.969406+00
2288	86	up	200	162	\N	t	162		2026-12-18 09:37:02.974547+00
2289	17	up	200	163	\N	t	162		2026-12-18 09:37:02.97464+00
2290	105	up	200	157	\N	t	162		2026-12-18 09:37:02.96963+00
2291	8	up	200	163	\N	t	162		2026-12-18 09:37:02.975068+00
2292	88	up	200	163	\N	t	162		2026-12-18 09:37:02.975046+00
2293	98	up	200	165	\N	t	162		2026-12-18 09:37:02.978381+00
2294	10	up	200	200	\N	t	162		2026-12-18 09:37:03.012771+00
2295	11	up	200	124	\N	t	162		2026-12-18 09:37:07.931439+00
2296	83	up	200	137	\N	t	162		2026-12-18 09:37:07.945024+00
2297	78	up	200	143	\N	t	162		2026-12-18 09:37:07.951019+00
2298	66	up	200	151	\N	t	162		2026-12-18 09:37:07.958715+00
2299	27	up	200	152	\N	t	162		2026-12-18 09:37:07.959973+00
2300	96	up	200	162	\N	t	162		2026-12-18 09:37:07.970397+00
2301	16	up	200	162	\N	t	162		2026-12-18 09:37:07.970397+00
2302	91	up	200	167	\N	t	162		2026-12-18 09:37:07.975239+00
2303	23	up	200	154	\N	t	162		2026-12-18 09:37:07.961582+00
2304	79	up	200	174	\N	t	162		2026-12-18 09:37:07.981807+00
2305	49	up	200	183	\N	t	162		2026-12-18 09:37:07.99104+00
2306	89	up	200	168	\N	t	162		2026-12-18 09:37:07.975724+00
2307	47	up	200	195	\N	t	162		2026-12-18 09:37:08.003141+00
2308	40	up	200	221	\N	t	162		2026-12-18 09:37:08.029067+00
2309	56	up	200	229	\N	t	162		2026-12-18 09:37:08.036787+00
2310	37	up	200	121	\N	t	162		2026-12-18 09:37:08.084458+00
2311	62	up	200	151	\N	t	162		2026-12-18 09:37:08.133551+00
2312	14	up	200	160	\N	t	162		2026-12-18 09:37:08.137642+00
2313	65	up	200	154	\N	t	162		2026-12-18 09:37:08.150522+00
2314	63	up	200	147	\N	t	162		2026-12-18 09:37:08.171629+00
2315	15	up	200	145	\N	t	162		2026-12-18 09:37:08.193202+00
2316	67	up	200	145	\N	t	162		2026-12-18 09:37:08.194114+00
2317	54	up	200	108	\N	t	162		2026-12-18 09:37:08.245959+00
2318	84	up	200	119	\N	t	162		2026-12-18 09:37:08.27255+00
2319	87	up	200	105	\N	t	162		2026-12-18 09:37:08.279669+00
2320	94	up	200	118	\N	t	162		2026-12-18 09:37:08.31492+00
2321	95	up	200	120	\N	t	162		2026-12-18 09:37:08.318209+00
2322	81	up	200	125	\N	t	162		2026-12-18 09:37:08.374911+00
2323	85	up	200	112	\N	t	162		2026-12-18 09:37:08.388405+00
2324	104	up	200	119	\N	t	162		2026-12-18 09:37:08.402641+00
2325	33	up	200	103	\N	t	162		2026-12-18 09:37:08.422923+00
2326	71	up	200	125	\N	t	162		2026-12-18 09:37:08.516442+00
2327	93	up	200	122	\N	t	162		2026-12-18 09:37:08.528134+00
2328	48	up	200	181	\N	t	162		2026-12-18 09:37:08.559913+00
2342	44	up	200	1478	\N	t	162		2026-12-18 09:37:09.619424+00
2345	18	up	200	1540	\N	t	162		2026-12-18 09:37:09.630841+00
2347	32	up	200	1716	\N	t	162		2026-12-18 09:37:09.73702+00
2355	75	up	200	138	\N	t	162		2026-12-18 09:37:12.949379+00
2357	92	up	200	154	\N	t	162		2026-12-18 09:37:12.964793+00
2358	76	up	200	161	\N	t	162		2026-12-18 09:37:12.971616+00
2859	53	up	200	143	\N	t	162		2026-12-18 09:42:32.935446+00
2959	50	up	200	152	\N	t	162		2026-12-18 09:43:32.928837+00
2963	10	up	200	212	\N	t	162		2026-12-18 09:43:32.987722+00
2964	9	up	200	150	\N	t	162		2026-12-18 09:43:37.932568+00
2966	27	up	200	167	\N	t	162		2026-12-18 09:43:37.951306+00
2968	49	up	200	171	\N	t	162		2026-12-18 09:43:37.955715+00
2971	14	up	200	193	\N	t	162		2026-12-18 09:43:37.977873+00
2972	65	up	200	120	\N	t	162		2026-12-18 09:43:38.070982+00
2973	37	up	200	128	\N	t	162		2026-12-18 09:43:38.089212+00
2974	16	up	200	136	\N	t	162		2026-12-18 09:43:38.10415+00
2975	60	up	200	172	\N	t	162		2026-12-18 09:43:38.154667+00
2994	3	up	200	1439	\N	t	162		2026-12-18 09:43:39.222543+00
2995	87	up	200	119	\N	t	162		2026-12-18 09:43:39.232091+00
2996	83	up	200	106	\N	t	162		2026-12-18 09:43:39.289604+00
2997	21	up	200	134	\N	t	162		2026-12-18 09:43:39.29547+00
2998	56	up	200	145	\N	t	162		2026-12-18 09:43:39.298719+00
2999	85	up	200	108	\N	t	162		2026-12-18 09:43:39.309678+00
3000	91	up	200	107	\N	t	162		2026-12-18 09:43:39.325191+00
3001	24	up	200	1257	\N	t	162		2026-12-18 09:43:39.331134+00
3003	78	up	200	105	\N	t	162		2026-12-18 09:43:39.340488+00
3007	84	up	200	126	\N	t	162		2026-12-18 09:43:39.351825+00
3011	96	up	200	98	\N	t	162		2026-12-18 09:43:39.399954+00
3012	81	up	200	109	\N	t	162		2026-12-18 09:43:39.42322+00
3014	95	up	200	104	\N	t	162		2026-12-18 09:43:39.433+00
3017	79	up	200	131	\N	t	162		2026-12-18 09:43:39.467372+00
3020	44	up	200	1429	\N	t	162		2026-12-18 09:43:39.536169+00
3026	68	up	200	133	\N	t	162		2026-12-18 09:43:42.911572+00
3027	72	up	200	138	\N	t	162		2026-12-18 09:43:42.917601+00
3028	77	up	200	149	\N	t	162		2026-12-18 09:43:42.928014+00
3029	69	up	200	157	\N	t	162		2026-12-18 09:43:42.936027+00
3031	101	up	200	160	\N	t	162		2026-12-18 09:43:42.939339+00
3052	2	up	200	441	\N	t	162		2026-12-18 09:43:58.20506+00
3053	1	up	200	691	\N	t	162		2026-12-18 09:43:58.4549+00
3162	3	up	200	429	\N	t	162		2026-12-18 09:44:58.555355+00
3163	2	up	200	461	\N	t	162		2026-12-18 09:44:58.587169+00
3164	1	up	200	612	\N	t	162		2026-12-18 09:44:58.737615+00
3165	80	up	200	88	\N	t	162		2026-12-18 09:45:03.215768+00
3169	103	up	200	88	\N	t	162		2026-12-18 09:45:33.212269+00
3170	100	up	200	116	\N	t	162		2026-12-18 09:45:38.238258+00
3171	55	up	200	127	\N	t	162		2026-12-18 09:45:38.248895+00
3173	97	up	200	133	\N	t	162		2026-12-18 09:45:38.254708+00
3175	105	up	200	147	\N	t	162		2026-12-18 09:45:38.269786+00
3178	98	up	200	151	\N	t	162		2026-12-18 09:45:38.275201+00
3180	50	up	200	155	\N	t	162		2026-12-18 09:45:38.278775+00
3199	71	up	200	173	\N	t	162		2026-12-18 09:45:43.299679+00
3202	9	up	200	194	\N	t	162		2026-12-18 09:45:43.321404+00
3203	60	up	200	208	\N	t	162		2026-12-18 09:45:43.334474+00
3205	48	up	200	226	\N	t	162		2026-12-18 09:45:43.352701+00
3206	56	up	200	232	\N	t	162		2026-12-18 09:45:43.359183+00
3207	49	up	200	124	\N	t	162		2026-12-18 09:45:48.245134+00
3209	69	up	200	148	\N	t	162		2026-12-18 09:45:48.269301+00
3210	87	up	200	190	\N	t	162		2026-12-18 09:45:48.310948+00
3211	63	up	200	199	\N	t	162		2026-12-18 09:45:48.320209+00
3214	75	up	200	206	\N	t	162		2026-12-18 09:45:48.327192+00
3215	37	up	200	231	\N	t	162		2026-12-18 09:45:48.352955+00
3219	101	up	200	158	\N	t	162		2026-12-18 09:45:48.414108+00
3220	79	up	200	152	\N	t	162		2026-12-18 09:45:48.471007+00
3223	23	up	200	112	\N	t	162		2026-12-18 09:45:48.4729+00
3226	76	up	200	127	\N	t	162		2026-12-18 09:45:48.501664+00
3227	92	up	200	127	\N	t	162		2026-12-18 09:45:48.50189+00
3228	99	up	200	102	\N	t	162		2026-12-18 09:45:48.519014+00
3229	33	up	200	100	\N	t	162		2026-12-18 09:45:48.576161+00
3230	64	up	200	114	\N	t	162		2026-12-18 09:45:48.622086+00
3296	19	up	200	167	\N	t	162		2026-12-18 09:46:43.295971+00
3322	66	up	200	159	\N	t	162		2026-12-18 09:46:53.282563+00
3325	92	up	200	186	\N	t	162		2026-12-18 09:46:53.312273+00
3330	40	up	200	258	\N	t	162		2026-12-18 09:46:53.384707+00
2329	21	up	200	135	\N	t	162		2026-12-18 09:37:08.561856+00
2330	74	up	200	115	\N	t	162		2026-12-18 09:37:08.680589+00
2331	34	up	200	176	\N	t	162		2026-12-18 09:37:08.696603+00
2332	53	up	200	113	\N	t	162		2026-12-18 09:37:08.797782+00
2333	60	up	200	166	\N	t	162		2026-12-18 09:37:08.865929+00
2334	73	up	200	112	\N	t	162		2026-12-18 09:37:08.913375+00
2335	52	up	200	1123	\N	t	162		2026-12-18 09:37:09.067614+00
2336	20	up	200	1283	\N	t	162		2026-12-18 09:37:09.091309+00
2337	46	up	200	1263	\N	t	162		2026-12-18 09:37:09.238939+00
2338	12	up	200	1254	\N	t	162		2026-12-18 09:37:09.246499+00
2339	30	up	200	1450	\N	t	162		2026-12-18 09:37:09.257928+00
2340	58	up	200	1332	\N	t	162		2026-12-18 09:37:09.280768+00
2341	7	up	200	1653	\N	t	162		2026-12-18 09:37:09.619302+00
2343	29	up	200	1662	\N	t	162		2026-12-18 09:37:09.619579+00
2344	31	up	200	1812	\N	t	162		2026-12-18 09:37:09.619618+00
2346	24	up	200	1416	\N	t	162		2026-12-18 09:37:09.737432+00
2348	51	up	200	1216	\N	t	162		2026-12-18 09:37:09.779277+00
2349	13	up	200	1216	\N	t	162		2026-12-18 09:37:09.748309+00
2350	99	up	200	2586	\N	t	162		2026-12-18 09:37:10.394104+00
2351	57	up	200	2770	\N	t	162		2026-12-18 09:37:10.57858+00
2352	9	up	200	3696	\N	t	162		2026-12-18 09:37:11.742255+00
2353	69	up	200	134	\N	t	162		2026-12-18 09:37:12.944839+00
2354	77	up	200	138	\N	t	162		2026-12-18 09:37:12.949272+00
2356	64	up	200	154	\N	t	162		2026-12-18 09:37:12.964886+00
2359	68	up	200	161	\N	t	162		2026-12-18 09:37:12.97161+00
2360	72	up	200	156	\N	t	162		2026-12-18 09:37:12.966605+00
2361	101	up	200	154	\N	t	162		2026-12-18 09:37:12.965033+00
2362	35	up	200	1093	\N	t	162		2026-12-18 09:37:13.904275+00
2363	26	up	200	1112	\N	t	162		2026-12-18 09:37:13.922301+00
2364	39	up	200	1120	\N	t	162		2026-12-18 09:37:13.931599+00
2365	41	up	200	1160	\N	t	162		2026-12-18 09:37:13.971057+00
2366	38	up	200	1241	\N	t	162		2026-12-18 09:37:14.052232+00
2367	36	up	200	1297	\N	t	162		2026-12-18 09:37:19.111938+00
2368	5	up	200	1362	\N	t	162		2026-12-18 09:37:19.177546+00
2369	70	up	200	1369	\N	t	162		2026-12-18 09:37:19.183042+00
2370	61	up	200	1382	\N	t	162		2026-12-18 09:37:19.195681+00
2371	3	up	200	1393	\N	t	162		2026-12-18 09:37:19.20796+00
2372	2	up	200	1576	\N	t	162		2026-12-18 09:37:19.390602+00
2373	43	up	200	1618	\N	t	162		2026-12-18 09:37:19.432052+00
2374	1	up	200	1628	\N	t	162		2026-12-18 09:37:19.443078+00
2375	42	up	200	1995	\N	t	162		2026-12-18 09:37:19.80895+00
2376	28	up	200	2716	\N	t	162		2026-12-18 09:37:20.530356+00
2377	22	up	200	2834	\N	t	162		2026-12-18 09:37:20.649193+00
2378	6	up	200	3291	\N	t	162		2026-12-18 09:37:21.105473+00
2379	102	up	200	3355	\N	t	162		2026-12-18 09:37:21.169668+00
2380	59	up	200	3361	\N	t	162		2026-12-18 09:37:21.175984+00
2381	25	up	200	3511	\N	t	162		2026-12-18 09:37:21.325944+00
2382	80	up	200	2858	\N	t	162		2026-12-18 09:37:35.668816+00
2383	3	up	200	1446	\N	t	162		2026-12-18 09:37:39.248663+00
2384	2	up	200	1485	\N	t	162		2026-12-18 09:37:39.287115+00
2385	1	up	200	1668	\N	t	162		2026-12-18 09:37:39.469888+00
2386	3	up	200	1434	\N	t	162		2026-12-18 09:37:59.236921+00
2387	2	up	200	1436	\N	t	162		2026-12-18 09:37:59.238882+00
2388	1	up	200	1645	\N	t	162		2026-12-18 09:37:59.448365+00
2389	103	up	200	95	\N	t	162		2026-12-18 09:38:02.899848+00
2390	19	up	200	135	\N	t	162		2026-12-18 09:38:07.936646+00
2391	50	up	200	139	\N	t	162		2026-12-18 09:38:07.942098+00
2392	8	up	200	171	\N	t	162		2026-12-18 09:38:07.972657+00
2393	88	up	200	171	\N	t	162		2026-12-18 09:38:07.972771+00
2394	45	up	200	140	\N	t	162		2026-12-18 09:38:07.942396+00
2395	100	up	200	171	\N	t	162		2026-12-18 09:38:07.97273+00
2396	55	up	200	169	\N	t	162		2026-12-18 09:38:07.97271+00
2397	90	up	200	172	\N	t	162		2026-12-18 09:38:07.974014+00
2398	86	up	200	180	\N	t	162		2026-12-18 09:38:07.983092+00
2399	97	up	200	178	\N	t	162		2026-12-18 09:38:07.980137+00
2400	17	up	200	182	\N	t	162		2026-12-18 09:38:07.984642+00
2401	4	up	200	319	\N	t	162		2026-12-18 09:38:08.120792+00
2402	105	up	200	320	\N	t	162		2026-12-18 09:38:08.12212+00
2403	98	up	200	322	\N	t	162		2026-12-18 09:38:08.123562+00
2404	10	up	200	320	\N	t	162		2026-12-18 09:38:08.122981+00
2405	82	up	200	392	\N	t	162		2026-12-18 09:38:08.19334+00
2406	27	up	200	127	\N	t	162		2026-12-18 09:38:12.933838+00
2407	11	up	200	129	\N	t	162		2026-12-18 09:38:12.934882+00
2408	15	up	200	142	\N	t	162		2026-12-18 09:38:12.948546+00
2409	37	up	200	140	\N	t	162		2026-12-18 09:38:12.948539+00
2410	63	up	200	135	\N	t	162		2026-12-18 09:38:12.941335+00
2411	79	up	200	136	\N	t	162		2026-12-18 09:38:12.943332+00
2412	65	up	200	136	\N	t	162		2026-12-18 09:38:12.943228+00
2418	14	up	200	179	\N	t	162		2026-12-18 09:38:12.984374+00
2419	56	up	200	210	\N	t	162		2026-12-18 09:38:13.01675+00
2420	93	up	200	111	\N	t	162		2026-12-18 09:38:13.064628+00
2421	73	up	200	121	\N	t	162		2026-12-18 09:38:13.070114+00
2422	23	up	200	118	\N	t	162		2026-12-18 09:38:13.09823+00
2423	16	up	200	143	\N	t	162		2026-12-18 09:38:13.126967+00
2424	96	up	200	111	\N	t	162		2026-12-18 09:38:13.131578+00
2425	71	up	200	142	\N	t	162		2026-12-18 09:38:13.13166+00
2426	21	up	200	156	\N	t	162		2026-12-18 09:38:13.139604+00
2427	60	up	200	192	\N	t	162		2026-12-18 09:38:13.163034+00
2428	89	up	200	108	\N	t	162		2026-12-18 09:38:13.176301+00
2429	66	up	200	107	\N	t	162		2026-12-18 09:38:13.179886+00
2430	33	up	200	99	\N	t	162		2026-12-18 09:38:13.234423+00
2431	54	up	200	112	\N	t	162		2026-12-18 09:38:13.241927+00
2432	91	up	200	126	\N	t	162		2026-12-18 09:38:13.262279+00
2433	83	up	200	124	\N	t	162		2026-12-18 09:38:13.267187+00
2434	48	up	200	166	\N	t	162		2026-12-18 09:38:13.267707+00
2435	87	up	200	94	\N	t	162		2026-12-18 09:38:13.273289+00
2436	94	up	200	109	\N	t	162		2026-12-18 09:38:13.276025+00
2437	104	up	200	342	\N	t	162		2026-12-18 09:38:13.322161+00
2438	47	up	200	189	\N	t	162		2026-12-18 09:38:13.373275+00
2439	84	up	200	105	\N	t	162		2026-12-18 09:38:13.378683+00
2440	67	up	200	118	\N	t	162		2026-12-18 09:38:13.383615+00
2441	53	up	200	115	\N	t	162		2026-12-18 09:38:13.387951+00
2442	40	up	200	179	\N	t	162		2026-12-18 09:38:13.416814+00
2443	95	up	200	121	\N	t	162		2026-12-18 09:38:13.509648+00
2444	81	up	200	123	\N	t	162		2026-12-18 09:38:13.635998+00
2445	13	up	200	1237	\N	t	162		2026-12-18 09:38:14.042978+00
2446	52	up	200	1321	\N	t	162		2026-12-18 09:38:14.129827+00
2447	20	up	200	1359	\N	t	162		2026-12-18 09:38:14.165556+00
2448	18	up	200	1380	\N	t	162		2026-12-18 09:38:14.185835+00
2449	46	up	200	1301	\N	t	162		2026-12-18 09:38:14.250574+00
2450	24	up	200	1284	\N	t	162		2026-12-18 09:38:14.257496+00
2451	44	up	200	1404	\N	t	162		2026-12-18 09:38:14.369869+00
2452	29	up	200	1609	\N	t	162		2026-12-18 09:38:14.41467+00
2453	58	up	200	1207	\N	t	162		2026-12-18 09:38:14.451881+00
2454	34	up	200	1186	\N	t	162		2026-12-18 09:38:14.510909+00
2455	12	up	200	1271	\N	t	162		2026-12-18 09:38:14.547732+00
2456	7	up	200	1304	\N	t	162		2026-12-18 09:38:14.680833+00
2457	30	up	200	1269	\N	t	162		2026-12-18 09:38:14.688665+00
2460	32	up	200	1531	\N	t	162		2026-12-18 09:38:14.81147+00
2461	99	up	200	2642	\N	t	162		2026-12-18 09:38:15.596586+00
2462	57	up	200	2908	\N	t	162		2026-12-18 09:38:15.889398+00
2463	9	up	200	3316	\N	t	162		2026-12-18 09:38:16.12415+00
2464	68	up	200	416	\N	t	162		2026-12-18 09:38:18.218237+00
2465	92	up	200	421	\N	t	162		2026-12-18 09:38:18.223063+00
2469	64	up	200	480	\N	t	162		2026-12-18 09:38:18.282418+00
2470	76	up	200	487	\N	t	162		2026-12-18 09:38:18.288894+00
2471	69	up	200	489	\N	t	162		2026-12-18 09:38:18.291059+00
2472	101	up	200	493	\N	t	162		2026-12-18 09:38:18.295876+00
2473	26	up	200	1372	\N	t	162		2026-12-18 09:38:19.173946+00
2474	3	up	200	1431	\N	t	162		2026-12-18 09:38:19.233281+00
2475	39	up	200	1441	\N	t	162		2026-12-18 09:38:19.243574+00
2476	35	up	200	1443	\N	t	162		2026-12-18 09:38:19.245303+00
2477	2	up	200	1458	\N	t	162		2026-12-18 09:38:19.259925+00
2478	41	up	200	1465	\N	t	162		2026-12-18 09:38:19.267348+00
2479	38	up	200	1605	\N	t	162		2026-12-18 09:38:19.408454+00
2480	1	up	200	1613	\N	t	162		2026-12-18 09:38:19.416823+00
2481	70	up	200	1159	\N	t	162		2026-12-18 09:38:23.963246+00
2482	36	up	200	1210	\N	t	162		2026-12-18 09:38:24.014209+00
2483	5	up	200	1246	\N	t	162		2026-12-18 09:38:24.04948+00
2484	61	up	200	1281	\N	t	162		2026-12-18 09:38:24.085142+00
2485	43	up	200	1454	\N	t	162		2026-12-18 09:38:24.257793+00
2486	42	up	200	1699	\N	t	162		2026-12-18 09:38:24.50279+00
2487	28	up	200	2344	\N	t	162		2026-12-18 09:38:25.147942+00
2488	22	up	200	2501	\N	t	162		2026-12-18 09:38:25.30481+00
2489	6	up	200	3195	\N	t	162		2026-12-18 09:38:25.998534+00
2490	59	up	200	3320	\N	t	162		2026-12-18 09:38:26.123508+00
2491	25	up	200	3354	\N	t	162		2026-12-18 09:38:26.157954+00
2492	102	up	200	3427	\N	t	162		2026-12-18 09:38:26.230802+00
2493	3	up	200	1394	\N	t	162		2026-12-18 09:38:39.203447+00
2494	2	up	200	1525	\N	t	162		2026-12-18 09:38:39.332122+00
2413	74	up	200	155	\N	t	162		2026-12-18 09:38:12.961966+00
2414	85	up	200	159	\N	t	162		2026-12-18 09:38:12.966046+00
2417	62	up	200	167	\N	t	162		2026-12-18 09:38:12.975827+00
2862	78	up	200	162	\N	t	162		2026-12-18 09:42:32.952248+00
2960	98	up	200	151	\N	t	162		2026-12-18 09:43:32.928968+00
3054	80	up	200	94	\N	t	162		2026-12-18 09:44:02.858955+00
3166	3	up	200	1406	\N	t	162		2026-12-18 09:45:19.535192+00
3167	2	up	200	1499	\N	t	162		2026-12-18 09:45:19.628503+00
3168	1	up	200	1932	\N	t	162		2026-12-18 09:45:20.061172+00
3198	94	up	200	158	\N	t	162		2026-12-18 09:45:43.285868+00
3254	51	up	200	1481	\N	t	162		2026-12-18 09:45:50.10706+00
3255	57	up	200	3026	\N	t	162		2026-12-18 09:45:51.298817+00
3256	35	up	200	1060	\N	t	162		2026-12-18 09:45:54.183907+00
3257	39	up	200	1104	\N	t	162		2026-12-18 09:45:54.227812+00
3258	38	up	200	1117	\N	t	162		2026-12-18 09:45:54.240827+00
3259	41	up	200	1126	\N	t	162		2026-12-18 09:45:54.249672+00
3260	26	up	200	1137	\N	t	162		2026-12-18 09:45:54.260763+00
3261	36	up	200	155	\N	t	162		2026-12-18 09:45:58.278678+00
3262	70	up	200	1128	\N	t	162		2026-12-18 09:45:59.252262+00
3263	5	up	200	1159	\N	t	162		2026-12-18 09:45:59.283662+00
3264	61	up	200	1332	\N	t	162		2026-12-18 09:45:59.45665+00
3265	43	up	200	1389	\N	t	162		2026-12-18 09:45:59.513527+00
3266	3	up	200	1411	\N	t	162		2026-12-18 09:45:59.535653+00
3267	2	up	200	1457	\N	t	162		2026-12-18 09:45:59.581632+00
3268	1	up	200	1639	\N	t	162		2026-12-18 09:45:59.763319+00
3269	42	up	200	1685	\N	t	162		2026-12-18 09:45:59.809804+00
3270	28	up	200	2319	\N	t	162		2026-12-18 09:46:00.443744+00
3271	22	up	200	2473	\N	t	162		2026-12-18 09:46:00.597647+00
3272	6	up	200	3155	\N	t	162		2026-12-18 09:46:01.27966+00
3273	102	up	200	3298	\N	t	162		2026-12-18 09:46:01.422194+00
3274	25	up	200	3332	\N	t	162		2026-12-18 09:46:01.455946+00
3275	59	up	200	3356	\N	t	162		2026-12-18 09:46:01.480623+00
3286	97	up	200	146	\N	t	162		2026-12-18 09:46:43.274963+00
3288	105	up	200	156	\N	t	162		2026-12-18 09:46:43.28482+00
3291	90	up	200	162	\N	t	162		2026-12-18 09:46:43.290483+00
3293	17	up	200	167	\N	t	162		2026-12-18 09:46:43.29473+00
3297	8	up	200	169	\N	t	162		2026-12-18 09:46:43.296046+00
3299	82	up	200	352	\N	t	162		2026-12-18 09:46:43.48043+00
3300	27	up	200	129	\N	t	162		2026-12-18 09:46:48.25956+00
3302	31	up	200	146	\N	t	162		2026-12-18 09:46:48.276795+00
3303	73	up	200	153	\N	t	162		2026-12-18 09:46:48.284188+00
3306	78	up	200	163	\N	t	162		2026-12-18 09:46:48.293777+00
3309	74	up	200	173	\N	t	162		2026-12-18 09:46:48.303504+00
3313	9	up	200	180	\N	t	162		2026-12-18 09:46:48.309415+00
3314	48	up	200	212	\N	t	162		2026-12-18 09:46:48.343395+00
3319	72	up	200	152	\N	t	162		2026-12-18 09:46:53.275257+00
3321	85	up	200	156	\N	t	162		2026-12-18 09:46:53.282136+00
3326	68	up	200	182	\N	t	162		2026-12-18 09:46:53.312211+00
3328	83	up	200	182	\N	t	162		2026-12-18 09:46:53.312122+00
3327	63	up	200	184	\N	t	162		2026-12-18 09:46:53.312512+00
3337	47	up	200	239	\N	t	162		2026-12-18 09:46:53.521783+00
3338	89	up	200	122	\N	t	162		2026-12-18 09:46:53.593402+00
3342	77	up	200	121	\N	t	162		2026-12-18 09:46:53.646618+00
3343	65	up	200	139	\N	t	162		2026-12-18 09:46:53.66547+00
3344	37	up	200	134	\N	t	162		2026-12-18 09:46:53.738339+00
3345	75	up	200	154	\N	t	162		2026-12-18 09:46:53.76518+00
3346	64	up	200	142	\N	t	162		2026-12-18 09:46:53.783026+00
3347	23	up	200	131	\N	t	162		2026-12-18 09:46:53.791065+00
3355	7	up	200	1270	\N	t	162		2026-12-18 09:46:54.396865+00
3357	52	up	200	1261	\N	t	162		2026-12-18 09:46:54.565686+00
3359	18	up	200	1323	\N	t	162		2026-12-18 09:46:54.6047+00
3361	44	up	200	1493	\N	t	162		2026-12-18 09:46:54.61709+00
3362	24	up	200	1229	\N	t	162		2026-12-18 09:46:54.725359+00
3363	32	up	200	1538	\N	t	162		2026-12-18 09:46:54.845206+00
3364	29	up	200	1594	\N	t	162		2026-12-18 09:46:54.897158+00
3365	13	up	200	1237	\N	t	162		2026-12-18 09:46:54.91562+00
3366	57	up	200	2787	\N	t	162		2026-12-18 09:46:56.111116+00
3367	39	up	200	1088	\N	t	162		2026-12-18 09:46:59.204798+00
3368	41	up	200	1132	\N	t	162		2026-12-18 09:46:59.249617+00
3369	35	up	200	1170	\N	t	162		2026-12-18 09:46:59.287069+00
3370	38	up	200	1177	\N	t	162		2026-12-18 09:46:59.293718+00
3371	26	up	200	1214	\N	t	162		2026-12-18 09:46:59.331563+00
3372	2	up	200	1422	\N	t	162		2026-12-18 09:46:59.53944+00
3373	3	up	200	1445	\N	t	162		2026-12-18 09:46:59.562136+00
3374	1	up	200	2637	\N	t	162		2026-12-18 09:47:00.754262+00
2415	78	up	200	162	\N	t	162		2026-12-18 09:38:12.9694+00
2416	49	up	200	166	\N	t	162		2026-12-18 09:38:12.97293+00
2458	51	up	200	1307	\N	t	162		2026-12-18 09:38:14.689295+00
2459	31	up	200	1298	\N	t	162		2026-12-18 09:38:14.689003+00
2466	77	up	200	422	\N	t	162		2026-12-18 09:38:18.224405+00
2467	72	up	200	424	\N	t	162		2026-12-18 09:38:18.228082+00
2468	75	up	200	423	\N	t	162		2026-12-18 09:38:18.226673+00
2917	72	up	200	157	\N	t	162		2026-12-18 09:42:37.934468+00
2969	66	up	200	168	\N	t	162		2026-12-18 09:43:37.953459+00
3055	3	up	200	1452	\N	t	162		2026-12-18 09:44:19.24488+00
3056	2	up	200	1478	\N	t	162		2026-12-18 09:44:19.270755+00
3057	1	up	200	1663	\N	t	162		2026-12-18 09:44:19.45554+00
3058	103	up	200	110	\N	t	162		2026-12-18 09:44:32.872292+00
3059	45	up	200	113	\N	t	162		2026-12-18 09:44:37.87512+00
3060	86	up	200	137	\N	t	162		2026-12-18 09:44:37.899416+00
3062	55	up	200	147	\N	t	162		2026-12-18 09:44:37.909017+00
3066	88	up	200	162	\N	t	162		2026-12-18 09:44:37.923807+00
3070	17	up	200	177	\N	t	162		2026-12-18 09:44:37.939276+00
3082	9	up	200	169	\N	t	162		2026-12-18 09:44:42.930733+00
3083	104	up	200	182	\N	t	162		2026-12-18 09:44:42.943385+00
3089	60	up	200	259	\N	t	162		2026-12-18 09:44:43.020282+00
3090	71	up	200	157	\N	t	162		2026-12-18 09:44:43.056257+00
3091	93	up	200	142	\N	t	162		2026-12-18 09:44:43.075702+00
3092	96	up	200	118	\N	t	162		2026-12-18 09:44:43.089011+00
3093	56	up	200	152	\N	t	162		2026-12-18 09:44:43.099987+00
3094	21	up	200	173	\N	t	162		2026-12-18 09:44:43.108175+00
3095	95	up	200	112	\N	t	162		2026-12-18 09:44:43.117164+00
3096	34	up	200	200	\N	t	162		2026-12-18 09:44:43.149559+00
3097	53	up	200	119	\N	t	162		2026-12-18 09:44:43.179544+00
3098	33	up	200	91	\N	t	162		2026-12-18 09:44:43.183381+00
3099	16	up	200	122	\N	t	162		2026-12-18 09:44:43.201497+00
3100	62	up	200	111	\N	t	162		2026-12-18 09:44:43.223639+00
3101	23	up	200	122	\N	t	162		2026-12-18 09:44:43.227155+00
3102	14	up	200	142	\N	t	162		2026-12-18 09:44:43.262767+00
3103	65	up	200	112	\N	t	162		2026-12-18 09:44:43.266235+00
3104	37	up	200	100	\N	t	162		2026-12-18 09:44:43.304875+00
3114	91	up	200	114	\N	t	162		2026-12-18 09:44:43.491273+00
3115	85	up	200	120	\N	t	162		2026-12-18 09:44:43.560507+00
3116	47	up	200	137	\N	t	162		2026-12-18 09:44:43.570557+00
3117	40	up	200	166	\N	t	162		2026-12-18 09:44:43.661124+00
3118	67	up	200	113	\N	t	162		2026-12-18 09:44:43.67861+00
3119	11	up	200	1248	\N	t	162		2026-12-18 09:44:44.008763+00
3120	12	up	200	1280	\N	t	162		2026-12-18 09:44:44.041623+00
3121	13	up	200	1309	\N	t	162		2026-12-18 09:44:44.06997+00
3127	29	up	200	1596	\N	t	162		2026-12-18 09:44:44.356837+00
3128	32	up	200	1611	\N	t	162		2026-12-18 09:44:44.372096+00
3129	44	up	200	1415	\N	t	162		2026-12-18 09:44:44.431993+00
3130	24	up	200	1238	\N	t	162		2026-12-18 09:44:44.46924+00
3131	58	up	200	1103	\N	t	162		2026-12-18 09:44:44.524791+00
3132	52	up	200	1155	\N	t	162		2026-12-18 09:44:44.650843+00
3133	51	up	200	1346	\N	t	162		2026-12-18 09:44:44.699352+00
3134	99	up	200	2520	\N	t	162		2026-12-18 09:44:45.541854+00
3135	57	up	200	2798	\N	t	162		2026-12-18 09:44:45.825667+00
3136	72	up	200	133	\N	t	162		2026-12-18 09:44:47.893346+00
3143	69	up	200	159	\N	t	162		2026-12-18 09:44:47.91862+00
3145	26	up	200	1085	\N	t	162		2026-12-18 09:44:48.844596+00
3146	41	up	200	1101	\N	t	162		2026-12-18 09:44:48.861268+00
3147	39	up	200	1203	\N	t	162		2026-12-18 09:44:48.962874+00
3148	35	up	200	1215	\N	t	162		2026-12-18 09:44:48.974798+00
3149	38	up	200	1231	\N	t	162		2026-12-18 09:44:48.990813+00
3150	36	up	200	1175	\N	t	162		2026-12-18 09:44:53.936084+00
3151	70	up	200	1184	\N	t	162		2026-12-18 09:44:53.944433+00
3152	5	up	200	1227	\N	t	162		2026-12-18 09:44:53.987603+00
3153	61	up	200	1371	\N	t	162		2026-12-18 09:44:54.13131+00
3154	43	up	200	1421	\N	t	162		2026-12-18 09:44:54.182037+00
3155	42	up	200	1726	\N	t	162		2026-12-18 09:44:54.487114+00
3156	28	up	200	2229	\N	t	162		2026-12-18 09:44:54.988791+00
3157	22	up	200	2502	\N	t	162		2026-12-18 09:44:55.262477+00
3158	6	up	200	3176	\N	t	162		2026-12-18 09:44:55.937265+00
3159	59	up	200	3271	\N	t	162		2026-12-18 09:44:56.031818+00
3160	25	up	200	3331	\N	t	162		2026-12-18 09:44:56.091953+00
3172	82	up	200	127	\N	t	162		2026-12-18 09:45:38.250601+00
3177	17	up	200	149	\N	t	162		2026-12-18 09:45:38.271267+00
3190	74	up	200	148	\N	t	162		2026-12-18 09:45:43.274297+00
3196	104	up	200	168	\N	t	162		2026-12-18 09:45:43.294936+00
2495	1	up	200	1703	\N	t	162		2026-12-18 09:38:39.509361+00
2496	80	up	200	1808	\N	t	162		2026-12-18 09:38:39.614873+00
2497	2	up	200	413	\N	t	162		2026-12-18 09:38:58.213963+00
2498	3	up	200	422	\N	t	162		2026-12-18 09:38:58.223454+00
2499	1	up	200	595	\N	t	162		2026-12-18 09:38:58.396699+00
2500	103	up	200	120	\N	t	162		2026-12-18 09:39:07.914866+00
2501	19	up	200	115	\N	t	162		2026-12-18 09:39:12.911603+00
2502	4	up	200	128	\N	t	162		2026-12-18 09:39:12.924551+00
2503	45	up	200	133	\N	t	162		2026-12-18 09:39:12.929596+00
2505	50	up	200	137	\N	t	162		2026-12-18 09:39:12.933977+00
2508	86	up	200	145	\N	t	162		2026-12-18 09:39:12.941093+00
2509	55	up	200	147	\N	t	162		2026-12-18 09:39:12.943866+00
2512	98	up	200	160	\N	t	162		2026-12-18 09:39:12.955752+00
2513	17	up	200	165	\N	t	162		2026-12-18 09:39:12.961236+00
2918	101	up	200	158	\N	t	162		2026-12-18 09:42:37.934473+00
2970	54	up	200	169	\N	t	162		2026-12-18 09:43:37.953251+00
3061	97	up	200	137	\N	t	162		2026-12-18 09:44:37.899382+00
3063	19	up	200	147	\N	t	162		2026-12-18 09:44:37.909042+00
3064	100	up	200	156	\N	t	162		2026-12-18 09:44:37.917971+00
3067	4	up	200	167	\N	t	162		2026-12-18 09:44:37.929075+00
3174	86	up	200	129	\N	t	162		2026-12-18 09:45:38.250639+00
3176	45	up	200	148	\N	t	162		2026-12-18 09:45:38.270472+00
3179	19	up	200	151	\N	t	162		2026-12-18 09:45:38.275161+00
3183	88	up	200	161	\N	t	162		2026-12-18 09:45:38.283086+00
3184	8	up	200	167	\N	t	162		2026-12-18 09:45:38.288358+00
3185	10	up	200	208	\N	t	162		2026-12-18 09:45:38.331422+00
3186	3	up	200	1382	\N	t	162		2026-12-18 09:45:39.504028+00
3187	2	up	200	1447	\N	t	162		2026-12-18 09:45:39.569579+00
3188	1	up	200	1640	\N	t	162		2026-12-18 09:45:39.762253+00
3189	15	up	200	147	\N	t	162		2026-12-18 09:45:43.274175+00
3191	81	up	200	157	\N	t	162		2026-12-18 09:45:43.284718+00
3193	78	up	200	165	\N	t	162		2026-12-18 09:45:43.291425+00
3201	96	up	200	168	\N	t	162		2026-12-18 09:45:43.294966+00
3204	21	up	200	227	\N	t	162		2026-12-18 09:45:43.352799+00
3276	80	up	200	107	\N	t	162		2026-12-18 09:46:08.23018+00
3305	96	up	200	144	\N	t	162		2026-12-18 09:46:48.274568+00
3329	54	up	200	189	\N	t	162		2026-12-18 09:46:53.312567+00
3388	3	up	200	1419	\N	t	162		2026-12-18 09:47:19.53606+00
3389	2	up	200	1472	\N	t	162		2026-12-18 09:47:19.588718+00
3390	1	up	200	1709	\N	t	162		2026-12-18 09:47:19.825687+00
3391	3	up	200	1391	\N	t	162		2026-12-18 09:47:39.503645+00
3392	2	up	200	1481	\N	t	162		2026-12-18 09:47:39.593415+00
3393	1	up	200	1623	\N	t	162		2026-12-18 09:47:39.735267+00
3394	103	up	200	106	\N	t	162		2026-12-18 09:47:43.21931+00
3395	100	up	200	95	\N	t	162		2026-12-18 09:47:48.206373+00
3396	4	up	200	114	\N	t	162		2026-12-18 09:47:48.224892+00
3400	97	up	200	138	\N	t	162		2026-12-18 09:47:48.249553+00
3402	86	up	200	141	\N	t	162		2026-12-18 09:47:48.252422+00
3403	90	up	200	146	\N	t	162		2026-12-18 09:47:48.257526+00
3414	73	up	200	137	\N	t	162		2026-12-18 09:47:53.251946+00
3415	27	up	200	142	\N	t	162		2026-12-18 09:47:53.255853+00
3417	31	up	200	139	\N	t	162		2026-12-18 09:47:53.25369+00
3419	96	up	200	150	\N	t	162		2026-12-18 09:47:53.264923+00
3421	81	up	200	154	\N	t	162		2026-12-18 09:47:53.268825+00
3423	94	up	200	168	\N	t	162		2026-12-18 09:47:53.282992+00
3426	56	up	200	207	\N	t	162		2026-12-18 09:47:53.321681+00
3427	48	up	200	217	\N	t	162		2026-12-18 09:47:53.331056+00
3428	21	up	200	221	\N	t	162		2026-12-18 09:47:53.335153+00
3429	49	up	200	124	\N	t	162		2026-12-18 09:47:58.237979+00
3430	76	up	200	137	\N	t	162		2026-12-18 09:47:58.250634+00
3435	37	up	200	169	\N	t	162		2026-12-18 09:47:58.283615+00
3437	16	up	200	174	\N	t	162		2026-12-18 09:47:58.288221+00
3443	99	up	200	100	\N	t	162		2026-12-18 09:47:58.353769+00
3450	63	up	200	130	\N	t	162		2026-12-18 09:47:58.411682+00
3467	11	up	200	1195	\N	t	162		2026-12-18 09:47:59.502279+00
3468	3	up	200	1424	\N	t	162		2026-12-18 09:47:59.537652+00
3469	30	up	200	1226	\N	t	162		2026-12-18 09:47:59.570524+00
3470	2	up	200	1466	\N	t	162		2026-12-18 09:47:59.579831+00
3484	38	up	200	1250	\N	t	162		2026-12-18 09:48:04.36246+00
3490	43	up	200	1376	\N	t	162		2026-12-18 09:48:09.482374+00
3491	42	up	200	1762	\N	t	162		2026-12-18 09:48:09.869006+00
3492	28	up	200	2438	\N	t	162		2026-12-18 09:48:10.54516+00
3493	22	up	200	2454	\N	t	162		2026-12-18 09:48:10.560652+00
3494	6	up	200	3248	\N	t	162		2026-12-18 09:48:11.354484+00
3495	102	up	200	3301	\N	t	162		2026-12-18 09:48:11.407399+00
2504	90	up	200	135	\N	t	162		2026-12-18 09:39:12.931486+00
2506	82	up	200	139	\N	t	162		2026-12-18 09:39:12.935489+00
2507	100	up	200	142	\N	t	162		2026-12-18 09:39:12.938592+00
2510	88	up	200	148	\N	t	162		2026-12-18 09:39:12.943937+00
2511	97	up	200	145	\N	t	162		2026-12-18 09:39:12.94155+00
2514	105	up	200	175	\N	t	162		2026-12-18 09:39:12.971292+00
2515	8	up	200	173	\N	t	162		2026-12-18 09:39:12.968943+00
2516	10	up	200	210	\N	t	162		2026-12-18 09:39:13.005886+00
2517	94	up	200	131	\N	t	162		2026-12-18 09:39:17.93874+00
2518	62	up	200	151	\N	t	162		2026-12-18 09:39:17.957748+00
2519	83	up	200	151	\N	t	162		2026-12-18 09:39:17.959143+00
2520	74	up	200	159	\N	t	162		2026-12-18 09:39:17.966448+00
2521	91	up	200	162	\N	t	162		2026-12-18 09:39:17.969172+00
2522	78	up	200	152	\N	t	162		2026-12-18 09:39:17.959509+00
2523	73	up	200	173	\N	t	162		2026-12-18 09:39:17.980737+00
2524	37	up	200	183	\N	t	162		2026-12-18 09:39:17.990814+00
2525	63	up	200	183	\N	t	162		2026-12-18 09:39:17.990982+00
2526	54	up	200	187	\N	t	162		2026-12-18 09:39:17.993385+00
2527	47	up	200	202	\N	t	162		2026-12-18 09:39:18.009836+00
2528	40	up	200	248	\N	t	162		2026-12-18 09:39:18.055749+00
2529	11	up	200	106	\N	t	162		2026-12-18 09:39:18.100868+00
2530	27	up	200	123	\N	t	162		2026-12-18 09:39:18.108297+00
2531	9	up	200	108	\N	t	162		2026-12-18 09:39:18.166791+00
2532	14	up	200	147	\N	t	162		2026-12-18 09:39:18.251743+00
2533	65	up	200	107	\N	t	162		2026-12-18 09:39:18.277354+00
2534	66	up	200	107	\N	t	162		2026-12-18 09:39:18.362679+00
2535	2	up	200	387	\N	t	162		2026-12-18 09:39:18.38217+00
2536	3	up	200	398	\N	t	162		2026-12-18 09:39:18.412081+00
2537	16	up	200	111	\N	t	162		2026-12-18 09:39:18.476768+00
2538	49	up	200	117	\N	t	162		2026-12-18 09:39:18.50245+00
2539	67	up	200	116	\N	t	162		2026-12-18 09:39:18.531354+00
2540	1	up	200	587	\N	t	162		2026-12-18 09:39:18.560736+00
2541	31	up	200	84	\N	t	162		2026-12-18 09:39:18.564525+00
2542	93	up	200	439	\N	t	162		2026-12-18 09:39:18.974078+00
2543	95	up	200	410	\N	t	162		2026-12-18 09:39:18.974447+00
2544	71	up	200	408	\N	t	162		2026-12-18 09:39:18.976058+00
2545	87	up	200	127	\N	t	162		2026-12-18 09:39:19.106176+00
2546	56	up	200	600	\N	t	162		2026-12-18 09:39:19.106292+00
2547	81	up	200	114	\N	t	162		2026-12-18 09:39:19.115024+00
2548	13	up	200	1301	\N	t	162		2026-12-18 09:39:19.108064+00
2549	21	up	200	142	\N	t	162		2026-12-18 09:39:19.122357+00
2550	52	up	200	1343	\N	t	162		2026-12-18 09:39:19.150996+00
2551	7	up	200	1229	\N	t	162		2026-12-18 09:39:19.17216+00
2552	51	up	200	1365	\N	t	162		2026-12-18 09:39:19.17225+00
2553	24	up	200	1381	\N	t	162		2026-12-18 09:39:19.188037+00
2554	20	up	200	1413	\N	t	162		2026-12-18 09:39:19.220252+00
2555	85	up	200	112	\N	t	162		2026-12-18 09:39:19.222675+00
2556	84	up	200	114	\N	t	162		2026-12-18 09:39:19.225018+00
2557	96	up	200	113	\N	t	162		2026-12-18 09:39:19.23154+00
2558	89	up	200	125	\N	t	162		2026-12-18 09:39:19.250662+00
2559	33	up	200	82	\N	t	162		2026-12-18 09:39:19.274003+00
2560	79	up	200	104	\N	t	162		2026-12-18 09:39:19.279404+00
2561	60	up	200	172	\N	t	162		2026-12-18 09:39:19.300132+00
2562	12	up	200	1324	\N	t	162		2026-12-18 09:39:19.309171+00
2563	18	up	200	1343	\N	t	162		2026-12-18 09:39:19.315041+00
2564	48	up	200	148	\N	t	162		2026-12-18 09:39:19.324829+00
2565	23	up	200	99	\N	t	162		2026-12-18 09:39:19.334956+00
2566	104	up	200	111	\N	t	162		2026-12-18 09:39:19.337777+00
2567	53	up	200	109	\N	t	162		2026-12-18 09:39:19.337751+00
2568	30	up	200	1369	\N	t	162		2026-12-18 09:39:19.382703+00
2569	34	up	200	168	\N	t	162		2026-12-18 09:39:19.392046+00
2570	46	up	200	1285	\N	t	162		2026-12-18 09:39:19.397598+00
2571	58	up	200	1228	\N	t	162		2026-12-18 09:39:19.508795+00
2572	29	up	200	1545	\N	t	162		2026-12-18 09:39:19.509877+00
2573	32	up	200	1587	\N	t	162		2026-12-18 09:39:19.550902+00
2574	99	up	200	2623	\N	t	162		2026-12-18 09:39:20.430236+00
2575	44	up	200	1341	\N	t	162		2026-12-18 09:39:20.495262+00
2576	57	up	200	3157	\N	t	162		2026-12-18 09:39:20.964551+00
2577	15	up	200	3664	\N	t	162		2026-12-18 09:39:21.471648+00
2578	69	up	200	125	\N	t	162		2026-12-18 09:39:22.936383+00
2579	92	up	200	127	\N	t	162		2026-12-18 09:39:22.937714+00
2580	76	up	200	138	\N	t	162		2026-12-18 09:39:22.948115+00
2581	77	up	200	135	\N	t	162		2026-12-18 09:39:22.94799+00
2582	68	up	200	144	\N	t	162		2026-12-18 09:39:22.953931+00
2583	72	up	200	147	\N	t	162		2026-12-18 09:39:22.95692+00
2584	64	up	200	149	\N	t	162		2026-12-18 09:39:22.959094+00
2585	101	up	200	139	\N	t	162		2026-12-18 09:39:22.950506+00
2586	75	up	200	147	\N	t	162		2026-12-18 09:39:22.95731+00
2587	35	up	200	1099	\N	t	162		2026-12-18 09:39:23.911764+00
2588	41	up	200	1122	\N	t	162		2026-12-18 09:39:23.935131+00
2589	26	up	200	1156	\N	t	162		2026-12-18 09:39:23.966705+00
2590	39	up	200	1174	\N	t	162		2026-12-18 09:39:23.984809+00
2591	38	up	200	1182	\N	t	162		2026-12-18 09:39:23.992172+00
2592	36	up	200	1144	\N	t	162		2026-12-18 09:39:28.940268+00
2593	5	up	200	1243	\N	t	162		2026-12-18 09:39:29.038596+00
2594	70	up	200	1310	\N	t	162		2026-12-18 09:39:29.106437+00
2595	61	up	200	1365	\N	t	162		2026-12-18 09:39:29.160794+00
2596	43	up	200	1558	\N	t	162		2026-12-18 09:39:29.353699+00
2597	42	up	200	1780	\N	t	162		2026-12-18 09:39:29.576347+00
2598	28	up	200	2124	\N	t	162		2026-12-18 09:39:29.920541+00
2599	22	up	200	2535	\N	t	162		2026-12-18 09:39:30.33156+00
2600	59	up	200	3164	\N	t	162		2026-12-18 09:39:30.959717+00
2601	6	up	200	3286	\N	t	162		2026-12-18 09:39:31.081678+00
2602	102	up	200	3334	\N	t	162		2026-12-18 09:39:31.12969+00
2603	25	up	200	3374	\N	t	162		2026-12-18 09:39:31.170004+00
2604	3	up	200	1396	\N	t	162		2026-12-18 09:39:39.190172+00
2605	2	up	200	1440	\N	t	162		2026-12-18 09:39:39.234057+00
2606	1	up	200	1689	\N	t	162		2026-12-18 09:39:39.483339+00
2607	80	up	200	106	\N	t	162		2026-12-18 09:39:42.902007+00
2608	3	up	200	1394	\N	t	162		2026-12-18 09:39:59.186559+00
2609	2	up	200	1434	\N	t	162		2026-12-18 09:39:59.225948+00
2610	1	up	200	1631	\N	t	162		2026-12-18 09:39:59.422806+00
2611	103	up	200	123	\N	t	162		2026-12-18 09:40:12.912263+00
2612	45	up	200	107	\N	t	162		2026-12-18 09:40:17.897646+00
2613	19	up	200	110	\N	t	162		2026-12-18 09:40:17.900034+00
2614	88	up	200	141	\N	t	162		2026-12-18 09:40:17.931033+00
2615	100	up	200	142	\N	t	162		2026-12-18 09:40:17.932505+00
2616	55	up	200	150	\N	t	162		2026-12-18 09:40:17.940949+00
2617	4	up	200	151	\N	t	162		2026-12-18 09:40:17.940805+00
2618	90	up	200	158	\N	t	162		2026-12-18 09:40:17.948939+00
2619	50	up	200	158	\N	t	162		2026-12-18 09:40:17.948956+00
2620	86	up	200	150	\N	t	162		2026-12-18 09:40:17.940947+00
2621	17	up	200	168	\N	t	162		2026-12-18 09:40:17.957853+00
2622	97	up	200	167	\N	t	162		2026-12-18 09:40:17.957831+00
2623	98	up	200	159	\N	t	162		2026-12-18 09:40:17.948973+00
2624	82	up	200	159	\N	t	162		2026-12-18 09:40:17.948973+00
2625	8	up	200	158	\N	t	162		2026-12-18 09:40:17.949037+00
2626	105	up	200	176	\N	t	162		2026-12-18 09:40:17.966333+00
2627	10	up	200	194	\N	t	162		2026-12-18 09:40:17.983618+00
2628	3	up	200	1392	\N	t	162		2026-12-18 09:40:19.181743+00
2629	2	up	200	1544	\N	t	162		2026-12-18 09:40:19.334539+00
2630	1	up	200	1629	\N	t	162		2026-12-18 09:40:19.419446+00
2631	33	up	200	101	\N	t	162		2026-12-18 09:40:22.896412+00
2632	95	up	200	136	\N	t	162		2026-12-18 09:40:22.931528+00
2633	74	up	200	140	\N	t	162		2026-12-18 09:40:22.935196+00
2634	104	up	200	151	\N	t	162		2026-12-18 09:40:22.94597+00
2635	56	up	200	189	\N	t	162		2026-12-18 09:40:22.983988+00
2636	71	up	200	189	\N	t	162		2026-12-18 09:40:22.983886+00
2637	47	up	200	190	\N	t	162		2026-12-18 09:40:22.985331+00
2638	34	up	200	221	\N	t	162		2026-12-18 09:40:23.015492+00
2639	48	up	200	228	\N	t	162		2026-12-18 09:40:23.022638+00
2640	60	up	200	228	\N	t	162		2026-12-18 09:40:23.022981+00
2641	23	up	200	114	\N	t	162		2026-12-18 09:40:23.052237+00
2642	21	up	200	148	\N	t	162		2026-12-18 09:40:23.054569+00
2643	16	up	200	130	\N	t	162		2026-12-18 09:40:23.064298+00
2644	79	up	200	118	\N	t	162		2026-12-18 09:40:23.06682+00
2645	53	up	200	131	\N	t	162		2026-12-18 09:40:23.118238+00
2646	37	up	200	115	\N	t	162		2026-12-18 09:40:23.118605+00
2647	78	up	200	114	\N	t	162		2026-12-18 09:40:23.139999+00
2648	84	up	200	154	\N	t	162		2026-12-18 09:40:23.221107+00
2649	85	up	200	164	\N	t	162		2026-12-18 09:40:23.221613+00
2650	87	up	200	169	\N	t	162		2026-12-18 09:40:23.224931+00
2651	83	up	200	209	\N	t	162		2026-12-18 09:40:23.228975+00
2652	91	up	200	196	\N	t	162		2026-12-18 09:40:23.223804+00
2653	40	up	200	175	\N	t	162		2026-12-18 09:40:23.244585+00
2654	14	up	200	199	\N	t	162		2026-12-18 09:40:23.342192+00
2655	27	up	200	134	\N	t	162		2026-12-18 09:40:23.359311+00
2656	9	up	200	133	\N	t	162		2026-12-18 09:40:23.360699+00
2657	15	up	200	131	\N	t	162		2026-12-18 09:40:23.362+00
2658	11	up	200	118	\N	t	162		2026-12-18 09:40:23.365555+00
2659	67	up	200	132	\N	t	162		2026-12-18 09:40:23.507203+00
2662	94	up	200	97	\N	t	162		2026-12-18 09:40:23.536288+00
2663	96	up	200	122	\N	t	162		2026-12-18 09:40:23.554646+00
2664	63	up	200	140	\N	t	162		2026-12-18 09:40:23.657042+00
2667	49	up	200	122	\N	t	162		2026-12-18 09:40:23.693796+00
2668	73	up	200	139	\N	t	162		2026-12-18 09:40:23.809262+00
2671	81	up	200	135	\N	t	162		2026-12-18 09:40:23.837815+00
2672	31	up	200	101	\N	t	162		2026-12-18 09:40:23.91941+00
2673	13	up	200	1238	\N	t	162		2026-12-18 09:40:24.033738+00
2674	46	up	200	1287	\N	t	162		2026-12-18 09:40:24.081797+00
2675	52	up	200	1321	\N	t	162		2026-12-18 09:40:24.116034+00
2676	12	up	200	1331	\N	t	162		2026-12-18 09:40:24.126339+00
2677	24	up	200	1347	\N	t	162		2026-12-18 09:40:24.142208+00
2678	30	up	200	1371	\N	t	162		2026-12-18 09:40:24.166636+00
2679	18	up	200	1421	\N	t	162		2026-12-18 09:40:24.216425+00
2680	44	up	200	1368	\N	t	162		2026-12-18 09:40:24.356765+00
2681	32	up	200	1626	\N	t	162		2026-12-18 09:40:24.421909+00
2682	7	up	200	1463	\N	t	162		2026-12-18 09:40:24.585626+00
2683	29	up	200	1533	\N	t	162		2026-12-18 09:40:24.657278+00
2690	69	up	200	131	\N	t	162		2026-12-18 09:40:27.924623+00
2691	75	up	200	141	\N	t	162		2026-12-18 09:40:27.935075+00
2694	76	up	200	148	\N	t	162		2026-12-18 09:40:27.941097+00
2700	35	up	200	1138	\N	t	162		2026-12-18 09:40:28.930647+00
2707	61	up	200	1355	\N	t	162		2026-12-18 09:40:34.144598+00
2708	42	up	200	1745	\N	t	162		2026-12-18 09:40:34.535134+00
2709	28	up	200	2128	\N	t	162		2026-12-18 09:40:34.917321+00
2710	22	up	200	2520	\N	t	162		2026-12-18 09:40:35.309367+00
2711	6	up	200	3283	\N	t	162		2026-12-18 09:40:36.072837+00
2712	59	up	200	3331	\N	t	162		2026-12-18 09:40:36.120528+00
2713	102	up	200	3371	\N	t	162		2026-12-18 09:40:36.160875+00
2714	25	up	200	3508	\N	t	162		2026-12-18 09:40:36.297714+00
2715	3	up	200	1417	\N	t	162		2026-12-18 09:40:39.204909+00
2716	2	up	200	1436	\N	t	162		2026-12-18 09:40:39.2242+00
2717	1	up	200	2158	\N	t	162		2026-12-18 09:40:39.946704+00
2718	80	up	200	125	\N	t	162		2026-12-18 09:40:47.915221+00
2930	5	up	200	1861	\N	t	162		2026-12-18 09:42:44.640256+00
2937	6	up	200	3693	\N	t	162		2026-12-18 09:42:46.47316+00
2938	25	up	200	3749	\N	t	162		2026-12-18 09:42:46.528212+00
2939	59	up	200	3817	\N	t	162		2026-12-18 09:42:46.597081+00
2942	3	up	200	1451	\N	t	162		2026-12-18 09:42:59.225682+00
2943	1	up	200	1640	\N	t	162		2026-12-18 09:42:59.414711+00
3016	53	up	200	118	\N	t	162		2026-12-18 09:43:39.454372+00
3065	82	up	200	140	\N	t	162		2026-12-18 09:44:37.901695+00
3071	105	up	200	179	\N	t	162		2026-12-18 09:44:37.941297+00
3073	10	up	200	197	\N	t	162		2026-12-18 09:44:37.958529+00
3181	90	up	200	151	\N	t	162		2026-12-18 09:45:38.272567+00
3208	77	up	200	124	\N	t	162		2026-12-18 09:45:48.245453+00
3213	89	up	200	205	\N	t	162		2026-12-18 09:45:48.326095+00
3221	16	up	200	148	\N	t	162		2026-12-18 09:45:48.472905+00
3222	85	up	200	143	\N	t	162		2026-12-18 09:45:48.482639+00
3224	72	up	200	143	\N	t	162		2026-12-18 09:45:48.489501+00
3225	53	up	200	125	\N	t	162		2026-12-18 09:45:48.498044+00
3231	67	up	200	118	\N	t	162		2026-12-18 09:45:48.622177+00
3232	34	up	200	206	\N	t	162		2026-12-18 09:45:48.683194+00
3233	62	up	200	110	\N	t	162		2026-12-18 09:45:48.689074+00
3234	40	up	200	198	\N	t	162		2026-12-18 09:45:48.698627+00
3235	83	up	200	141	\N	t	162		2026-12-18 09:45:48.766737+00
3236	68	up	200	111	\N	t	162		2026-12-18 09:45:48.804028+00
3237	91	up	200	119	\N	t	162		2026-12-18 09:45:48.821554+00
3238	47	up	200	172	\N	t	162		2026-12-18 09:45:48.859143+00
3239	84	up	200	114	\N	t	162		2026-12-18 09:45:48.885196+00
3240	11	up	200	1225	\N	t	162		2026-12-18 09:45:49.346496+00
3241	13	up	200	1245	\N	t	162		2026-12-18 09:45:49.366155+00
3242	12	up	200	1290	\N	t	162		2026-12-18 09:45:49.411086+00
3243	7	up	200	1316	\N	t	162		2026-12-18 09:45:49.436894+00
3244	30	up	200	1446	\N	t	162		2026-12-18 09:45:49.567082+00
3245	24	up	200	1326	\N	t	162		2026-12-18 09:45:49.591058+00
3246	20	up	200	1147	\N	t	162		2026-12-18 09:45:49.632969+00
3247	18	up	200	1526	\N	t	162		2026-12-18 09:45:49.647311+00
3248	52	up	200	1192	\N	t	162		2026-12-18 09:45:49.685957+00
3249	58	up	200	1192	\N	t	162		2026-12-18 09:45:49.714173+00
3250	29	up	200	1607	\N	t	162		2026-12-18 09:45:49.728144+00
3251	46	up	200	1275	\N	t	162		2026-12-18 09:45:49.780951+00
3252	32	up	200	1720	\N	t	162		2026-12-18 09:45:49.841222+00
3253	44	up	200	1521	\N	t	162		2026-12-18 09:45:49.86103+00
2660	66	up	200	155	\N	t	162		2026-12-18 09:40:23.512628+00
2661	89	up	200	144	\N	t	162		2026-12-18 09:40:23.531474+00
2665	62	up	200	135	\N	t	162		2026-12-18 09:40:23.658582+00
2666	65	up	200	148	\N	t	162		2026-12-18 09:40:23.692977+00
2669	54	up	200	141	\N	t	162		2026-12-18 09:40:23.809599+00
2670	93	up	200	127	\N	t	162		2026-12-18 09:40:23.831322+00
2684	20	up	200	1426	\N	t	162		2026-12-18 09:40:24.658707+00
2685	58	up	200	1408	\N	t	162		2026-12-18 09:40:24.658728+00
2686	51	up	200	1237	\N	t	162		2026-12-18 09:40:24.79343+00
2687	99	up	200	2528	\N	t	162		2026-12-18 09:40:25.32348+00
2688	57	up	200	2938	\N	t	162		2026-12-18 09:40:25.733464+00
2689	68	up	200	131	\N	t	162		2026-12-18 09:40:27.924541+00
2692	72	up	200	133	\N	t	162		2026-12-18 09:40:27.92582+00
2693	92	up	200	131	\N	t	162		2026-12-18 09:40:27.924715+00
2695	101	up	200	147	\N	t	162		2026-12-18 09:40:27.941089+00
2696	77	up	200	142	\N	t	162		2026-12-18 09:40:27.935753+00
2697	64	up	200	142	\N	t	162		2026-12-18 09:40:27.935738+00
2698	26	up	200	1122	\N	t	162		2026-12-18 09:40:28.914782+00
2699	39	up	200	1137	\N	t	162		2026-12-18 09:40:28.930471+00
2701	41	up	200	1138	\N	t	162		2026-12-18 09:40:28.931218+00
2702	38	up	200	1182	\N	t	162		2026-12-18 09:40:28.975852+00
2703	36	up	200	1160	\N	t	162		2026-12-18 09:40:33.949354+00
2704	70	up	200	1184	\N	t	162		2026-12-18 09:40:33.973602+00
2705	5	up	200	1220	\N	t	162		2026-12-18 09:40:34.009902+00
2706	43	up	200	1348	\N	t	162		2026-12-18 09:40:34.137654+00
2719	3	up	200	394	\N	t	162		2026-12-18 09:40:58.191893+00
2720	2	up	200	424	\N	t	162		2026-12-18 09:40:58.220908+00
2721	1	up	200	647	\N	t	162		2026-12-18 09:40:58.44462+00
2722	103	up	200	118	\N	t	162		2026-12-18 09:41:17.899816+00
2723	3	up	200	2425	\N	t	162		2026-12-18 09:41:20.206632+00
2724	2	up	200	2450	\N	t	162		2026-12-18 09:41:20.231653+00
2725	1	up	200	2694	\N	t	162		2026-12-18 09:41:20.476314+00
2726	19	up	200	119	\N	t	162		2026-12-18 09:41:22.9002+00
2727	4	up	200	123	\N	t	162		2026-12-18 09:41:22.904906+00
2728	55	up	200	123	\N	t	162		2026-12-18 09:41:22.904994+00
2729	88	up	200	139	\N	t	162		2026-12-18 09:41:22.922187+00
2730	98	up	200	140	\N	t	162		2026-12-18 09:41:22.923124+00
2731	100	up	200	145	\N	t	162		2026-12-18 09:41:22.928099+00
2732	97	up	200	147	\N	t	162		2026-12-18 09:41:22.928253+00
2733	50	up	200	149	\N	t	162		2026-12-18 09:41:22.930911+00
2734	86	up	200	151	\N	t	162		2026-12-18 09:41:22.933724+00
2735	17	up	200	158	\N	t	162		2026-12-18 09:41:22.939433+00
2736	45	up	200	147	\N	t	162		2026-12-18 09:41:22.929535+00
2738	90	up	200	162	\N	t	162		2026-12-18 09:41:22.943309+00
2737	8	up	200	149	\N	t	162		2026-12-18 09:41:22.931571+00
2739	82	up	200	152	\N	t	162		2026-12-18 09:41:22.933725+00
2740	105	up	200	175	\N	t	162		2026-12-18 09:41:22.956878+00
2741	10	up	200	197	\N	t	162		2026-12-18 09:41:22.978773+00
2742	62	up	200	159	\N	t	162		2026-12-18 09:41:27.943295+00
2743	67	up	200	163	\N	t	162		2026-12-18 09:41:27.948224+00
2744	74	up	200	167	\N	t	162		2026-12-18 09:41:27.952822+00
2745	94	up	200	170	\N	t	162		2026-12-18 09:41:27.954519+00
2746	54	up	200	178	\N	t	162		2026-12-18 09:41:27.962965+00
2747	49	up	200	178	\N	t	162		2026-12-18 09:41:27.963045+00
2748	63	up	200	190	\N	t	162		2026-12-18 09:41:27.97456+00
2749	65	up	200	179	\N	t	162		2026-12-18 09:41:27.96407+00
2750	83	up	200	180	\N	t	162		2026-12-18 09:41:27.965529+00
2751	71	up	200	194	\N	t	162		2026-12-18 09:41:27.98015+00
2752	89	up	200	206	\N	t	162		2026-12-18 09:41:27.991561+00
2753	47	up	200	212	\N	t	162		2026-12-18 09:41:27.997315+00
2754	56	up	200	214	\N	t	162		2026-12-18 09:41:27.998742+00
2755	40	up	200	249	\N	t	162		2026-12-18 09:41:28.034033+00
2756	27	up	200	135	\N	t	162		2026-12-18 09:41:28.091777+00
2757	93	up	200	148	\N	t	162		2026-12-18 09:41:28.101329+00
2758	66	up	200	143	\N	t	162		2026-12-18 09:41:28.10123+00
2759	37	up	200	138	\N	t	162		2026-12-18 09:41:28.118572+00
2760	85	up	200	148	\N	t	162		2026-12-18 09:41:28.118571+00
2761	91	up	200	161	\N	t	162		2026-12-18 09:41:28.131764+00
2762	15	up	200	131	\N	t	162		2026-12-18 09:41:28.132897+00
2763	14	up	200	146	\N	t	162		2026-12-18 09:41:28.138093+00
2764	9	up	200	111	\N	t	162		2026-12-18 09:41:28.20683+00
2765	53	up	200	113	\N	t	162		2026-12-18 09:41:28.217544+00
2766	31	up	200	102	\N	t	162		2026-12-18 09:41:28.226274+00
2767	87	up	200	131	\N	t	162		2026-12-18 09:41:28.254535+00
2768	73	up	200	118	\N	t	162		2026-12-18 09:41:28.259936+00
2769	95	up	200	123	\N	t	162		2026-12-18 09:41:28.260159+00
2770	104	up	200	126	\N	t	162		2026-12-18 09:41:28.262086+00
2771	78	up	200	121	\N	t	162		2026-12-18 09:41:28.343625+00
2773	21	up	200	169	\N	t	162		2026-12-18 09:41:28.399345+00
2775	34	up	200	204	\N	t	162		2026-12-18 09:41:28.414304+00
2776	81	up	200	129	\N	t	162		2026-12-18 09:41:28.477172+00
2777	23	up	200	133	\N	t	162		2026-12-18 09:41:28.537196+00
2778	48	up	200	176	\N	t	162		2026-12-18 09:41:28.59343+00
2779	60	up	200	201	\N	t	162		2026-12-18 09:41:28.605824+00
2780	33	up	200	82	\N	t	162		2026-12-18 09:41:28.622681+00
2781	79	up	200	123	\N	t	162		2026-12-18 09:41:28.732192+00
2782	84	up	200	350	\N	t	162		2026-12-18 09:41:28.830476+00
2783	11	up	200	1375	\N	t	162		2026-12-18 09:41:29.161309+00
2792	30	up	200	1431	\N	t	162		2026-12-18 09:41:29.439172+00
2793	20	up	200	1473	\N	t	162		2026-12-18 09:41:29.510275+00
2794	13	up	200	1335	\N	t	162		2026-12-18 09:41:29.622461+00
2795	29	up	200	1698	\N	t	162		2026-12-18 09:41:29.69401+00
2802	64	up	200	138	\N	t	162		2026-12-18 09:41:32.923499+00
2803	101	up	200	143	\N	t	162		2026-12-18 09:41:32.928669+00
2805	75	up	200	150	\N	t	162		2026-12-18 09:41:32.935602+00
2806	77	up	200	153	\N	t	162		2026-12-18 09:41:32.93834+00
2808	92	up	200	158	\N	t	162		2026-12-18 09:41:32.942383+00
2809	41	up	200	1159	\N	t	162		2026-12-18 09:41:33.943821+00
2810	26	up	200	1172	\N	t	162		2026-12-18 09:41:33.956737+00
2811	38	up	200	1205	\N	t	162		2026-12-18 09:41:33.990526+00
2812	35	up	200	1222	\N	t	162		2026-12-18 09:41:34.006617+00
2813	39	up	200	1250	\N	t	162		2026-12-18 09:41:34.034947+00
2814	70	up	200	1122	\N	t	162		2026-12-18 09:41:38.906334+00
2931	61	up	200	1867	\N	t	162		2026-12-18 09:42:44.646964+00
3018	104	up	200	110	\N	t	162		2026-12-18 09:43:39.454551+00
3068	98	up	200	147	\N	t	162		2026-12-18 09:44:37.909017+00
3182	4	up	200	151	\N	t	162		2026-12-18 09:45:38.272278+00
3212	65	up	200	190	\N	t	162		2026-12-18 09:45:48.310971+00
3277	2	up	200	1437	\N	t	162		2026-12-18 09:46:19.565194+00
3278	3	up	200	1706	\N	t	162		2026-12-18 09:46:19.834293+00
3279	1	up	200	2730	\N	t	162		2026-12-18 09:46:20.858796+00
3280	103	up	200	97	\N	t	162		2026-12-18 09:46:38.214944+00
3281	3	up	200	1607	\N	t	162		2026-12-18 09:46:39.725466+00
3282	2	up	200	1631	\N	t	162		2026-12-18 09:46:39.749312+00
3283	1	up	200	1889	\N	t	162		2026-12-18 09:46:40.007131+00
3284	100	up	200	112	\N	t	162		2026-12-18 09:46:43.239645+00
3285	50	up	200	146	\N	t	162		2026-12-18 09:46:43.27457+00
3287	55	up	200	150	\N	t	162		2026-12-18 09:46:43.278337+00
3290	45	up	200	156	\N	t	162		2026-12-18 09:46:43.284687+00
3294	88	up	200	167	\N	t	162		2026-12-18 09:46:43.295151+00
3298	10	up	200	204	\N	t	162		2026-12-18 09:46:43.333566+00
3310	95	up	200	163	\N	t	162		2026-12-18 09:46:48.294255+00
3331	20	up	200	151	\N	t	162		2026-12-18 09:46:53.436482+00
3332	84	up	200	172	\N	t	162		2026-12-18 09:46:53.465906+00
3333	91	up	200	150	\N	t	162		2026-12-18 09:46:53.484639+00
3334	79	up	200	159	\N	t	162		2026-12-18 09:46:53.490973+00
3335	16	up	200	166	\N	t	162		2026-12-18 09:46:53.498565+00
3336	76	up	200	127	\N	t	162		2026-12-18 09:46:53.521891+00
3339	49	up	200	98	\N	t	162		2026-12-18 09:46:53.599726+00
3340	101	up	200	138	\N	t	162		2026-12-18 09:46:53.625862+00
3341	34	up	200	196	\N	t	162		2026-12-18 09:46:53.640105+00
3348	67	up	200	138	\N	t	162		2026-12-18 09:46:53.791061+00
3349	53	up	200	107	\N	t	162		2026-12-18 09:46:53.850101+00
3350	99	up	200	96	\N	t	162		2026-12-18 09:46:53.864454+00
3351	33	up	200	88	\N	t	162		2026-12-18 09:46:53.875018+00
3352	12	up	200	1192	\N	t	162		2026-12-18 09:46:54.319768+00
3353	11	up	200	1223	\N	t	162		2026-12-18 09:46:54.350544+00
3354	46	up	200	1268	\N	t	162		2026-12-18 09:46:54.391854+00
3356	51	up	200	1440	\N	t	162		2026-12-18 09:46:54.567833+00
3358	58	up	200	1287	\N	t	162		2026-12-18 09:46:54.602883+00
3375	5	up	200	132	\N	t	162		2026-12-18 09:47:03.257952+00
3405	88	up	200	138	\N	t	162		2026-12-18 09:47:48.249868+00
3436	67	up	200	168	\N	t	162		2026-12-18 09:47:58.283374+00
3438	77	up	200	177	\N	t	162		2026-12-18 09:47:58.291391+00
3440	64	up	200	204	\N	t	162		2026-12-18 09:47:58.319519+00
3441	40	up	200	227	\N	t	162		2026-12-18 09:47:58.341391+00
3442	34	up	200	239	\N	t	162		2026-12-18 09:47:58.353463+00
3444	33	up	200	107	\N	t	162		2026-12-18 09:47:58.361801+00
3445	53	up	200	120	\N	t	162		2026-12-18 09:47:58.36994+00
3475	32	up	200	1411	\N	t	162		2026-12-18 09:47:59.768418+00
2772	16	up	200	141	\N	t	162		2026-12-18 09:41:28.399444+00
2774	96	up	200	136	\N	t	162		2026-12-18 09:41:28.399457+00
2784	52	up	200	1384	\N	t	162		2026-12-18 09:41:29.169059+00
2785	58	up	200	1423	\N	t	162		2026-12-18 09:41:29.208044+00
2786	7	up	200	1430	\N	t	162		2026-12-18 09:41:29.215868+00
2787	46	up	200	1501	\N	t	162		2026-12-18 09:41:29.286199+00
2788	24	up	200	1360	\N	t	162		2026-12-18 09:41:29.307622+00
2789	18	up	200	1526	\N	t	162		2026-12-18 09:41:29.310828+00
2790	12	up	200	1325	\N	t	162		2026-12-18 09:41:29.324054+00
2791	51	up	200	1334	\N	t	162		2026-12-18 09:41:29.438019+00
2796	32	up	200	1693	\N	t	162		2026-12-18 09:41:29.69887+00
2797	44	up	200	1454	\N	t	162		2026-12-18 09:41:29.873211+00
2798	99	up	200	2609	\N	t	162		2026-12-18 09:41:30.874194+00
2799	57	up	200	2832	\N	t	162		2026-12-18 09:41:31.429138+00
2800	76	up	200	131	\N	t	162		2026-12-18 09:41:32.915783+00
2801	69	up	200	136	\N	t	162		2026-12-18 09:41:32.921363+00
2804	68	up	200	143	\N	t	162		2026-12-18 09:41:32.928624+00
2807	72	up	200	145	\N	t	162		2026-12-18 09:41:32.930308+00
2815	5	up	200	1131	\N	t	162		2026-12-18 09:41:38.915447+00
2816	36	up	200	1212	\N	t	162		2026-12-18 09:41:38.996337+00
2817	3	up	200	1409	\N	t	162		2026-12-18 09:41:39.193563+00
2818	2	up	200	1417	\N	t	162		2026-12-18 09:41:39.201287+00
2819	61	up	200	1463	\N	t	162		2026-12-18 09:41:39.247792+00
2820	43	up	200	1584	\N	t	162		2026-12-18 09:41:39.368108+00
2821	1	up	200	1666	\N	t	162		2026-12-18 09:41:39.451361+00
2822	42	up	200	1748	\N	t	162		2026-12-18 09:41:39.531124+00
2823	28	up	200	2200	\N	t	162		2026-12-18 09:41:39.984142+00
2824	22	up	200	2651	\N	t	162		2026-12-18 09:41:40.435148+00
2825	6	up	200	3237	\N	t	162		2026-12-18 09:41:41.022312+00
2826	59	up	200	3279	\N	t	162		2026-12-18 09:41:41.062422+00
2827	102	up	200	3419	\N	t	162		2026-12-18 09:41:41.204056+00
2828	25	up	200	3479	\N	t	162		2026-12-18 09:41:41.263983+00
2829	80	up	200	93	\N	t	162		2026-12-18 09:41:52.872429+00
2944	2	up	200	1421	\N	t	162		2026-12-18 09:43:19.198495+00
2945	3	up	200	1437	\N	t	162		2026-12-18 09:43:19.214902+00
2946	1	up	200	1624	\N	t	162		2026-12-18 09:43:19.401685+00
2947	103	up	200	137	\N	t	162		2026-12-18 09:43:27.914958+00
2948	19	up	200	113	\N	t	162		2026-12-18 09:43:32.88939+00
2949	45	up	200	131	\N	t	162		2026-12-18 09:43:32.9076+00
2950	100	up	200	138	\N	t	162		2026-12-18 09:43:32.913676+00
2952	55	up	200	142	\N	t	162		2026-12-18 09:43:32.919998+00
2954	97	up	200	153	\N	t	162		2026-12-18 09:43:32.92879+00
2965	15	up	200	154	\N	t	162		2026-12-18 09:43:37.937056+00
2967	63	up	200	173	\N	t	162		2026-12-18 09:43:37.958275+00
2976	48	up	200	168	\N	t	162		2026-12-18 09:43:38.156337+00
2977	33	up	200	92	\N	t	162		2026-12-18 09:43:38.253094+00
2978	62	up	200	102	\N	t	162		2026-12-18 09:43:38.360199+00
2979	23	up	200	110	\N	t	162		2026-12-18 09:43:38.480347+00
2980	47	up	200	144	\N	t	162		2026-12-18 09:43:38.634459+00
2981	34	up	200	182	\N	t	162		2026-12-18 09:43:38.825788+00
2982	13	up	200	1235	\N	t	162		2026-12-18 09:43:39.017766+00
2983	11	up	200	1291	\N	t	162		2026-12-18 09:43:39.073438+00
2984	20	up	200	1305	\N	t	162		2026-12-18 09:43:39.089357+00
2985	12	up	200	1313	\N	t	162		2026-12-18 09:43:39.096897+00
2986	7	up	200	1318	\N	t	162		2026-12-18 09:43:39.101129+00
2987	30	up	200	1327	\N	t	162		2026-12-18 09:43:39.109659+00
2988	71	up	200	118	\N	t	162		2026-12-18 09:43:39.149319+00
2989	18	up	200	1373	\N	t	162		2026-12-18 09:43:39.156903+00
2990	67	up	200	104	\N	t	162		2026-12-18 09:43:39.180755+00
2991	31	up	200	106	\N	t	162		2026-12-18 09:43:39.198705+00
2992	2	up	200	1431	\N	t	162		2026-12-18 09:43:39.214241+00
2993	93	up	200	114	\N	t	162		2026-12-18 09:43:39.219554+00
3002	46	up	200	1237	\N	t	162		2026-12-18 09:43:39.331233+00
3004	74	up	200	118	\N	t	162		2026-12-18 09:43:39.341738+00
3005	40	up	200	1391	\N	t	162		2026-12-18 09:43:39.346833+00
3006	29	up	200	1568	\N	t	162		2026-12-18 09:43:39.351775+00
3008	1	up	200	1584	\N	t	162		2026-12-18 09:43:39.367527+00
3009	94	up	200	91	\N	t	162		2026-12-18 09:43:39.390629+00
3010	89	up	200	105	\N	t	162		2026-12-18 09:43:39.400069+00
3013	32	up	200	1639	\N	t	162		2026-12-18 09:43:39.423335+00
3015	51	up	200	1295	\N	t	162		2026-12-18 09:43:39.453628+00
3019	73	up	200	121	\N	t	162		2026-12-18 09:43:39.466871+00
3021	58	up	200	1116	\N	t	162		2026-12-18 09:43:39.946193+00
3022	52	up	200	1113	\N	t	162		2026-12-18 09:43:40.213424+00
3023	99	up	200	2470	\N	t	162		2026-12-18 09:43:40.463488+00
3529	31	up	200	147	\N	t	162		2026-12-18 09:48:58.250936+00
3530	74	up	200	150	\N	t	162		2026-12-18 09:48:58.254563+00
3531	73	up	200	142	\N	t	162		2026-12-18 09:48:58.246168+00
3535	48	up	200	200	\N	t	162		2026-12-18 09:48:58.304004+00
3544	20	up	200	127	\N	t	162		2026-12-18 09:49:03.231966+00
3545	72	up	200	146	\N	t	162		2026-12-18 09:49:03.250854+00
3550	64	up	200	160	\N	t	162		2026-12-18 09:49:03.265852+00
3556	40	up	200	248	\N	t	162		2026-12-18 09:49:03.353573+00
3579	12	up	200	1290	\N	t	162		2026-12-18 09:49:04.395365+00
3580	7	up	200	1297	\N	t	162		2026-12-18 09:49:04.402461+00
3581	51	up	200	1159	\N	t	162		2026-12-18 09:49:04.438596+00
3582	58	up	200	1207	\N	t	162		2026-12-18 09:49:04.468891+00
3583	13	up	200	1285	\N	t	162		2026-12-18 09:49:04.52481+00
3589	32	up	200	1578	\N	t	162		2026-12-18 09:49:04.683599+00
3590	29	up	200	1725	\N	t	162		2026-12-18 09:49:04.830284+00
3591	57	up	200	2753	\N	t	162		2026-12-18 09:49:06.178553+00
3592	26	up	200	1068	\N	t	162		2026-12-18 09:49:09.17082+00
3593	39	up	200	1141	\N	t	162		2026-12-18 09:49:09.244019+00
3610	3	up	200	1422	\N	t	162		2026-12-18 09:49:19.524417+00
3611	1	up	200	1643	\N	t	162		2026-12-18 09:49:19.745807+00
3612	80	up	200	105	\N	t	162		2026-12-18 09:49:23.206761+00
3617	100	up	200	151	\N	t	162		2026-12-18 09:49:58.248882+00
3618	90	up	200	168	\N	t	162		2026-12-18 09:49:58.266148+00
3622	45	up	200	180	\N	t	162		2026-12-18 09:49:58.278034+00
3625	86	up	200	186	\N	t	162		2026-12-18 09:49:58.284557+00
3630	10	up	200	237	\N	t	162		2026-12-18 09:49:58.335139+00
3631	97	up	200	1151	\N	t	162		2026-12-18 09:49:59.249219+00
3637	27	up	200	148	\N	t	162		2026-12-18 09:50:03.257264+00
3638	78	up	200	155	\N	t	162		2026-12-18 09:50:03.264406+00
3640	71	up	200	159	\N	t	162		2026-12-18 09:50:03.268087+00
3641	94	up	200	161	\N	t	162		2026-12-18 09:50:03.271259+00
3643	73	up	200	165	\N	t	162		2026-12-18 09:50:03.275121+00
3646	95	up	200	171	\N	t	162		2026-12-18 09:50:03.281427+00
3650	21	up	200	197	\N	t	162		2026-12-18 09:50:03.306371+00
3651	60	up	200	214	\N	t	162		2026-12-18 09:50:03.324591+00
3653	48	up	200	2214	\N	t	162		2026-12-18 09:50:05.323509+00
3656	49	up	200	137	\N	t	162		2026-12-18 09:50:08.230395+00
3658	37	up	200	155	\N	t	162		2026-12-18 09:50:08.248263+00
3661	66	up	200	167	\N	t	162		2026-12-18 09:50:08.260594+00
3662	83	up	200	176	\N	t	162		2026-12-18 09:50:08.269506+00
3669	47	up	200	214	\N	t	162		2026-12-18 09:50:08.307476+00
3670	64	up	200	111	\N	t	162		2026-12-18 09:50:08.347118+00
3671	23	up	200	123	\N	t	162		2026-12-18 09:50:08.358353+00
3672	33	up	200	97	\N	t	162		2026-12-18 09:50:08.36523+00
3673	67	up	200	129	\N	t	162		2026-12-18 09:50:08.399229+00
3674	53	up	200	102	\N	t	162		2026-12-18 09:50:08.402992+00
3677	20	up	200	100	\N	t	162		2026-12-18 09:50:08.413129+00
3678	68	up	200	330	\N	t	162		2026-12-18 09:50:08.641941+00
3679	87	up	200	288	\N	t	162		2026-12-18 09:50:08.64977+00
3680	69	up	200	329	\N	t	162		2026-12-18 09:50:08.7319+00
3681	89	up	200	330	\N	t	162		2026-12-18 09:50:08.740438+00
3690	58	up	200	1154	\N	t	162		2026-12-18 09:50:09.408973+00
3691	13	up	200	1338	\N	t	162		2026-12-18 09:50:09.431414+00
3692	18	up	200	1373	\N	t	162		2026-12-18 09:50:09.467358+00
3693	11	up	200	1174	\N	t	162		2026-12-18 09:50:09.486968+00
3694	52	up	200	1256	\N	t	162		2026-12-18 09:50:09.514256+00
3695	46	up	200	1256	\N	t	162		2026-12-18 09:50:09.520502+00
3696	44	up	200	1308	\N	t	162		2026-12-18 09:50:09.533933+00
3697	30	up	200	1275	\N	t	162		2026-12-18 09:50:09.588263+00
3698	12	up	200	1282	\N	t	162		2026-12-18 09:50:09.633023+00
3699	32	up	200	1522	\N	t	162		2026-12-18 09:50:09.834106+00
3700	24	up	200	1421	\N	t	162		2026-12-18 09:50:09.83666+00
3705	35	up	200	1143	\N	t	162		2026-12-18 09:50:14.237573+00
3706	38	up	200	1190	\N	t	162		2026-12-18 09:50:14.284543+00
3707	39	up	200	1209	\N	t	162		2026-12-18 09:50:14.303406+00
3708	5	up	200	113	\N	t	162		2026-12-18 09:50:18.208911+00
3709	36	up	200	134	\N	t	162		2026-12-18 09:50:18.228891+00
3710	2	up	200	437	\N	t	162		2026-12-18 09:50:18.533002+00
3711	3	up	200	462	\N	t	162		2026-12-18 09:50:18.557278+00
3712	1	up	200	629	\N	t	162		2026-12-18 09:50:18.724214+00
3713	70	up	200	1190	\N	t	162		2026-12-18 09:50:19.285692+00
3714	43	up	200	1314	\N	t	162		2026-12-18 09:50:19.410122+00
3715	61	up	200	1436	\N	t	162		2026-12-18 09:50:19.531661+00
3716	42	up	200	1680	\N	t	162		2026-12-18 09:50:19.77475+00
3717	28	up	200	2220	\N	t	162		2026-12-18 09:50:20.316147+00
3533	15	up	200	154	\N	t	162		2026-12-18 09:48:58.258421+00
3532	104	up	200	142	\N	t	162		2026-12-18 09:48:58.2461+00
3534	81	up	200	157	\N	t	162		2026-12-18 09:48:58.261189+00
3536	56	up	200	200	\N	t	162		2026-12-18 09:48:58.303995+00
3537	21	up	200	211	\N	t	162		2026-12-18 09:48:58.315528+00
3538	60	up	200	225	\N	t	162		2026-12-18 09:48:58.329158+00
3539	96	up	200	110	\N	t	162		2026-12-18 09:48:58.335059+00
3540	3	up	200	373	\N	t	162		2026-12-18 09:48:58.47722+00
3541	2	up	200	412	\N	t	162		2026-12-18 09:48:58.515971+00
3542	1	up	200	752	\N	t	162		2026-12-18 09:48:58.855584+00
3543	92	up	200	123	\N	t	162		2026-12-18 09:49:03.228687+00
3546	66	up	200	146	\N	t	162		2026-12-18 09:49:03.25097+00
3547	63	up	200	153	\N	t	162		2026-12-18 09:49:03.258032+00
3548	85	up	200	146	\N	t	162		2026-12-18 09:49:03.251089+00
3549	54	up	200	161	\N	t	162		2026-12-18 09:49:03.26641+00
3551	23	up	200	163	\N	t	162		2026-12-18 09:49:03.268787+00
3552	14	up	200	170	\N	t	162		2026-12-18 09:49:03.275171+00
3553	84	up	200	161	\N	t	162		2026-12-18 09:49:03.266733+00
3554	16	up	200	182	\N	t	162		2026-12-18 09:49:03.288013+00
3555	34	up	200	198	\N	t	162		2026-12-18 09:49:03.303157+00
3557	75	up	200	115	\N	t	162		2026-12-18 09:49:03.353667+00
3558	77	up	200	126	\N	t	162		2026-12-18 09:49:03.382544+00
3559	65	up	200	118	\N	t	162		2026-12-18 09:49:03.38822+00
3560	62	up	200	122	\N	t	162		2026-12-18 09:49:03.394695+00
3561	37	up	200	114	\N	t	162		2026-12-18 09:49:03.422647+00
3562	47	up	200	186	\N	t	162		2026-12-18 09:49:03.464247+00
3563	83	up	200	120	\N	t	162		2026-12-18 09:49:03.477242+00
3564	87	up	200	93	\N	t	162		2026-12-18 09:49:03.49089+00
3565	69	up	200	111	\N	t	162		2026-12-18 09:49:03.496879+00
3566	101	up	200	119	\N	t	162		2026-12-18 09:49:03.586356+00
3567	79	up	200	115	\N	t	162		2026-12-18 09:49:03.594784+00
3568	89	up	200	112	\N	t	162		2026-12-18 09:49:03.606782+00
3569	91	up	200	130	\N	t	162		2026-12-18 09:49:03.631458+00
3570	68	up	200	365	\N	t	162		2026-12-18 09:49:03.636877+00
3571	49	up	200	91	\N	t	162		2026-12-18 09:49:03.681108+00
3572	76	up	200	118	\N	t	162		2026-12-18 09:49:03.716146+00
3573	99	up	200	87	\N	t	162		2026-12-18 09:49:03.721712+00
3574	67	up	200	123	\N	t	162		2026-12-18 09:49:03.733299+00
3575	33	up	200	95	\N	t	162		2026-12-18 09:49:03.736927+00
3576	53	up	200	112	\N	t	162		2026-12-18 09:49:03.79673+00
3577	11	up	200	1172	\N	t	162		2026-12-18 09:49:04.277153+00
3578	30	up	200	1286	\N	t	162		2026-12-18 09:49:04.390916+00
3584	18	up	200	1234	\N	t	162		2026-12-18 09:49:04.525648+00
3585	52	up	200	1237	\N	t	162		2026-12-18 09:49:04.529211+00
3586	46	up	200	1224	\N	t	162		2026-12-18 09:49:04.581822+00
3587	24	up	200	1233	\N	t	162		2026-12-18 09:49:04.624986+00
3588	44	up	200	1424	\N	t	162		2026-12-18 09:49:04.678286+00
3594	35	up	200	1142	\N	t	162		2026-12-18 09:49:09.244372+00
3595	41	up	200	1147	\N	t	162		2026-12-18 09:49:09.249473+00
3596	38	up	200	1175	\N	t	162		2026-12-18 09:49:09.277744+00
3597	5	up	200	102	\N	t	162		2026-12-18 09:49:13.207663+00
3598	36	up	200	123	\N	t	162		2026-12-18 09:49:13.228045+00
3599	70	up	200	1278	\N	t	162		2026-12-18 09:49:14.383118+00
3600	61	up	200	1441	\N	t	162		2026-12-18 09:49:14.546233+00
3601	43	up	200	1512	\N	t	162		2026-12-18 09:49:14.616702+00
3602	42	up	200	1826	\N	t	162		2026-12-18 09:49:14.931596+00
3603	28	up	200	2425	\N	t	162		2026-12-18 09:49:15.53022+00
3604	22	up	200	2491	\N	t	162		2026-12-18 09:49:15.596115+00
3605	6	up	200	3196	\N	t	162		2026-12-18 09:49:16.301616+00
3606	102	up	200	3309	\N	t	162		2026-12-18 09:49:16.413783+00
3607	59	up	200	3402	\N	t	162		2026-12-18 09:49:16.506573+00
3608	25	up	200	3504	\N	t	162		2026-12-18 09:49:16.60866+00
3609	2	up	200	1417	\N	t	162		2026-12-18 09:49:19.518744+00
3613	2	up	200	1460	\N	t	162		2026-12-18 09:49:39.564702+00
3614	3	up	200	1521	\N	t	162		2026-12-18 09:49:39.626247+00
3615	1	up	200	1657	\N	t	162		2026-12-18 09:49:39.762591+00
3616	103	up	200	97	\N	t	162		2026-12-18 09:49:53.20062+00
3619	105	up	200	168	\N	t	162		2026-12-18 09:49:58.266244+00
3620	82	up	200	178	\N	t	162		2026-12-18 09:49:58.27585+00
3621	4	up	200	168	\N	t	162		2026-12-18 09:49:58.266272+00
3623	19	up	200	168	\N	t	162		2026-12-18 09:49:58.266341+00
3624	98	up	200	187	\N	t	162		2026-12-18 09:49:58.28465+00
3626	55	up	200	180	\N	t	162		2026-12-18 09:49:58.278122+00
3628	50	up	200	192	\N	t	162		2026-12-18 09:49:58.289512+00
3627	8	up	200	187	\N	t	162		2026-12-18 09:49:58.284555+00
3629	17	up	200	190	\N	t	162		2026-12-18 09:49:58.288176+00
3632	88	up	200	1157	\N	t	162		2026-12-18 09:49:59.255593+00
3633	3	up	200	1392	\N	t	162		2026-12-18 09:49:59.490594+00
3634	2	up	200	1416	\N	t	162		2026-12-18 09:49:59.514256+00
3635	1	up	200	1611	\N	t	162		2026-12-18 09:49:59.709583+00
3636	9	up	200	145	\N	t	162		2026-12-18 09:50:03.254484+00
3639	96	up	200	155	\N	t	162		2026-12-18 09:50:03.264693+00
3642	81	up	200	163	\N	t	162		2026-12-18 09:50:03.272596+00
3644	104	up	200	157	\N	t	162		2026-12-18 09:50:03.266464+00
3645	15	up	200	171	\N	t	162		2026-12-18 09:50:03.279985+00
3647	31	up	200	166	\N	t	162		2026-12-18 09:50:03.275848+00
3648	74	up	200	167	\N	t	162		2026-12-18 09:50:03.277226+00
3649	93	up	200	171	\N	t	162		2026-12-18 09:50:03.28021+00
3652	56	up	200	215	\N	t	162		2026-12-18 09:50:03.324736+00
3654	76	up	200	128	\N	t	162		2026-12-18 09:50:08.22171+00
3655	85	up	200	137	\N	t	162		2026-12-18 09:50:08.230323+00
3657	63	up	200	137	\N	t	162		2026-12-18 09:50:08.230852+00
3659	54	up	200	160	\N	t	162		2026-12-18 09:50:08.253441+00
3660	72	up	200	167	\N	t	162		2026-12-18 09:50:08.260504+00
3663	99	up	200	179	\N	t	162		2026-12-18 09:50:08.272941+00
3664	84	up	200	167	\N	t	162		2026-12-18 09:50:08.260522+00
3665	101	up	200	169	\N	t	162		2026-12-18 09:50:08.262882+00
3666	14	up	200	179	\N	t	162		2026-12-18 09:50:08.272892+00
3667	92	up	200	185	\N	t	162		2026-12-18 09:50:08.278732+00
3668	34	up	200	213	\N	t	162		2026-12-18 09:50:08.307142+00
3675	75	up	200	116	\N	t	162		2026-12-18 09:50:08.405065+00
3676	77	up	200	128	\N	t	162		2026-12-18 09:50:08.410533+00
3682	79	up	200	336	\N	t	162		2026-12-18 09:50:08.742662+00
3683	91	up	200	106	\N	t	162		2026-12-18 09:50:08.751581+00
3684	16	up	200	346	\N	t	162		2026-12-18 09:50:08.763184+00
3685	40	up	200	164	\N	t	162		2026-12-18 09:50:08.81984+00
3686	65	up	200	97	\N	t	162		2026-12-18 09:50:08.84132+00
3687	62	up	200	111	\N	t	162		2026-12-18 09:50:08.858361+00
3688	7	up	200	1285	\N	t	162		2026-12-18 09:50:09.37801+00
3689	51	up	200	1313	\N	t	162		2026-12-18 09:50:09.406219+00
3701	29	up	200	1512	\N	t	162		2026-12-18 09:50:10.249085+00
3702	57	up	200	2680	\N	t	162		2026-12-18 09:50:11.049864+00
3703	41	up	200	1103	\N	t	162		2026-12-18 09:50:14.197853+00
3704	26	up	200	1141	\N	t	162		2026-12-18 09:50:14.23573+00
3721	25	up	200	3288	\N	t	162		2026-12-18 09:50:21.384961+00
3722	102	up	200	3350	\N	t	162		2026-12-18 09:50:21.445486+00
3723	80	up	200	119	\N	t	162		2026-12-18 09:50:28.224576+00
3727	103	up	200	89	\N	t	162		2026-12-18 09:50:58.180542+00
3728	3	up	200	1423	\N	t	162		2026-12-18 09:50:59.51517+00
3729	2	up	200	1568	\N	t	162		2026-12-18 09:50:59.660242+00
3730	1	up	200	1642	\N	t	162		2026-12-18 09:50:59.733403+00
3731	100	up	200	99	\N	t	162		2026-12-18 09:51:03.190532+00
3732	17	up	200	121	\N	t	162		2026-12-18 09:51:03.212449+00
3733	82	up	200	130	\N	t	162		2026-12-18 09:51:03.22237+00
3736	19	up	200	139	\N	t	162		2026-12-18 09:51:03.2306+00
3737	45	up	200	147	\N	t	162		2026-12-18 09:51:03.239066+00
3739	90	up	200	154	\N	t	162		2026-12-18 09:51:03.245929+00
3741	98	up	200	158	\N	t	162		2026-12-18 09:51:03.250139+00
3743	8	up	200	166	\N	t	162		2026-12-18 09:51:03.25761+00
3718	22	up	200	2390	\N	t	162		2026-12-18 09:50:20.486281+00
3719	6	up	200	3114	\N	t	162		2026-12-18 09:50:21.211051+00
3720	59	up	200	3285	\N	t	162		2026-12-18 09:50:21.381017+00
3724	3	up	200	1431	\N	t	162		2026-12-18 09:50:39.526265+00
3725	2	up	200	1502	\N	t	162		2026-12-18 09:50:39.597102+00
3726	1	up	200	1675	\N	t	162		2026-12-18 09:50:39.769516+00
3734	97	up	200	131	\N	t	162		2026-12-18 09:51:03.222948+00
3735	50	up	200	139	\N	t	162		2026-12-18 09:51:03.230424+00
3738	55	up	200	141	\N	t	162		2026-12-18 09:51:03.232669+00
3740	4	up	200	142	\N	t	162		2026-12-18 09:51:03.233431+00
3742	105	up	200	145	\N	t	162		2026-12-18 09:51:03.236308+00
3744	88	up	200	175	\N	t	162		2026-12-18 09:51:03.267225+00
3745	86	up	200	184	\N	t	162		2026-12-18 09:51:03.275766+00
3746	10	up	200	193	\N	t	162		2026-12-18 09:51:03.285369+00
3747	81	up	200	140	\N	t	162		2026-12-18 09:51:08.228555+00
3748	78	up	200	139	\N	t	162		2026-12-18 09:51:08.22831+00
3749	104	up	200	140	\N	t	162		2026-12-18 09:51:08.228663+00
3751	71	up	200	157	\N	t	162		2026-12-18 09:51:08.246345+00
3750	95	up	200	144	\N	t	162		2026-12-18 09:51:08.233063+00
3752	74	up	200	162	\N	t	162		2026-12-18 09:51:08.250841+00
3753	15	up	200	148	\N	t	162		2026-12-18 09:51:08.237212+00
3754	73	up	200	167	\N	t	162		2026-12-18 09:51:08.255816+00
3755	27	up	200	149	\N	t	162		2026-12-18 09:51:08.237853+00
3756	94	up	200	178	\N	t	162		2026-12-18 09:51:08.267007+00
3757	31	up	200	166	\N	t	162		2026-12-18 09:51:08.255039+00
3759	9	up	200	166	\N	t	162		2026-12-18 09:51:08.255266+00
3758	96	up	200	158	\N	t	162		2026-12-18 09:51:08.246414+00
3760	93	up	200	167	\N	t	162		2026-12-18 09:51:08.255816+00
3761	48	up	200	195	\N	t	162		2026-12-18 09:51:08.283165+00
3762	56	up	200	210	\N	t	162		2026-12-18 09:51:08.298325+00
3763	21	up	200	209	\N	t	162		2026-12-18 09:51:08.298335+00
3764	60	up	200	225	\N	t	162		2026-12-18 09:51:08.313732+00
3765	72	up	200	157	\N	t	162		2026-12-18 09:51:13.247427+00
3766	69	up	200	166	\N	t	162		2026-12-18 09:51:13.257592+00
3767	66	up	200	167	\N	t	162		2026-12-18 09:51:13.257733+00
3768	20	up	200	182	\N	t	162		2026-12-18 09:51:13.272868+00
3769	91	up	200	185	\N	t	162		2026-12-18 09:51:13.276111+00
3770	83	up	200	186	\N	t	162		2026-12-18 09:51:13.277089+00
3771	89	up	200	226	\N	t	162		2026-12-18 09:51:13.316841+00
3772	63	up	200	229	\N	t	162		2026-12-18 09:51:13.319665+00
3773	92	up	200	237	\N	t	162		2026-12-18 09:51:13.326923+00
3774	16	up	200	252	\N	t	162		2026-12-18 09:51:13.342532+00
3775	85	up	200	231	\N	t	162		2026-12-18 09:51:13.321289+00
3776	77	up	200	231	\N	t	162		2026-12-18 09:51:13.321436+00
3777	54	up	200	231	\N	t	162		2026-12-18 09:51:13.321381+00
3778	14	up	200	270	\N	t	162		2026-12-18 09:51:13.359822+00
3779	101	up	200	185	\N	t	162		2026-12-18 09:51:13.446222+00
3780	79	up	200	204	\N	t	162		2026-12-18 09:51:13.470528+00
3781	99	up	200	145	\N	t	162		2026-12-18 09:51:13.485421+00
3782	49	up	200	155	\N	t	162		2026-12-18 09:51:13.493748+00
3783	76	up	200	171	\N	t	162		2026-12-18 09:51:13.496032+00
3784	67	up	200	170	\N	t	162		2026-12-18 09:51:13.536146+00
3785	64	up	200	154	\N	t	162		2026-12-18 09:51:13.553772+00
3786	47	up	200	213	\N	t	162		2026-12-18 09:51:13.596423+00
3787	34	up	200	237	\N	t	162		2026-12-18 09:51:13.598835+00
3788	87	up	200	135	\N	t	162		2026-12-18 09:51:13.639776+00
3789	84	up	200	188	\N	t	162		2026-12-18 09:51:13.641156+00
3790	37	up	200	158	\N	t	162		2026-12-18 09:51:13.656818+00
3791	68	up	200	129	\N	t	162		2026-12-18 09:51:13.688133+00
3792	62	up	200	315	\N	t	162		2026-12-18 09:51:13.962577+00
3793	65	up	200	359	\N	t	162		2026-12-18 09:51:13.962476+00
3794	23	up	200	302	\N	t	162		2026-12-18 09:51:13.962576+00
3795	40	up	200	407	\N	t	162		2026-12-18 09:51:13.966775+00
3796	33	up	200	325	\N	t	162		2026-12-18 09:51:14.017495+00
3797	53	up	200	132	\N	t	162		2026-12-18 09:51:14.101509+00
3798	75	up	200	135	\N	t	162		2026-12-18 09:51:14.110012+00
3799	58	up	200	1439	\N	t	162		2026-12-18 09:51:14.52955+00
3800	30	up	200	1452	\N	t	162		2026-12-18 09:51:14.543024+00
3801	11	up	200	1464	\N	t	162		2026-12-18 09:51:14.554501+00
3802	7	up	200	1471	\N	t	162		2026-12-18 09:51:14.561055+00
3803	12	up	200	1501	\N	t	162		2026-12-18 09:51:14.592338+00
3804	13	up	200	1341	\N	t	162		2026-12-18 09:51:14.64617+00
3805	24	up	200	1314	\N	t	162		2026-12-18 09:51:14.684205+00
3806	44	up	200	1625	\N	t	162		2026-12-18 09:51:14.714552+00
3807	46	up	200	1236	\N	t	162		2026-12-18 09:51:14.727618+00
3808	52	up	200	1174	\N	t	162		2026-12-18 09:51:14.824332+00
3809	18	up	200	1345	\N	t	162		2026-12-18 09:51:14.834942+00
3810	32	up	200	1575	\N	t	162		2026-12-18 09:51:14.865655+00
3811	51	up	200	1265	\N	t	162		2026-12-18 09:51:14.865769+00
3812	29	up	200	1649	\N	t	162		2026-12-18 09:51:14.936349+00
3813	57	up	200	3200	\N	t	162		2026-12-18 09:51:16.575056+00
3814	5	up	200	124	\N	t	162		2026-12-18 09:51:19.077044+00
3815	36	up	200	135	\N	t	162		2026-12-18 09:51:19.088458+00
3816	3	up	200	403	\N	t	162		2026-12-18 09:51:19.355523+00
3817	2	up	200	415	\N	t	162		2026-12-18 09:51:19.369898+00
3818	1	up	200	845	\N	t	162		2026-12-18 09:51:19.798116+00
3819	35	up	200	1138	\N	t	162		2026-12-18 09:51:20.090519+00
3820	26	up	200	1139	\N	t	162		2026-12-18 09:51:20.092499+00
3821	38	up	200	1146	\N	t	162		2026-12-18 09:51:20.098938+00
3822	39	up	200	1153	\N	t	162		2026-12-18 09:51:20.107123+00
3823	41	up	200	1199	\N	t	162		2026-12-18 09:51:20.152344+00
3824	70	up	200	1157	\N	t	162		2026-12-18 09:51:25.113675+00
3825	61	up	200	1349	\N	t	162		2026-12-18 09:51:25.304707+00
3826	43	up	200	1502	\N	t	162		2026-12-18 09:51:25.458299+00
3827	42	up	200	1751	\N	t	162		2026-12-18 09:51:25.707737+00
3828	28	up	200	2191	\N	t	162		2026-12-18 09:51:26.14748+00
3829	22	up	200	2517	\N	t	162		2026-12-18 09:51:26.474772+00
3830	25	up	200	3279	\N	t	162		2026-12-18 09:51:27.23535+00
3831	59	up	200	3307	\N	t	162		2026-12-18 09:51:27.263645+00
3832	102	up	200	3406	\N	t	162		2026-12-18 09:51:27.362665+00
3833	6	up	200	3426	\N	t	162		2026-12-18 09:51:27.38244+00
3834	80	up	200	102	\N	t	162		2026-12-18 09:51:29.067318+00
3835	3	up	200	1446	\N	t	162		2026-12-18 09:51:40.407943+00
3836	2	up	200	1478	\N	t	162		2026-12-18 09:51:40.439286+00
3837	1	up	200	1630	\N	t	162		2026-12-18 09:51:40.591762+00
3838	103	up	200	102	\N	t	162		2026-12-18 09:51:59.058517+00
3839	3	up	200	1388	\N	t	162		2026-12-18 09:52:00.344573+00
3840	2	up	200	1507	\N	t	162		2026-12-18 09:52:00.46336+00
3841	1	up	200	1608	\N	t	162		2026-12-18 09:52:00.564289+00
3842	105	up	200	153	\N	t	162		2026-12-18 09:52:04.110114+00
3843	45	up	200	156	\N	t	162		2026-12-18 09:52:04.11306+00
3844	4	up	200	172	\N	t	162		2026-12-18 09:52:04.128904+00
3845	82	up	200	172	\N	t	162		2026-12-18 09:52:04.12903+00
3846	98	up	200	195	\N	t	162		2026-12-18 09:52:04.153167+00
3847	19	up	200	201	\N	t	162		2026-12-18 09:52:04.157725+00
3848	97	up	200	200	\N	t	162		2026-12-18 09:52:04.157841+00
3849	10	up	200	211	\N	t	162		2026-12-18 09:52:04.167797+00
3850	88	up	200	210	\N	t	162		2026-12-18 09:52:04.168034+00
3851	100	up	200	201	\N	t	162		2026-12-18 09:52:04.157951+00
3852	90	up	200	201	\N	t	162		2026-12-18 09:52:04.158013+00
3853	17	up	200	204	\N	t	162		2026-12-18 09:52:04.161151+00
3855	50	up	200	218	\N	t	162		2026-12-18 09:52:04.175099+00
3854	8	up	200	204	\N	t	162		2026-12-18 09:52:04.160516+00
3856	86	up	200	216	\N	t	162		2026-12-18 09:52:04.172734+00
3857	55	up	200	216	\N	t	162		2026-12-18 09:52:04.172729+00
3858	104	up	200	151	\N	t	162		2026-12-18 09:52:09.110561+00
3859	31	up	200	152	\N	t	162		2026-12-18 09:52:09.110561+00
3860	73	up	200	158	\N	t	162		2026-12-18 09:52:09.117384+00
3861	95	up	200	173	\N	t	162		2026-12-18 09:52:09.132048+00
3862	94	up	200	172	\N	t	162		2026-12-18 09:52:09.132159+00
3863	81	up	200	176	\N	t	162		2026-12-18 09:52:09.135396+00
3864	9	up	200	185	\N	t	162		2026-12-18 09:52:09.14312+00
3865	96	up	200	174	\N	t	162		2026-12-18 09:52:09.132167+00
3866	74	up	200	191	\N	t	162		2026-12-18 09:52:09.149926+00
3868	15	up	200	196	\N	t	162		2026-12-18 09:52:09.155046+00
3867	93	up	200	197	\N	t	162		2026-12-18 09:52:09.155185+00
3869	71	up	200	205	\N	t	162		2026-12-18 09:52:09.163578+00
3870	27	up	200	213	\N	t	162		2026-12-18 09:52:09.17105+00
3871	78	up	200	219	\N	t	162		2026-12-18 09:52:09.176993+00
3872	56	up	200	226	\N	t	162		2026-12-18 09:52:09.185196+00
3873	48	up	200	239	\N	t	162		2026-12-18 09:52:09.196047+00
3874	60	up	200	246	\N	t	162		2026-12-18 09:52:09.204207+00
3875	21	up	200	257	\N	t	162		2026-12-18 09:52:09.214934+00
3876	67	up	200	148	\N	t	162		2026-12-18 09:52:14.107444+00
3877	85	up	200	156	\N	t	162		2026-12-18 09:52:14.116226+00
3878	37	up	200	156	\N	t	162		2026-12-18 09:52:14.117546+00
3879	14	up	200	163	\N	t	162		2026-12-18 09:52:14.1242+00
3880	83	up	200	171	\N	t	162		2026-12-18 09:52:14.130856+00
3881	69	up	200	175	\N	t	162		2026-12-18 09:52:14.134513+00
3882	77	up	200	175	\N	t	162		2026-12-18 09:52:14.136542+00
3883	64	up	200	176	\N	t	162		2026-12-18 09:52:14.137189+00
3884	89	up	200	181	\N	t	162		2026-12-18 09:52:14.141355+00
3885	101	up	200	180	\N	t	162		2026-12-18 09:52:14.141523+00
3886	16	up	200	188	\N	t	162		2026-12-18 09:52:14.149924+00
3887	63	up	200	181	\N	t	162		2026-12-18 09:52:14.142248+00
3888	20	up	200	198	\N	t	162		2026-12-18 09:52:14.158853+00
3889	92	up	200	206	\N	t	162		2026-12-18 09:52:14.166266+00
3892	66	up	200	218	\N	t	162		2026-12-18 09:52:14.179534+00
3894	47	up	200	244	\N	t	162		2026-12-18 09:52:14.206064+00
3895	87	up	200	92	\N	t	162		2026-12-18 09:52:14.213512+00
3896	34	up	200	258	\N	t	162		2026-12-18 09:52:14.219088+00
3897	54	up	200	113	\N	t	162		2026-12-18 09:52:14.2262+00
3898	49	up	200	96	\N	t	162		2026-12-18 09:52:14.234369+00
3899	72	up	200	117	\N	t	162		2026-12-18 09:52:14.238069+00
3901	99	up	200	113	\N	t	162		2026-12-18 09:52:14.247584+00
3905	62	up	200	187	\N	t	162		2026-12-18 09:52:19.141264+00
3910	2	up	200	400	\N	t	162		2026-12-18 09:52:19.354111+00
3915	13	up	200	1189	\N	t	162		2026-12-18 09:52:20.142521+00
3916	52	up	200	1206	\N	t	162		2026-12-18 09:52:20.159344+00
3917	12	up	200	1214	\N	t	162		2026-12-18 09:52:20.167155+00
3918	58	up	200	1249	\N	t	162		2026-12-18 09:52:20.202846+00
3919	30	up	200	1262	\N	t	162		2026-12-18 09:52:20.21572+00
3920	46	up	200	1299	\N	t	162		2026-12-18 09:52:20.252191+00
3921	51	up	200	1349	\N	t	162		2026-12-18 09:52:20.302567+00
3922	44	up	200	1423	\N	t	162		2026-12-18 09:52:20.376364+00
3923	18	up	200	1429	\N	t	162		2026-12-18 09:52:20.382408+00
3924	29	up	200	1474	\N	t	162		2026-12-18 09:52:20.427135+00
3925	24	up	200	1316	\N	t	162		2026-12-18 09:52:20.460875+00
3926	32	up	200	1619	\N	t	162		2026-12-18 09:52:20.57274+00
3927	57	up	200	2753	\N	t	162		2026-12-18 09:52:21.898946+00
3928	5	up	200	1115	\N	t	162		2026-12-18 09:52:25.069856+00
3929	36	up	200	1141	\N	t	162		2026-12-18 09:52:25.097929+00
3930	41	up	200	2153	\N	t	162		2026-12-18 09:52:26.111341+00
3931	26	up	200	2176	\N	t	162		2026-12-18 09:52:26.132935+00
3932	39	up	200	2196	\N	t	162		2026-12-18 09:52:26.151211+00
3933	35	up	200	2201	\N	t	162		2026-12-18 09:52:26.15804+00
3890	84	up	200	206	\N	t	162		2026-12-18 09:52:14.166386+00
3891	68	up	200	219	\N	t	162		2026-12-18 09:52:14.179633+00
3893	79	up	200	220	\N	t	162		2026-12-18 09:52:14.181063+00
3900	91	up	200	118	\N	t	162		2026-12-18 09:52:14.24751+00
3902	76	up	200	119	\N	t	162		2026-12-18 09:52:14.259434+00
3903	65	up	200	150	\N	t	162		2026-12-18 09:52:19.10399+00
3904	75	up	200	187	\N	t	162		2026-12-18 09:52:19.141157+00
3906	40	up	200	242	\N	t	162		2026-12-18 09:52:19.1956+00
3907	23	up	200	119	\N	t	162		2026-12-18 09:52:19.226738+00
3908	33	up	200	83	\N	t	162		2026-12-18 09:52:19.281647+00
3909	3	up	200	397	\N	t	162		2026-12-18 09:52:19.350871+00
3911	53	up	200	131	\N	t	162		2026-12-18 09:52:19.360579+00
3912	1	up	200	695	\N	t	162		2026-12-18 09:52:19.648827+00
3913	11	up	200	1121	\N	t	162		2026-12-18 09:52:20.074254+00
3914	7	up	200	1189	\N	t	162		2026-12-18 09:52:20.142425+00
3934	38	up	200	2196	\N	t	162		2026-12-18 09:52:26.160155+00
3935	70	up	200	1169	\N	t	162		2026-12-18 09:52:30.123771+00
3936	61	up	200	1329	\N	t	162		2026-12-18 09:52:30.284743+00
3937	43	up	200	1458	\N	t	162		2026-12-18 09:52:30.412453+00
3938	28	up	200	2244	\N	t	162		2026-12-18 09:52:31.198945+00
3939	22	up	200	2458	\N	t	162		2026-12-18 09:52:31.413461+00
3940	42	up	200	2754	\N	t	162		2026-12-18 09:52:31.709075+00
3941	6	up	200	3225	\N	t	162		2026-12-18 09:52:32.180566+00
3942	102	up	200	3296	\N	t	162		2026-12-18 09:52:32.25007+00
3943	59	up	200	3344	\N	t	162		2026-12-18 09:52:32.300009+00
3944	25	up	200	4488	\N	t	162		2026-12-18 09:52:33.444271+00
3945	80	up	200	114	\N	t	162		2026-12-18 09:52:34.067797+00
3946	3	up	200	408	\N	t	162		2026-12-18 09:52:39.357646+00
3947	2	up	200	466	\N	t	162		2026-12-18 09:52:39.415889+00
3948	1	up	200	653	\N	t	162		2026-12-18 09:52:39.602998+00
3949	3	up	200	2399	\N	t	162		2026-12-18 09:53:01.352983+00
3950	2	up	200	2412	\N	t	162		2026-12-18 09:53:01.365551+00
3951	1	up	200	2671	\N	t	162		2026-12-18 09:53:01.624849+00
3952	103	up	200	95	\N	t	162		2026-12-18 09:53:04.050521+00
3953	105	up	200	166	\N	t	162		2026-12-18 09:53:09.120566+00
3954	4	up	200	172	\N	t	162		2026-12-18 09:53:09.124305+00
3955	100	up	200	169	\N	t	162		2026-12-18 09:53:09.125595+00
3956	86	up	200	181	\N	t	162		2026-12-18 09:53:09.137757+00
3957	19	up	200	174	\N	t	162		2026-12-18 09:53:09.144036+00
3958	82	up	200	191	\N	t	162		2026-12-18 09:53:09.146916+00
3959	45	up	200	194	\N	t	162		2026-12-18 09:53:09.149939+00
3960	90	up	200	181	\N	t	162		2026-12-18 09:53:09.150645+00
3961	98	up	200	195	\N	t	162		2026-12-18 09:53:09.151945+00
3962	50	up	200	186	\N	t	162		2026-12-18 09:53:09.155012+00
3963	17	up	200	210	\N	t	162		2026-12-18 09:53:09.165741+00
3964	97	up	200	210	\N	t	162		2026-12-18 09:53:09.166289+00
3965	88	up	200	212	\N	t	162		2026-12-18 09:53:09.165157+00
3966	55	up	200	237	\N	t	162		2026-12-18 09:53:09.19233+00
3967	10	up	200	251	\N	t	162		2026-12-18 09:53:09.207587+00
3968	8	up	200	240	\N	t	162		2026-12-18 09:53:09.192422+00
3969	27	up	200	119	\N	t	162		2026-12-18 09:53:14.065683+00
3970	94	up	200	126	\N	t	162		2026-12-18 09:53:14.072728+00
3971	73	up	200	132	\N	t	162		2026-12-18 09:53:14.079573+00
3972	74	up	200	141	\N	t	162		2026-12-18 09:53:14.087534+00
3973	93	up	200	145	\N	t	162		2026-12-18 09:53:14.092043+00
3974	95	up	200	145	\N	t	162		2026-12-18 09:53:14.092325+00
3975	81	up	200	152	\N	t	162		2026-12-18 09:53:14.098529+00
3976	96	up	200	145	\N	t	162		2026-12-18 09:53:14.092486+00
3977	31	up	200	156	\N	t	162		2026-12-18 09:53:14.103393+00
3978	9	up	200	166	\N	t	162		2026-12-18 09:53:14.113163+00
3979	71	up	200	166	\N	t	162		2026-12-18 09:53:14.113176+00
3981	15	up	200	176	\N	t	162		2026-12-18 09:53:14.123204+00
3980	104	up	200	168	\N	t	162		2026-12-18 09:53:14.115123+00
3982	78	up	200	168	\N	t	162		2026-12-18 09:53:14.11521+00
3983	60	up	200	190	\N	t	162		2026-12-18 09:53:14.137029+00
3984	48	up	200	207	\N	t	162		2026-12-18 09:53:14.154002+00
3985	21	up	200	212	\N	t	162		2026-12-18 09:53:14.158792+00
3986	56	up	200	213	\N	t	162		2026-12-18 09:53:14.159921+00
3987	87	up	200	138	\N	t	162		2026-12-18 09:53:19.098775+00
3988	99	up	200	138	\N	t	162		2026-12-18 09:53:19.100477+00
3989	54	up	200	152	\N	t	162		2026-12-18 09:53:19.113918+00
3990	101	up	200	147	\N	t	162		2026-12-18 09:53:19.107081+00
3991	76	up	200	158	\N	t	162		2026-12-18 09:53:19.118489+00
3992	72	up	200	156	\N	t	162		2026-12-18 09:53:19.118043+00
3993	85	up	200	165	\N	t	162		2026-12-18 09:53:19.125952+00
3994	68	up	200	165	\N	t	162		2026-12-18 09:53:19.126429+00
3995	14	up	200	172	\N	t	162		2026-12-18 09:53:19.133295+00
3997	89	up	200	181	\N	t	162		2026-12-18 09:53:19.143028+00
4002	63	up	200	202	\N	t	162		2026-12-18 09:53:19.163025+00
4003	47	up	200	220	\N	t	162		2026-12-18 09:53:19.182049+00
4004	67	up	200	124	\N	t	162		2026-12-18 09:53:19.238927+00
4005	77	up	200	129	\N	t	162		2026-12-18 09:53:19.243648+00
4006	20	up	200	130	\N	t	162		2026-12-18 09:53:19.253088+00
4007	83	up	200	132	\N	t	162		2026-12-18 09:53:19.263383+00
4009	91	up	200	130	\N	t	162		2026-12-18 09:53:19.274405+00
4011	79	up	200	146	\N	t	162		2026-12-18 09:53:19.284324+00
4013	34	up	200	201	\N	t	162		2026-12-18 09:53:19.319624+00
4014	2	up	200	1895	\N	t	162		2026-12-18 09:53:20.857138+00
4015	3	up	200	2599	\N	t	162		2026-12-18 09:53:21.561093+00
4016	1	up	200	2937	\N	t	162		2026-12-18 09:53:21.898177+00
4017	33	up	200	829	\N	t	162		2026-12-18 09:53:24.780334+00
4025	30	up	200	1957	\N	t	162		2026-12-18 09:53:25.908263+00
4029	52	up	200	2111	\N	t	162		2026-12-18 09:53:26.061203+00
4030	7	up	200	2118	\N	t	162		2026-12-18 09:53:26.068518+00
4035	24	up	200	2251	\N	t	162		2026-12-18 09:53:26.201141+00
4036	29	up	200	2404	\N	t	162		2026-12-18 09:53:26.355582+00
4037	13	up	200	1708	\N	t	162		2026-12-18 09:53:26.500272+00
4038	57	up	200	3681	\N	t	162		2026-12-18 09:53:27.63167+00
4039	36	up	200	562	\N	t	162		2026-12-18 09:53:29.510731+00
3996	49	up	200	172	\N	t	162		2026-12-18 09:53:19.133943+00
3998	66	up	200	182	\N	t	162		2026-12-18 09:53:19.14345+00
4008	84	up	200	129	\N	t	162		2026-12-18 09:53:19.263527+00
4010	37	up	200	149	\N	t	162		2026-12-18 09:53:19.274164+00
4012	16	up	200	145	\N	t	162		2026-12-18 09:53:19.284486+00
4018	23	up	200	837	\N	t	162		2026-12-18 09:53:24.787494+00
4022	40	up	200	934	\N	t	162		2026-12-18 09:53:24.884153+00
4023	53	up	200	582	\N	t	162		2026-12-18 09:53:25.372198+00
4024	11	up	200	1957	\N	t	162		2026-12-18 09:53:25.908038+00
4027	58	up	200	2003	\N	t	162		2026-12-18 09:53:25.954365+00
4028	46	up	200	2108	\N	t	162		2026-12-18 09:53:26.059118+00
4031	18	up	200	2119	\N	t	162		2026-12-18 09:53:26.068753+00
4034	32	up	200	2250	\N	t	162		2026-12-18 09:53:26.200352+00
4040	5	up	200	562	\N	t	162		2026-12-18 09:53:29.511132+00
4041	26	up	200	1439	\N	t	162		2026-12-18 09:53:30.389017+00
4042	41	up	200	1479	\N	t	162		2026-12-18 09:53:30.428666+00
4043	38	up	200	1493	\N	t	162		2026-12-18 09:53:30.441943+00
4044	39	up	200	1530	\N	t	162		2026-12-18 09:53:30.47963+00
4045	35	up	200	1548	\N	t	162		2026-12-18 09:53:30.497554+00
4046	70	up	200	1178	\N	t	162		2026-12-18 09:53:35.127606+00
4047	43	up	200	1415	\N	t	162		2026-12-18 09:53:35.36554+00
4048	61	up	200	1560	\N	t	162		2026-12-18 09:53:35.509719+00
4049	42	up	200	1671	\N	t	162		2026-12-18 09:53:35.619545+00
4050	28	up	200	2271	\N	t	162		2026-12-18 09:53:36.220349+00
4051	22	up	200	2496	\N	t	162		2026-12-18 09:53:36.445275+00
4052	6	up	200	3234	\N	t	162		2026-12-18 09:53:37.181686+00
4053	102	up	200	3298	\N	t	162		2026-12-18 09:53:37.244785+00
4054	59	up	200	3335	\N	t	162		2026-12-18 09:53:37.281397+00
4055	25	up	200	3388	\N	t	162		2026-12-18 09:53:37.335608+00
4056	80	up	200	398	\N	t	162		2026-12-18 09:53:39.339335+00
4057	2	up	200	1441	\N	t	162		2026-12-18 09:53:40.382551+00
4058	3	up	200	1454	\N	t	162		2026-12-18 09:53:40.395455+00
4059	1	up	200	1634	\N	t	162		2026-12-18 09:53:40.575975+00
3999	64	up	200	183	\N	t	162		2026-12-18 09:53:19.143814+00
4000	92	up	200	174	\N	t	162		2026-12-18 09:53:19.13569+00
4001	69	up	200	187	\N	t	162		2026-12-18 09:53:19.148701+00
4019	62	up	200	836	\N	t	162		2026-12-18 09:53:24.787939+00
4020	75	up	200	838	\N	t	162		2026-12-18 09:53:24.788284+00
4021	65	up	200	837	\N	t	162		2026-12-18 09:53:24.788314+00
4026	51	up	200	1957	\N	t	162		2026-12-18 09:53:25.908579+00
4032	44	up	200	2116	\N	t	162		2026-12-18 09:53:26.065726+00
4033	12	up	200	2121	\N	t	162		2026-12-18 09:53:26.072769+00
4060	2	up	200	1006	\N	t	162		2026-12-18 09:53:59.957161+00
4061	3	up	200	1022	\N	t	162		2026-12-18 09:53:59.973348+00
4062	1	up	200	1545	\N	t	162		2026-12-18 09:54:00.496239+00
4063	103	up	200	124	\N	t	162		2026-12-18 09:54:09.068859+00
4064	4	up	200	135	\N	t	162		2026-12-18 09:54:14.077652+00
4065	105	up	200	157	\N	t	162		2026-12-18 09:54:14.100369+00
4066	82	up	200	163	\N	t	162		2026-12-18 09:54:14.106071+00
4067	90	up	200	168	\N	t	162		2026-12-18 09:54:14.110545+00
4068	19	up	200	168	\N	t	162		2026-12-18 09:54:14.11094+00
4069	17	up	200	170	\N	t	162		2026-12-18 09:54:14.113292+00
4070	97	up	200	176	\N	t	162		2026-12-18 09:54:14.119248+00
4072	98	up	200	180	\N	t	162		2026-12-18 09:54:14.123125+00
4071	100	up	200	170	\N	t	162		2026-12-18 09:54:14.112759+00
4073	55	up	200	172	\N	t	162		2026-12-18 09:54:14.114617+00
4074	88	up	200	187	\N	t	162		2026-12-18 09:54:14.129969+00
4075	50	up	200	176	\N	t	162		2026-12-18 09:54:14.119247+00
4076	8	up	200	193	\N	t	162		2026-12-18 09:54:14.135449+00
4077	10	up	200	248	\N	t	162		2026-12-18 09:54:14.190363+00
4078	86	up	200	347	\N	t	162		2026-12-18 09:54:14.289653+00
4079	45	up	200	1257	\N	t	162		2026-12-18 09:54:15.200105+00
4080	27	up	200	157	\N	t	162		2026-12-18 09:54:19.107213+00
4081	9	up	200	158	\N	t	162		2026-12-18 09:54:19.107113+00
4082	96	up	200	171	\N	t	162		2026-12-18 09:54:19.121314+00
4083	73	up	200	177	\N	t	162		2026-12-18 09:54:19.124793+00
4084	95	up	200	176	\N	t	162		2026-12-18 09:54:19.124939+00
4085	15	up	200	184	\N	t	162		2026-12-18 09:54:19.133141+00
4086	81	up	200	190	\N	t	162		2026-12-18 09:54:19.139203+00
4087	74	up	200	188	\N	t	162		2026-12-18 09:54:19.139317+00
4089	94	up	200	197	\N	t	162		2026-12-18 09:54:19.147382+00
4088	71	up	200	189	\N	t	162		2026-12-18 09:54:19.139286+00
4090	31	up	200	204	\N	t	162		2026-12-18 09:54:19.153046+00
4091	93	up	200	206	\N	t	162		2026-12-18 09:54:19.154801+00
4092	21	up	200	232	\N	t	162		2026-12-18 09:54:19.180387+00
4093	48	up	200	247	\N	t	162		2026-12-18 09:54:19.197476+00
4094	60	up	200	256	\N	t	162		2026-12-18 09:54:19.205819+00
4095	56	up	200	256	\N	t	162		2026-12-18 09:54:19.205731+00
4096	104	up	200	126	\N	t	162		2026-12-18 09:54:19.246443+00
4097	78	up	200	1366	\N	t	162		2026-12-18 09:54:20.315734+00
4098	3	up	200	1371	\N	t	162		2026-12-18 09:54:20.320535+00
4099	2	up	200	1405	\N	t	162		2026-12-18 09:54:20.354777+00
4100	1	up	200	1740	\N	t	162		2026-12-18 09:54:20.688543+00
4101	87	up	200	135	\N	t	162		2026-12-18 09:54:24.0761+00
4102	92	up	200	137	\N	t	162		2026-12-18 09:54:24.077726+00
4103	101	up	200	143	\N	t	162		2026-12-18 09:54:24.083516+00
4104	85	up	200	148	\N	t	162		2026-12-18 09:54:24.088302+00
4105	63	up	200	148	\N	t	162		2026-12-18 09:54:24.088302+00
4106	20	up	200	164	\N	t	162		2026-12-18 09:54:24.104391+00
4107	76	up	200	152	\N	t	162		2026-12-18 09:54:24.09267+00
4109	37	up	200	167	\N	t	162		2026-12-18 09:54:24.107412+00
4108	66	up	200	153	\N	t	162		2026-12-18 09:54:24.093164+00
4110	83	up	200	155	\N	t	162		2026-12-18 09:54:24.095922+00
4111	68	up	200	170	\N	t	162		2026-12-18 09:54:24.110533+00
4112	54	up	200	173	\N	t	162		2026-12-18 09:54:24.113341+00
4113	64	up	200	188	\N	t	162		2026-12-18 09:54:24.128691+00
4114	72	up	200	188	\N	t	162		2026-12-18 09:54:24.128835+00
4115	47	up	200	196	\N	t	162		2026-12-18 09:54:24.136485+00
4116	14	up	200	195	\N	t	162		2026-12-18 09:54:24.135956+00
4117	84	up	200	188	\N	t	162		2026-12-18 09:54:24.128446+00
4118	16	up	200	188	\N	t	162		2026-12-18 09:54:24.129147+00
4120	34	up	200	209	\N	t	162		2026-12-18 09:54:24.149301+00
4119	99	up	200	188	\N	t	162		2026-12-18 09:54:24.128981+00
4121	91	up	200	111	\N	t	162		2026-12-18 09:54:24.191015+00
4122	89	up	200	125	\N	t	162		2026-12-18 09:54:24.20701+00
4123	49	up	200	120	\N	t	162		2026-12-18 09:54:24.220133+00
4124	67	up	200	122	\N	t	162		2026-12-18 09:54:24.232735+00
4125	69	up	200	149	\N	t	162		2026-12-18 09:54:24.235857+00
4126	79	up	200	142	\N	t	162		2026-12-18 09:54:24.240203+00
4127	77	up	200	1126	\N	t	162		2026-12-18 09:54:25.242015+00
4128	33	up	200	123	\N	t	162		2026-12-18 09:54:29.065097+00
4136	11	up	200	1176	\N	t	162		2026-12-18 09:54:30.118587+00
4137	52	up	200	1214	\N	t	162		2026-12-18 09:54:30.157798+00
4138	7	up	200	1225	\N	t	162		2026-12-18 09:54:30.167319+00
4129	65	up	200	128	\N	t	162		2026-12-18 09:54:29.071092+00
4130	75	up	200	143	\N	t	162		2026-12-18 09:54:29.086206+00
4131	62	up	200	162	\N	t	162		2026-12-18 09:54:29.105003+00
4132	23	up	200	169	\N	t	162		2026-12-18 09:54:29.112533+00
4133	53	up	200	176	\N	t	162		2026-12-18 09:54:29.119207+00
4134	40	up	200	194	\N	t	162		2026-12-18 09:54:29.137837+00
4135	58	up	200	1169	\N	t	162		2026-12-18 09:54:30.112349+00
4139	30	up	200	1228	\N	t	162		2026-12-18 09:54:30.170437+00
4140	12	up	200	1242	\N	t	162		2026-12-18 09:54:30.185002+00
4141	13	up	200	1249	\N	t	162		2026-12-18 09:54:30.191999+00
4142	51	up	200	1301	\N	t	162		2026-12-18 09:54:30.245723+00
4143	18	up	200	1307	\N	t	162		2026-12-18 09:54:30.249839+00
4144	24	up	200	1178	\N	t	162		2026-12-18 09:54:30.255562+00
4145	46	up	200	1396	\N	t	162		2026-12-18 09:54:30.340077+00
4146	44	up	200	1428	\N	t	162		2026-12-18 09:54:30.371466+00
4147	32	up	200	1516	\N	t	162		2026-12-18 09:54:30.458634+00
4148	29	up	200	1530	\N	t	162		2026-12-18 09:54:30.472717+00
4149	57	up	200	2754	\N	t	162		2026-12-18 09:54:31.831141+00
4150	5	up	200	115	\N	t	162		2026-12-18 09:54:34.064059+00
4151	36	up	200	133	\N	t	162		2026-12-18 09:54:34.083341+00
4152	26	up	200	1081	\N	t	162		2026-12-18 09:54:35.029354+00
4153	38	up	200	1148	\N	t	162		2026-12-18 09:54:35.095859+00
4154	41	up	200	1176	\N	t	162		2026-12-18 09:54:35.125985+00
4155	39	up	200	1188	\N	t	162		2026-12-18 09:54:35.135956+00
4156	35	up	200	1189	\N	t	162		2026-12-18 09:54:35.137097+00
4157	2	up	200	1420	\N	t	162		2026-12-18 09:54:40.358435+00
4158	3	up	200	1425	\N	t	162		2026-12-18 09:54:40.363595+00
4159	70	up	200	1543	\N	t	162		2026-12-18 09:54:40.481356+00
4160	1	up	200	1578	\N	t	162		2026-12-18 09:54:40.516417+00
4161	61	up	200	1609	\N	t	162		2026-12-18 09:54:40.548039+00
4162	43	up	200	1779	\N	t	162		2026-12-18 09:54:40.71768+00
4163	42	up	200	2105	\N	t	162		2026-12-18 09:54:41.043677+00
4164	28	up	200	2592	\N	t	162		2026-12-18 09:54:41.531407+00
4165	22	up	200	2919	\N	t	162		2026-12-18 09:54:41.858227+00
4166	102	up	200	3651	\N	t	162		2026-12-18 09:54:42.59008+00
4167	25	up	200	3678	\N	t	162		2026-12-18 09:54:42.616895+00
4168	59	up	200	3816	\N	t	162		2026-12-18 09:54:42.755384+00
4169	6	up	200	4154	\N	t	162		2026-12-18 09:54:43.093515+00
4170	80	up	200	102	\N	t	162		2026-12-18 09:54:44.035723+00
4171	3	up	200	1421	\N	t	162		2026-12-18 09:55:00.358871+00
4172	2	up	200	1460	\N	t	162		2026-12-18 09:55:00.397141+00
4173	1	up	200	1665	\N	t	162		2026-12-18 09:55:00.602095+00
4174	103	up	200	99	\N	t	162		2026-12-18 09:55:14.042755+00
4175	88	up	200	180	\N	t	162		2026-12-18 09:55:19.113913+00
4176	82	up	200	185	\N	t	162		2026-12-18 09:55:19.118896+00
4177	55	up	200	196	\N	t	162		2026-12-18 09:55:19.13+00
4178	19	up	200	204	\N	t	162		2026-12-18 09:55:19.137409+00
4179	4	up	200	206	\N	t	162		2026-12-18 09:55:19.139803+00
4180	86	up	200	212	\N	t	162		2026-12-18 09:55:19.146199+00
4181	8	up	200	212	\N	t	162		2026-12-18 09:55:19.146071+00
4182	100	up	200	221	\N	t	162		2026-12-18 09:55:19.155308+00
4183	90	up	200	222	\N	t	162		2026-12-18 09:55:19.15608+00
4184	97	up	200	230	\N	t	162		2026-12-18 09:55:19.163708+00
4185	98	up	200	230	\N	t	162		2026-12-18 09:55:19.163789+00
4186	105	up	200	235	\N	t	162		2026-12-18 09:55:19.16932+00
4187	50	up	200	236	\N	t	162		2026-12-18 09:55:19.169469+00
4188	17	up	200	237	\N	t	162		2026-12-18 09:55:19.171102+00
4189	10	up	200	271	\N	t	162		2026-12-18 09:55:19.204367+00
4190	45	up	200	1236	\N	t	162		2026-12-18 09:55:20.170247+00
4191	3	up	200	1460	\N	t	162		2026-12-18 09:55:20.393738+00
4192	2	up	200	1472	\N	t	162		2026-12-18 09:55:20.406362+00
4193	1	up	200	1725	\N	t	162		2026-12-18 09:55:20.658517+00
4194	27	up	200	132	\N	t	162		2026-12-18 09:55:24.06718+00
4195	94	up	200	135	\N	t	162		2026-12-18 09:55:24.070971+00
4196	31	up	200	144	\N	t	162		2026-12-18 09:55:24.079551+00
4197	9	up	200	153	\N	t	162		2026-12-18 09:55:24.08849+00
4198	81	up	200	135	\N	t	162		2026-12-18 09:55:24.070838+00
4199	74	up	200	142	\N	t	162		2026-12-18 09:55:24.078141+00
4200	71	up	200	167	\N	t	162		2026-12-18 09:55:24.102235+00
4201	73	up	200	168	\N	t	162		2026-12-18 09:55:24.103573+00
4203	104	up	200	176	\N	t	162		2026-12-18 09:55:24.111669+00
4204	15	up	200	178	\N	t	162		2026-12-18 09:55:24.113133+00
4202	78	up	200	143	\N	t	162		2026-12-18 09:55:24.078513+00
4205	95	up	200	168	\N	t	162		2026-12-18 09:55:24.104149+00
4206	96	up	200	169	\N	t	162		2026-12-18 09:55:24.104165+00
4207	93	up	200	176	\N	t	162		2026-12-18 09:55:24.111767+00
4208	48	up	200	207	\N	t	162		2026-12-18 09:55:24.143337+00
4214	63	up	200	121	\N	t	162		2026-12-18 09:55:29.056544+00
4216	72	up	200	129	\N	t	162		2026-12-18 09:55:29.0643+00
4218	37	up	200	144	\N	t	162		2026-12-18 09:55:29.080241+00
4222	87	up	200	152	\N	t	162		2026-12-18 09:55:29.087705+00
4225	68	up	200	158	\N	t	162		2026-12-18 09:55:29.09314+00
4228	14	up	200	170	\N	t	162		2026-12-18 09:55:29.10576+00
4230	91	up	200	175	\N	t	162		2026-12-18 09:55:29.11048+00
4209	60	up	200	214	\N	t	162		2026-12-18 09:55:24.149239+00
4210	56	up	200	220	\N	t	162		2026-12-18 09:55:24.155384+00
4211	21	up	200	281	\N	t	162		2026-12-18 09:55:24.21676+00
4212	20	up	200	107	\N	t	162		2026-12-18 09:55:29.042834+00
4213	49	up	200	118	\N	t	162		2026-12-18 09:55:29.054599+00
4215	64	up	200	128	\N	t	162		2026-12-18 09:55:29.064297+00
4217	92	up	200	122	\N	t	162		2026-12-18 09:55:29.057826+00
4219	83	up	200	145	\N	t	162		2026-12-18 09:55:29.080293+00
4220	54	up	200	130	\N	t	162		2026-12-18 09:55:29.065787+00
4221	85	up	200	132	\N	t	162		2026-12-18 09:55:29.067968+00
4224	69	up	200	157	\N	t	162		2026-12-18 09:55:29.092692+00
4223	77	up	200	145	\N	t	162		2026-12-18 09:55:29.080241+00
4226	89	up	200	162	\N	t	162		2026-12-18 09:55:29.097729+00
4227	84	up	200	145	\N	t	162		2026-12-18 09:55:29.080656+00
4229	66	up	200	174	\N	t	162		2026-12-18 09:55:29.109297+00
4231	47	up	200	200	\N	t	162		2026-12-18 09:55:29.135563+00
4232	101	up	200	111	\N	t	162		2026-12-18 09:55:29.18431+00
4233	76	up	200	123	\N	t	162		2026-12-18 09:55:29.181727+00
4234	79	up	200	121	\N	t	162		2026-12-18 09:55:29.194181+00
4235	99	up	200	112	\N	t	162		2026-12-18 09:55:29.199932+00
4236	16	up	200	121	\N	t	162		2026-12-18 09:55:29.186008+00
4237	34	up	200	177	\N	t	162		2026-12-18 09:55:29.264826+00
4238	67	up	200	308	\N	t	162		2026-12-18 09:55:29.354676+00
4239	23	up	200	134	\N	t	162		2026-12-18 09:55:34.072267+00
4240	75	up	200	135	\N	t	162		2026-12-18 09:55:34.07216+00
4241	65	up	200	147	\N	t	162		2026-12-18 09:55:34.083181+00
4242	62	up	200	141	\N	t	162		2026-12-18 09:55:34.077736+00
4243	53	up	200	187	\N	t	162		2026-12-18 09:55:34.125619+00
4244	40	up	200	250	\N	t	162		2026-12-18 09:55:34.186591+00
4245	33	up	200	329	\N	t	162		2026-12-18 09:55:34.265513+00
4246	11	up	200	1189	\N	t	162		2026-12-18 09:55:35.125243+00
4247	12	up	200	1224	\N	t	162		2026-12-18 09:55:35.160741+00
4248	52	up	200	1252	\N	t	162		2026-12-18 09:55:35.188254+00
4249	24	up	200	1270	\N	t	162		2026-12-18 09:55:35.207197+00
4250	58	up	200	1304	\N	t	162		2026-12-18 09:55:35.241171+00
4251	46	up	200	1320	\N	t	162		2026-12-18 09:55:35.256341+00
4252	13	up	200	1221	\N	t	162		2026-12-18 09:55:35.304547+00
4253	7	up	200	1383	\N	t	162		2026-12-18 09:55:35.319172+00
4254	30	up	200	1412	\N	t	162		2026-12-18 09:55:35.348904+00
4255	18	up	200	1427	\N	t	162		2026-12-18 09:55:35.364011+00
4256	51	up	200	1446	\N	t	162		2026-12-18 09:55:35.382393+00
4257	29	up	200	1471	\N	t	162		2026-12-18 09:55:35.408204+00
4258	32	up	200	1543	\N	t	162		2026-12-18 09:55:35.479686+00
4259	44	up	200	1408	\N	t	162		2026-12-18 09:55:35.492859+00
4260	57	up	200	2862	\N	t	162		2026-12-18 09:55:36.798454+00
4261	5	up	200	118	\N	t	162		2026-12-18 09:55:39.047233+00
4262	36	up	200	144	\N	t	162		2026-12-18 09:55:39.073383+00
4263	35	up	200	1119	\N	t	162		2026-12-18 09:55:40.048958+00
4264	26	up	200	1196	\N	t	162		2026-12-18 09:55:40.125356+00
4265	41	up	200	1196	\N	t	162		2026-12-18 09:55:40.125447+00
4266	39	up	200	1196	\N	t	162		2026-12-18 09:55:40.125489+00
4267	38	up	200	1223	\N	t	162		2026-12-18 09:55:40.152806+00
4268	3	up	200	1484	\N	t	162		2026-12-18 09:55:40.413193+00
4269	2	up	200	1518	\N	t	162		2026-12-18 09:55:40.447501+00
4270	1	up	200	1778	\N	t	162		2026-12-18 09:55:40.70708+00
4271	70	up	200	1270	\N	t	162		2026-12-18 09:55:45.207245+00
4272	43	up	200	1398	\N	t	162		2026-12-18 09:55:45.335182+00
4273	61	up	200	1410	\N	t	162		2026-12-18 09:55:45.348035+00
4274	42	up	200	1699	\N	t	162		2026-12-18 09:55:45.635896+00
4275	28	up	200	2226	\N	t	162		2026-12-18 09:55:46.163212+00
4276	22	up	200	2613	\N	t	162		2026-12-18 09:55:46.550297+00
4277	6	up	200	3090	\N	t	162		2026-12-18 09:55:47.027987+00
4278	102	up	200	3283	\N	t	162		2026-12-18 09:55:47.220247+00
4279	25	up	200	3309	\N	t	162		2026-12-18 09:55:47.24709+00
4280	59	up	200	3316	\N	t	162		2026-12-18 09:55:47.252717+00
4281	80	up	200	112	\N	t	162		2026-12-18 09:55:49.04164+00
4282	3	up	200	1515	\N	t	162		2026-12-18 09:56:00.445177+00
4283	1	up	200	1713	\N	t	162		2026-12-18 09:56:00.643056+00
4284	2	up	200	2637	\N	t	162		2026-12-18 09:56:01.567326+00
4285	103	up	200	107	\N	t	162		2026-12-18 09:56:19.047124+00
4286	3	up	200	1463	\N	t	162		2026-12-18 09:56:20.404074+00
4287	2	up	200	1539	\N	t	162		2026-12-18 09:56:20.478949+00
4288	1	up	200	1899	\N	t	162		2026-12-18 09:56:20.839105+00
4289	100	up	200	162	\N	t	162		2026-12-18 09:56:24.092497+00
4290	55	up	200	165	\N	t	162		2026-12-18 09:56:24.096274+00
4291	86	up	200	171	\N	t	162		2026-12-18 09:56:24.101531+00
4298	105	up	200	187	\N	t	162		2026-12-18 09:56:24.117831+00
4292	82	up	200	171	\N	t	162		2026-12-18 09:56:24.101534+00
4294	50	up	200	171	\N	t	162		2026-12-18 09:56:24.101815+00
4293	19	up	200	171	\N	t	162		2026-12-18 09:56:24.101595+00
4295	4	up	200	171	\N	t	162		2026-12-18 09:56:24.10212+00
4296	98	up	200	171	\N	t	162		2026-12-18 09:56:24.102235+00
4297	17	up	200	171	\N	t	162		2026-12-18 09:56:24.102095+00
4299	88	up	200	191	\N	t	162		2026-12-18 09:56:24.121255+00
4300	90	up	200	203	\N	t	162		2026-12-18 09:56:24.133755+00
4301	8	up	200	214	\N	t	162		2026-12-18 09:56:24.14445+00
4302	97	up	200	200	\N	t	162		2026-12-18 09:56:24.131027+00
4303	10	up	200	248	\N	t	162		2026-12-18 09:56:24.178773+00
4304	45	up	200	1215	\N	t	162		2026-12-18 09:56:25.145916+00
4305	15	up	200	136	\N	t	162		2026-12-18 09:56:29.081622+00
4306	94	up	200	146	\N	t	162		2026-12-18 09:56:29.092268+00
4307	96	up	200	146	\N	t	162		2026-12-18 09:56:29.092372+00
4308	71	up	200	152	\N	t	162		2026-12-18 09:56:29.099198+00
4309	74	up	200	153	\N	t	162		2026-12-18 09:56:29.099084+00
4310	81	up	200	163	\N	t	162		2026-12-18 09:56:29.109326+00
4311	27	up	200	153	\N	t	162		2026-12-18 09:56:29.099084+00
4313	9	up	200	156	\N	t	162		2026-12-18 09:56:29.102772+00
4312	73	up	200	156	\N	t	162		2026-12-18 09:56:29.102372+00
4314	93	up	200	171	\N	t	162		2026-12-18 09:56:29.117879+00
4315	104	up	200	173	\N	t	162		2026-12-18 09:56:29.11808+00
4316	31	up	200	184	\N	t	162		2026-12-18 09:56:29.130663+00
4317	48	up	200	218	\N	t	162		2026-12-18 09:56:29.164583+00
4318	56	up	200	219	\N	t	162		2026-12-18 09:56:29.166799+00
4319	78	up	200	226	\N	t	162		2026-12-18 09:56:29.172328+00
4320	21	up	200	241	\N	t	162		2026-12-18 09:56:29.186392+00
4321	95	up	200	241	\N	t	162		2026-12-18 09:56:29.186709+00
4322	60	up	200	269	\N	t	162		2026-12-18 09:56:29.214776+00
4323	54	up	200	121	\N	t	162		2026-12-18 09:56:34.049871+00
4324	20	up	200	120	\N	t	162		2026-12-18 09:56:34.049677+00
4325	85	up	200	140	\N	t	162		2026-12-18 09:56:34.069162+00
4326	83	up	200	140	\N	t	162		2026-12-18 09:56:34.068993+00
4327	49	up	200	150	\N	t	162		2026-12-18 09:56:34.079223+00
4328	79	up	200	140	\N	t	162		2026-12-18 09:56:34.069206+00
4329	66	up	200	153	\N	t	162		2026-12-18 09:56:34.082083+00
4330	91	up	200	155	\N	t	162		2026-12-18 09:56:34.084186+00
4331	92	up	200	168	\N	t	162		2026-12-18 09:56:34.097287+00
4332	89	up	200	169	\N	t	162		2026-12-18 09:56:34.098243+00
4333	14	up	200	176	\N	t	162		2026-12-18 09:56:34.105103+00
4334	64	up	200	157	\N	t	162		2026-12-18 09:56:34.086366+00
4335	68	up	200	155	\N	t	162		2026-12-18 09:56:34.084265+00
4336	72	up	200	176	\N	t	162		2026-12-18 09:56:34.104913+00
4337	63	up	200	159	\N	t	162		2026-12-18 09:56:34.088055+00
4338	69	up	200	169	\N	t	162		2026-12-18 09:56:34.098371+00
4339	47	up	200	193	\N	t	162		2026-12-18 09:56:34.122019+00
4341	16	up	200	177	\N	t	162		2026-12-18 09:56:34.106353+00
4340	77	up	200	172	\N	t	162		2026-12-18 09:56:34.101422+00
4342	67	up	200	178	\N	t	162		2026-12-18 09:56:34.106648+00
4343	87	up	200	109	\N	t	162		2026-12-18 09:56:34.184927+00
4344	37	up	200	130	\N	t	162		2026-12-18 09:56:34.192567+00
4345	99	up	200	103	\N	t	162		2026-12-18 09:56:34.192568+00
4346	101	up	200	124	\N	t	162		2026-12-18 09:56:34.200084+00
4347	76	up	200	115	\N	t	162		2026-12-18 09:56:34.200084+00
4348	84	up	200	129	\N	t	162		2026-12-18 09:56:34.192623+00
4349	34	up	200	161	\N	t	162		2026-12-18 09:56:34.253859+00
4350	53	up	200	198	\N	t	162		2026-12-18 09:56:39.143824+00
4351	33	up	200	219	\N	t	162		2026-12-18 09:56:39.165132+00
4352	65	up	200	249	\N	t	162		2026-12-18 09:56:39.195246+00
4353	40	up	200	312	\N	t	162		2026-12-18 09:56:39.259246+00
4354	23	up	200	146	\N	t	162		2026-12-18 09:56:39.322042+00
4355	62	up	200	390	\N	t	162		2026-12-18 09:56:39.338369+00
4356	75	up	200	417	\N	t	162		2026-12-18 09:56:39.362504+00
4357	58	up	200	1352	\N	t	162		2026-12-18 09:56:40.29808+00
4358	7	up	200	1403	\N	t	162		2026-12-18 09:56:40.351003+00
4359	24	up	200	1410	\N	t	162		2026-12-18 09:56:40.35561+00
4360	51	up	200	1447	\N	t	162		2026-12-18 09:56:40.393182+00
4361	12	up	200	1450	\N	t	162		2026-12-18 09:56:40.398063+00
4362	44	up	200	1457	\N	t	162		2026-12-18 09:56:40.403206+00
4363	13	up	200	1470	\N	t	162		2026-12-18 09:56:40.417305+00
4364	52	up	200	1476	\N	t	162		2026-12-18 09:56:40.42381+00
4365	11	up	200	1200	\N	t	162		2026-12-18 09:56:40.469211+00
4366	3	up	200	1538	\N	t	162		2026-12-18 09:56:40.483846+00
4367	46	up	200	1558	\N	t	162		2026-12-18 09:56:40.503761+00
4368	18	up	200	1595	\N	t	162		2026-12-18 09:56:40.541564+00
4369	2	up	200	1524	\N	t	162		2026-12-18 09:56:40.680643+00
4370	32	up	200	1757	\N	t	162		2026-12-18 09:56:40.704696+00
4371	1	up	200	1834	\N	t	162		2026-12-18 09:56:40.781322+00
4372	30	up	200	1694	\N	t	162		2026-12-18 09:56:40.900903+00
4373	29	up	200	1662	\N	t	162		2026-12-18 09:56:40.99194+00
4374	57	up	200	3015	\N	t	162		2026-12-18 09:56:41.96095+00
4375	5	up	200	107	\N	t	162		2026-12-18 09:56:44.035239+00
4376	36	up	200	120	\N	t	162		2026-12-18 09:56:44.048806+00
4377	39	up	200	1098	\N	t	162		2026-12-18 09:56:45.026001+00
4378	35	up	200	1167	\N	t	162		2026-12-18 09:56:45.096704+00
4379	41	up	200	1198	\N	t	162		2026-12-18 09:56:45.126321+00
4391	26	down	0	10000	\N	\N	\N	Get "https://chauphong.angiang.gov.vn": context deadline exceeded	2026-12-18 09:56:53.929024+00
4392	80	up	200	104	\N	t	162		2026-12-18 09:56:54.036005+00
4393	3	up	200	1405	\N	t	162		2026-12-18 09:57:00.330402+00
4394	2	up	200	1667	\N	t	162		2026-12-18 09:57:00.592435+00
4395	1	up	200	1964	\N	t	162		2026-12-18 09:57:00.889795+00
4380	38	up	200	1198	\N	t	162		2026-12-18 09:56:45.126246+00
4381	70	up	200	1298	\N	t	162		2026-12-18 09:56:50.222771+00
4382	61	up	200	1486	\N	t	162		2026-12-18 09:56:50.410718+00
4383	43	up	200	1532	\N	t	162		2026-12-18 09:56:50.456927+00
4384	42	up	200	2022	\N	t	162		2026-12-18 09:56:50.947326+00
4385	28	up	200	2372	\N	t	162		2026-12-18 09:56:51.296512+00
4386	22	up	200	2533	\N	t	162		2026-12-18 09:56:51.457798+00
4387	6	up	200	3338	\N	t	162		2026-12-18 09:56:52.262574+00
4388	102	up	200	3428	\N	t	162		2026-12-18 09:56:52.353441+00
4389	59	up	200	3538	\N	t	162		2026-12-18 09:56:52.462707+00
4390	25	up	200	3594	\N	t	162		2026-12-18 09:56:52.518733+00
4396	2	up	200	1528	\N	t	162		2026-12-18 09:57:20.459383+00
4397	3	up	200	1545	\N	t	162		2026-12-18 09:57:20.475939+00
4398	1	up	200	1741	\N	t	162		2026-12-18 09:57:20.671702+00
4399	103	up	200	118	\N	t	162		2026-12-18 09:57:24.050016+00
4400	50	up	200	128	\N	t	162		2026-12-18 09:57:29.057923+00
4401	88	up	200	147	\N	t	162		2026-12-18 09:57:29.077402+00
4402	4	up	200	148	\N	t	162		2026-12-18 09:57:29.077402+00
4403	19	up	200	206	\N	t	162		2026-12-18 09:57:29.134084+00
4404	90	up	200	153	\N	t	162		2026-12-18 09:57:29.080912+00
4405	86	up	200	155	\N	t	162		2026-12-18 09:57:29.080775+00
4406	100	up	200	163	\N	t	162		2026-12-18 09:57:29.091581+00
4407	55	up	200	270	\N	t	162		2026-12-18 09:57:29.196752+00
4408	98	up	200	185	\N	t	162		2026-12-18 09:57:29.115575+00
4409	8	up	200	229	\N	t	162		2026-12-18 09:57:29.154098+00
4410	105	up	200	188	\N	t	162		2026-12-18 09:57:29.116954+00
4411	82	up	200	184	\N	t	162		2026-12-18 09:57:29.111857+00
4412	97	up	200	189	\N	t	162		2026-12-18 09:57:29.119175+00
4413	17	up	200	219	\N	t	162		2026-12-18 09:57:29.14436+00
4414	10	up	200	247	\N	t	162		2026-12-18 09:57:29.173869+00
4415	45	up	200	1113	\N	t	162		2026-12-18 09:57:30.040298+00
4416	27	up	200	108	\N	t	162		2026-12-18 09:57:34.031113+00
4417	93	up	200	142	\N	t	162		2026-12-18 09:57:34.06561+00
4418	15	up	200	149	\N	t	162		2026-12-18 09:57:34.071809+00
4419	81	up	200	148	\N	t	162		2026-12-18 09:57:34.07193+00
4420	71	up	200	159	\N	t	162		2026-12-18 09:57:34.082157+00
4421	73	up	200	159	\N	t	162		2026-12-18 09:57:34.082807+00
4422	94	up	200	164	\N	t	162		2026-12-18 09:57:34.087341+00
4423	74	up	200	167	\N	t	162		2026-12-18 09:57:34.090519+00
4424	9	up	200	171	\N	t	162		2026-12-18 09:57:34.093582+00
4425	95	up	200	173	\N	t	162		2026-12-18 09:57:34.096916+00
4426	78	up	200	163	\N	t	162		2026-12-18 09:57:34.085681+00
4427	31	up	200	177	\N	t	162		2026-12-18 09:57:34.100677+00
4428	96	up	200	169	\N	t	162		2026-12-18 09:57:34.092388+00
4429	104	up	200	169	\N	t	162		2026-12-18 09:57:34.092898+00
4430	56	up	200	205	\N	t	162		2026-12-18 09:57:34.127969+00
4431	48	up	200	205	\N	t	162		2026-12-18 09:57:34.128086+00
4432	60	up	200	221	\N	t	162		2026-12-18 09:57:34.144525+00
4433	21	up	200	221	\N	t	162		2026-12-18 09:57:34.144665+00
4434	87	up	200	144	\N	t	162		2026-12-18 09:57:38.489872+00
4435	69	up	200	191	\N	t	162		2026-12-18 09:57:38.538386+00
4436	101	up	200	144	\N	t	162		2026-12-18 09:57:38.490954+00
4437	76	up	200	172	\N	t	162		2026-12-18 09:57:38.519589+00
4439	64	up	200	190	\N	t	162		2026-12-18 09:57:38.533774+00
4438	16	up	200	198	\N	t	162		2026-12-18 09:57:38.542681+00
4440	68	up	200	173	\N	t	162		2026-12-18 09:57:38.515118+00
4442	84	up	200	183	\N	t	162		2026-12-18 09:57:38.526502+00
4441	83	up	200	154	\N	t	162		2026-12-18 09:57:38.497895+00
4443	99	up	200	161	\N	t	162		2026-12-18 09:57:38.50295+00
4444	54	up	200	194	\N	t	162		2026-12-18 09:57:38.535787+00
4445	47	up	200	202	\N	t	162		2026-12-18 09:57:38.547908+00
4446	89	up	200	205	\N	t	162		2026-12-18 09:57:38.551988+00
4447	91	up	200	202	\N	t	162		2026-12-18 09:57:38.544843+00
4448	66	up	200	161	\N	t	162		2026-12-18 09:57:38.503862+00
4449	79	up	200	212	\N	t	162		2026-12-18 09:57:38.554153+00
4450	34	up	200	235	\N	t	162		2026-12-18 09:57:38.582471+00
4451	49	up	200	237	\N	t	162		2026-12-18 09:57:38.782882+00
4452	14	up	200	455	\N	t	162		2026-12-18 09:57:38.797197+00
4453	77	up	200	222	\N	t	162		2026-12-18 09:57:38.824973+00
4454	67	up	200	278	\N	t	162		2026-12-18 09:57:38.900527+00
4455	3	up	200	558	\N	t	162		2026-12-18 09:57:38.900464+00
4456	20	up	200	268	\N	t	162		2026-12-18 09:57:38.903773+00
4457	37	up	200	280	\N	t	162		2026-12-18 09:57:38.922575+00
4458	63	up	200	292	\N	t	162		2026-12-18 09:57:38.922405+00
4459	85	up	200	291	\N	t	162		2026-12-18 09:57:38.92639+00
4460	72	up	200	299	\N	t	162		2026-12-18 09:57:38.922608+00
4461	92	up	200	287	\N	t	162		2026-12-18 09:57:38.922567+00
4462	2	up	200	407	\N	t	162		2026-12-18 09:57:39.04589+00
4463	1	up	200	740	\N	t	162		2026-12-18 09:57:39.082194+00
4464	65	up	200	155	\N	t	162		2026-12-18 09:57:43.500205+00
4465	33	up	200	162	\N	t	162		2026-12-18 09:57:43.508865+00
4466	23	up	200	174	\N	t	162		2026-12-18 09:57:43.519976+00
4467	53	up	200	177	\N	t	162		2026-12-18 09:57:43.523939+00
4468	62	up	200	188	\N	t	162		2026-12-18 09:57:43.532995+00
4469	40	up	200	276	\N	t	162		2026-12-18 09:57:43.620887+00
4470	75	up	200	158	\N	t	162		2026-12-18 09:57:43.662647+00
4475	24	up	200	1309	\N	t	162		2026-12-18 09:57:44.654001+00
4478	13	up	200	1342	\N	t	162		2026-12-18 09:57:44.686819+00
4481	46	up	200	1392	\N	t	162		2026-12-18 09:57:44.738747+00
4482	44	up	200	1412	\N	t	162		2026-12-18 09:57:44.75836+00
4483	29	up	200	1667	\N	t	162		2026-12-18 09:57:45.01234+00
4484	32	up	200	1587	\N	t	162		2026-12-18 09:57:45.099729+00
4471	11	up	200	1211	\N	t	162		2026-12-18 09:57:44.557832+00
4472	12	up	200	1240	\N	t	162		2026-12-18 09:57:44.585192+00
4473	58	up	200	1283	\N	t	162		2026-12-18 09:57:44.628135+00
4474	52	up	200	1305	\N	t	162		2026-12-18 09:57:44.649554+00
4476	18	up	200	1327	\N	t	162		2026-12-18 09:57:44.672299+00
4477	7	up	200	1340	\N	t	162		2026-12-18 09:57:44.686655+00
4479	51	up	200	1387	\N	t	162		2026-12-18 09:57:44.732831+00
4480	30	up	200	1392	\N	t	162		2026-12-18 09:57:44.736843+00
4485	57	up	200	2838	\N	t	162		2026-12-18 09:57:46.18448+00
4486	5	up	200	107	\N	t	162		2026-12-18 09:57:48.469075+00
4487	36	up	200	113	\N	t	162		2026-12-18 09:57:48.476412+00
4488	35	up	200	1072	\N	t	162		2026-12-18 09:57:49.435174+00
4489	41	up	200	1089	\N	t	162		2026-12-18 09:57:49.452496+00
4490	39	up	200	1216	\N	t	162		2026-12-18 09:57:49.578469+00
4491	38	up	200	1239	\N	t	162		2026-12-18 09:57:49.602129+00
4492	70	up	200	1168	\N	t	162		2026-12-18 09:57:54.524016+00
4493	43	up	200	1417	\N	t	162		2026-12-18 09:57:54.772505+00
4494	61	up	200	1477	\N	t	162		2026-12-18 09:57:54.833818+00
4495	42	up	200	1860	\N	t	162		2026-12-18 09:57:55.215224+00
4496	28	up	200	2287	\N	t	162		2026-12-18 09:57:55.643591+00
4497	22	up	200	2558	\N	t	162		2026-12-18 09:57:55.914277+00
4498	6	up	200	3319	\N	t	162		2026-12-18 09:57:56.676215+00
4499	59	up	200	3363	\N	t	162		2026-12-18 09:57:56.719027+00
4500	25	up	200	3550	\N	t	162		2026-12-18 09:57:56.904949+00
4501	102	up	200	4413	\N	t	162		2026-12-18 09:57:57.768168+00
4502	80	up	200	180	\N	t	162		2026-12-18 09:57:58.530832+00
4503	3	up	200	598	\N	t	162		2026-12-18 09:57:58.948485+00
4504	2	up	200	598	\N	t	162		2026-12-18 09:57:58.948486+00
4505	1	up	200	809	\N	t	162		2026-12-18 09:57:59.158835+00
4506	26	up	200	1187	\N	t	162		2026-12-18 09:57:59.536644+00
4507	3	up	200	1399	\N	t	162		2026-12-18 09:58:19.745105+00
4508	2	up	200	1415	\N	t	162		2026-12-18 09:58:19.760634+00
4509	1	up	200	1622	\N	t	162		2026-12-18 09:58:19.96758+00
4510	103	up	200	112	\N	t	162		2026-12-18 09:58:28.464991+00
4511	82	up	200	105	\N	t	162		2026-12-18 09:58:33.450214+00
4512	4	up	200	105	\N	t	162		2026-12-18 09:58:33.450111+00
4513	100	up	200	116	\N	t	162		2026-12-18 09:58:33.461654+00
4514	98	up	200	117	\N	t	162		2026-12-18 09:58:33.462608+00
4515	90	up	200	127	\N	t	162		2026-12-18 09:58:33.47225+00
4516	105	up	200	130	\N	t	162		2026-12-18 09:58:33.475519+00
4517	88	up	200	133	\N	t	162		2026-12-18 09:58:33.478547+00
4518	55	up	200	137	\N	t	162		2026-12-18 09:58:33.482425+00
4519	97	up	200	138	\N	t	162		2026-12-18 09:58:33.483935+00
4520	8	up	200	141	\N	t	162		2026-12-18 09:58:33.486037+00
4521	50	up	200	137	\N	t	162		2026-12-18 09:58:33.482969+00
4522	86	up	200	141	\N	t	162		2026-12-18 09:58:33.485851+00
4523	19	up	200	143	\N	t	162		2026-12-18 09:58:33.488112+00
4524	17	up	200	143	\N	t	162		2026-12-18 09:58:33.488663+00
4525	10	up	200	206	\N	t	162		2026-12-18 09:58:33.551216+00
4526	45	up	200	1240	\N	t	162		2026-12-18 09:58:34.585074+00
4527	93	up	200	142	\N	t	162		2026-12-18 09:58:38.495349+00
4528	71	up	200	144	\N	t	162		2026-12-18 09:58:38.495222+00
4529	31	up	200	150	\N	t	162		2026-12-18 09:58:38.50314+00
4530	96	up	200	156	\N	t	162		2026-12-18 09:58:38.508304+00
4531	74	up	200	146	\N	t	162		2026-12-18 09:58:38.4979+00
4532	78	up	200	163	\N	t	162		2026-12-18 09:58:38.517133+00
4533	94	up	200	156	\N	t	162		2026-12-18 09:58:38.508125+00
4534	73	up	200	154	\N	t	162		2026-12-18 09:58:38.507144+00
4536	81	up	200	159	\N	t	162		2026-12-18 09:58:38.51084+00
4537	104	up	200	157	\N	t	162		2026-12-18 09:58:38.510668+00
4535	95	up	200	158	\N	t	162		2026-12-18 09:58:38.510671+00
4538	27	up	200	155	\N	t	162		2026-12-18 09:58:38.508077+00
4539	60	up	200	194	\N	t	162		2026-12-18 09:58:38.546537+00
4540	21	up	200	199	\N	t	162		2026-12-18 09:58:38.550767+00
4541	48	up	200	202	\N	t	162		2026-12-18 09:58:38.553636+00
4542	56	up	200	209	\N	t	162		2026-12-18 09:58:38.561241+00
4543	9	up	200	111	\N	t	162		2026-12-18 09:58:38.61058+00
\.


--
-- Data for Name: incidents; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.incidents (id, monitor_id, status, cause, started_at, resolved_at, duration_seconds, created_at, updated_at) FROM stdin;
2	3	resolved	Get "https://phonghopcapxa.angiang.gov.vnd": dial tcp: lookup phonghopcapxa.angiang.gov.vnd on 127.0.0.11:53: no such host	2026-12-18 08:43:03.257264+00	2026-12-18 08:50:25.650083+00	442	2026-12-18 08:43:03.259499+00	2026-12-18 08:50:25.65196+00
4	105	resolved	Get "https://khukienhai.angiang.gov.vn": dial tcp: lookup khukienhai.angiang.gov.vn on 127.0.0.11:53: no such host	2026-12-18 09:21:58.98792+00	2026-12-18 09:23:02.90349+00	63	2026-12-18 09:21:58.990115+00	2026-12-18 09:23:02.905374+00
6	104	resolved	Get "https://khuthochau.angiang.gov.vn": dial tcp: lookup khuthochau.angiang.gov.vn on 127.0.0.11:53: no such host	2026-12-18 09:22:02.588592+00	2026-12-18 09:23:07.892847+00	65	2026-12-18 09:22:02.589727+00	2026-12-18 09:23:07.894864+00
5	103	resolved	Get "https://khuphuquoc.angiang.gov.vn": dial tcp: lookup khuphuquoc.angiang.gov.vn on 127.0.0.11:53: no such host	2026-12-18 09:22:02.573894+00	2026-12-18 09:24:02.887769+00	120	2026-12-18 09:22:02.578173+00	2026-12-18 09:24:02.889696+00
1	3	resolved	Get "https://phonghopcapxa.angiang.gov.vnn": dial tcp: lookup phonghopcapxa.angiang.gov.vnn on 127.0.0.11:53: no such host	2026-12-18 08:32:44.354308+00	2026-12-18 08:35:13.150543+00	148	2026-12-18 08:32:44.356466+00	2026-12-18 08:35:13.151936+00
7	26	resolved	Get "https://chauphong.angiang.gov.vn": context deadline exceeded	2026-12-18 09:56:53.929024+00	2026-12-18 09:57:59.536644+00	65	2026-12-18 09:56:53.936132+00	2026-12-18 09:57:59.539562+00
3	1	resolved	Get "https://baocao.angiang.gov.vn": EOF	2026-12-18 08:47:03.563767+00	2026-12-18 08:47:24.762096+00	21	2026-12-18 08:47:03.567929+00	2026-12-18 08:47:24.76396+00
\.


--
-- Data for Name: monitor_groups; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.monitor_groups (id, name, description, color, created_at, updated_at, sort_order) FROM stdin;
1	Hệ thống thông tin dùng chung			2026-12-18 09:16:24.012565+00	2026-12-18 09:45:42.684394+00	1
2	Cổng thông tin điện tử			2026-12-18 09:21:54.465151+00	2026-12-18 09:45:46.861069+00	2
\.


--
-- Data for Name: monitors; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.monitors (id, name, url, method, expected_status, interval_seconds, timeout_seconds, keyword, check_ssl, is_active, current_status, last_checked_at, last_response_time_ms, last_status_code, last_error, ssl_expiry_at, ssl_days_left, ssl_issuer, created_by, created_at, updated_at, group_name, ssl_warning_days, group_id) FROM stdin;
15	Phường Vĩnh Thông	https://vinhthong.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:34.071809+00	149	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:34.073073+00	Cổng thông tin điện tử	14	2
64	Xã Hòa Điền	https://hoadien.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.533774+00	190	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.607315+00	Cổng thông tin điện tử	14	2
79	Xã Bình An	https://binhan.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.554153+00	212	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.625155+00	Cổng thông tin điện tử	14	2
14	Phường Rạch Giá	https://rachgia.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.797197+00	455	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.803352+00	Cổng thông tin điện tử	14	2
7	Phường Châu Đốc	https://chaudoc.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:44.686655+00	1340	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:44.688124+00	Cổng thông tin điện tử	14	2
22	Xã Phú Hữu	https://phuhuu.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:55.914277+00	2558	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:55.916211+00	Cổng thông tin điện tử	14	2
25	Xã Tân An	https://tanan.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:56.904949+00	3550	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:56.906742+00	Cổng thông tin điện tử	14	2
3	Phòng họp cấp xã	https://phonghopcapxa.angiang.gov.vn	GET	200	15	10		t	t	up	2026-12-18 09:58:19.745105+00	1399	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 08:27:04.605593+00	2026-12-18 09:58:19.749404+00	Hệ thống thông tin dùng chung	14	1
1	Hệ thống thôn tin báo cáo kinh tế - xã hội tỉnh An Giang	https://baocao.angiang.gov.vn	GET	200	15	20		t	t	up	2026-12-18 09:58:19.96758+00	1622	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 08:15:49.055111+00	2026-12-18 09:58:19.968665+00	Hệ thống thông tin dùng chung	14	1
86	Xã Gò Quao	https://goquao.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.485851+00	141	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.500473+00	Cổng thông tin điện tử	14	2
54	Xã Long Kiến	https://longkien.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.535787+00	194	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.620724+00	Cổng thông tin điện tử	14	2
91	Xã Tây Yên	https://tayyen.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.544843+00	202	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.621212+00	Cổng thông tin điện tử	14	2
66	Xã Giang Thành	https://giangthanh.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.503862+00	161	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.627586+00	Cổng thông tin điện tử	14	2
63	Xã Kiên Lương	https://kienluong.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.922405+00	292	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.924991+00	Cổng thông tin điện tử	14	2
55	Xã Hội An	https://hoian.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.482425+00	137	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.483528+00	Cổng thông tin điện tử	14	2
85	Xã Hòa Thuận	https://hoathuan.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.92639+00	291	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.929842+00	Cổng thông tin điện tử	14	2
92	Xã Đông Thái	https://dongthai.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.922567+00	287	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.935314+00	Cổng thông tin điện tử	14	2
72	Xã Sơn Kiên	https://sonkien.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.922608+00	299	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.935298+00	Cổng thông tin điện tử	14	2
78	Xã Thạnh Lộc	https://thanhloc.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.517133+00	163	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.518182+00	Cổng thông tin điện tử	14	2
11	Phường Thới Sơn	https://thoison.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:44.557832+00	1211	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:44.56146+00	Cổng thông tin điện tử	14	2
26	Xã Châu Phong	https://chauphong.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:59.536644+00	1187	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:59.538388+00	Cổng thông tin điện tử	14	2
10	Phường Long Phú	https://longphu.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.551216+00	206	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.552553+00	Cổng thông tin điện tử	14	2
45	Xã An Châu	https://anchau.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:34.585074+00	1240	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:34.587868+00	Cổng thông tin điện tử	14	2
17	Phường Hà Tiên	https://hatien.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.488663+00	143	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.502456+00	Cổng thông tin điện tử	14	2
93	Xã Vĩnh Hòa	https://vinhhoa.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.495349+00	142	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.49646+00	Cổng thông tin điện tử	14	2
71	Xã Bình Giang	https://binhgiang.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.495222+00	144	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.497409+00	Cổng thông tin điện tử	14	2
29	Xã Phú Lâm	https://phulam.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:45.01234+00	1667	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:45.016037+00	Cổng thông tin điện tử	14	2
31	Xã Phú An	https://phuan.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.50314+00	150	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.50845+00	Cổng thông tin điện tử	14	2
9	Phường Tân Châu	https://tanchau.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.61058+00	111	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.611954+00	Cổng thông tin điện tử	14	2
32	Xã Bình Thạnh Đông	https://binhthanhdong.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:45.099729+00	1587	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:45.103435+00	Cổng thông tin điện tử	14	2
27	Xã Phú Tân	https://phutan.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.508077+00	155	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.5399+00	Cổng thông tin điện tử	14	2
2	Hệ thống Họp không giấy - BKAV	https://phonghop.angiang.gov.vn:5443	GET	200	15	20		t	t	up	2026-12-18 09:58:19.760634+00	1415	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 08:16:38.667643+00	2026-12-18 09:58:19.761788+00	Hệ thống thông tin dùng chung	14	1
82	Xã Ngọc Chúc	https://ngocchuc.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.450214+00	105	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.451622+00	Cổng thông tin điện tử	14	2
21	Xã Nhơn Hội	https://nhonhoi.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.550767+00	199	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.552728+00	Cổng thông tin điện tử	14	2
4	Phường Bình Đức	https://binhduc.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.450111+00	105	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.451657+00	Cổng thông tin điện tử	14	2
90	Xã An Biên	https://anbien.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.47225+00	127	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.473518+00	Cổng thông tin điện tử	14	2
19	Xã An Phú	https://anphu.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.488112+00	143	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.501015+00	Cổng thông tin điện tử	14	2
20	Xã Khánh Bình	https://khanhbinh.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.903773+00	268	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.914124+00	Cổng thông tin điện tử	14	2
56	Xã Thoại Sơn	https://thoaison.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.561241+00	209	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.562997+00	Cổng thông tin điện tử	14	2
12	Phường Chi Lăng	https://chilang.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:44.585192+00	1240	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:44.588604+00	Cổng thông tin điện tử	14	2
30	Xã Hòa Lạc	https://hoalac.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:44.736843+00	1392	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:44.738258+00	Cổng thông tin điện tử	14	2
46	Xã Cần Đăng	https://candang.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:44.738747+00	1392	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:44.739956+00	Cổng thông tin điện tử	14	2
35	Xã Vĩnh Thạnh Trung	https://vinhthanhtrung.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:49.435174+00	1072	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:49.436338+00	Cổng thông tin điện tử	14	2
62	Xã Tiên Hải	https://tienhai.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:43.532995+00	188	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:43.534482+00	Cổng thông tin điện tử	14	2
59	Xã Tây Phú	https://tayphu.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:56.719027+00	3363	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:56.720196+00	Cổng thông tin điện tử	14	2
100	Xã Vĩnh Phong	https://vinhphong.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.461654+00	116	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.463215+00	Cổng thông tin điện tử	14	2
39	Xã Núi Cấm	https://nuicam.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:49.578469+00	1216	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:49.58006+00	Cổng thông tin điện tử	14	2
41	Xã Ba Chúc	https://bachuc.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:49.452496+00	1089	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:49.453579+00	Cổng thông tin điện tử	14	2
61	Xã Định Mỹ	https://dinhmy.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:54.833818+00	1477	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:54.834972+00	Cổng thông tin điện tử	14	2
6	Phường Long Xuyên	https://longxuyen.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:56.676215+00	3319	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:56.677609+00	Cổng thông tin điện tử	14	2
58	Xã Óc Eo	https://oceo.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:44.628135+00	1283	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:44.633063+00	Cổng thông tin điện tử	14	2
50	Xã Chợ Mới	https://chomoi.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.482969+00	137	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.498711+00	Cổng thông tin điện tử	14	2
96	Xã U Minh Thượng	https://uminhthuong.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.508304+00	156	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.511974+00	Cổng thông tin điện tử	14	2
68	Xã Hòn Nghệ	https://honnghe.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.515118+00	173	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.60304+00	Cổng thông tin điện tử	14	2
84	Xã Long Thạnh	https://longthanh.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.526502+00	183	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.607238+00	Cổng thông tin điện tử	14	2
37	Xã Bình Mỹ	https://binhmy.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.922575+00	280	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.924909+00	Cổng thông tin điện tử	14	2
65	Xã Vĩnh Điều	https://vinhdieu.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:43.500205+00	155	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:43.501391+00	Cổng thông tin điện tử	14	2
40	Xã Tri Tôn	https://triton.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:43.620887+00	276	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:43.622226+00	Cổng thông tin điện tử	14	2
52	Xã Cù Lao Giêng	https://culaogieng.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:44.649554+00	1305	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:44.65814+00	Cổng thông tin điện tử	14	2
18	Xã Mỹ Hòa Hưng	https://myhoahung.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:44.672299+00	1327	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:44.674569+00	Cổng thông tin điện tử	14	2
36	Xã Thạnh Mỹ Tây	https://thanhmytay.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:48.476412+00	113	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:48.479052+00	Cổng thông tin điện tử	14	2
43	Xã Ô Lâm	https://olam.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:54.772505+00	1417	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:54.773704+00	Cổng thông tin điện tử	14	2
51	Xã Long Điền	https://longdien.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:44.732831+00	1387	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:44.733881+00	Cổng thông tin điện tử	14	2
83	Xã Hòa Hưng	https://hoahung.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.497895+00	154	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.608356+00	Cổng thông tin điện tử	14	2
47	Xã Vĩnh An	https://vinhan.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.547908+00	202	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.621124+00	Cổng thông tin điện tử	14	2
24	Xã Vĩnh Xương	https://vinhxuong.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:44.654001+00	1309	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:44.658323+00	Cổng thông tin điện tử	14	2
60	Xã Vĩnh Trạch	https://vinhtrach.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.546537+00	194	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.548909+00	Cổng thông tin điện tử	14	2
28	Xã Chợ Vàm	https://chovam.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:55.643591+00	2287	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:55.646038+00	Cổng thông tin điện tử	14	2
102	Xã Vĩnh Thuận	https://vinhthuan.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:57.768168+00	4413	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:57.769154+00	Cổng thông tin điện tử	14	2
98	Xã Đông Hưng	https://donghung.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.462608+00	117	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.463987+00	Cổng thông tin điện tử	14	2
80	Xã Giồng Riềng	https://giongrieng.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:58.530832+00	180	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:58.532258+00	Cổng thông tin điện tử	14	2
38	Xã An Cư	https://ancu.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:49.602129+00	1239	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:49.603619+00	Cổng thông tin điện tử	14	2
105	Đặc khu Kiên Hải	https://kienhai.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.475519+00	130	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.47711+00	Cổng thông tin điện tử	14	2
97	Xã Tân Thạnh	https://tanthanh.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.483935+00	138	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.486414+00	Cổng thông tin điện tử	14	2
87	Xã Định Hòa	https://dinhhoa.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.489872+00	144	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.504732+00	Cổng thông tin điện tử	14	2
57	Xã Phú Hòa	https://phuhoa.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:46.18448+00	2838	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:46.198281+00	Cổng thông tin điện tử	14	2
89	Xã Vĩnh Tuy	https://vinhtuy.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.551988+00	205	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.621846+00	Cổng thông tin điện tử	14	2
101	Xã Vĩnh Bình	https://vinhbinh.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.490954+00	144	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.582195+00	Cổng thông tin điện tử	14	2
70	Xã Bình Sơn	https://binhson.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:54.524016+00	1168	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:54.526284+00	Cổng thông tin điện tử	14	2
88	Xã Vĩnh Hòa Hưng	https://vinhhoahung.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.478547+00	133	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.479638+00	Cổng thông tin điện tử	14	2
69	Xã Hòn Đất	https://hondat.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.538386+00	191	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.581463+00	Cổng thông tin điện tử	14	2
5	Phường Mỹ Thới	https://mythoi.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:48.469075+00	107	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:48.47026+00	Cổng thông tin điện tử	14	2
42	Xã Vĩnh Gia	https://vinhgia.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:55.215224+00	1860	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:55.220058+00	Cổng thông tin điện tử	14	2
74	Xã Tân Hiệp	https://tanhiep.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.4979+00	146	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.517008+00	Cổng thông tin điện tử	14	2
94	Xã An Minh	https://anminh.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.508125+00	156	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.527601+00	Cổng thông tin điện tử	14	2
16	Phường Tô Châu	https://tochau.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.542681+00	198	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.602954+00	Cổng thông tin điện tử	14	2
81	Xã Thạnh Hưng	https://thanhhung.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.51084+00	159	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.533793+00	Cổng thông tin điện tử	14	2
95	Xã Đông Hòa	https://donghoa.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.510671+00	158	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.535007+00	Cổng thông tin điện tử	14	2
73	Xã Mỹ Thuận	https://mythuan.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.507144+00	154	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.529441+00	Cổng thông tin điện tử	14	2
67	Xã Sơn Hải	https://sonhai.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.900527+00	278	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.901651+00	Cổng thông tin điện tử	14	2
33	Xã Châu Phú	https://chauphu.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:43.508865+00	162	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:43.509877+00	Cổng thông tin điện tử	14	2
104	Đặc khu Thổ Châu	https://thochau.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.510668+00	157	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.534909+00	Cổng thông tin điện tử	14	2
23	Xã Vĩnh Hậu	https://vinhhau.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:43.519976+00	174	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:43.521003+00	Cổng thông tin điện tử	14	2
53	Xã Nhơn Mỹ	https://nhonmy.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:43.523939+00	177	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:43.525219+00	Cổng thông tin điện tử	14	2
48	Xã Bình Hòa	https://binhhoa.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:38.553636+00	202	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:38.556242+00	Cổng thông tin điện tử	14	2
76	Xã Thạnh Đông	https://thanhdong.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.519589+00	172	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.607041+00	Cổng thông tin điện tử	14	2
75	Xã Tân Hội	https://tanhoi.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:43.662647+00	158	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:43.66395+00	Cổng thông tin điện tử	14	2
99	Xã Vân Khánh	https://vankhanh.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.50295+00	161	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.611081+00	Cổng thông tin điện tử	14	2
34	Xã Mỹ Đức	https://myduc.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.582471+00	235	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.636715+00	Cổng thông tin điện tử	14	2
49	Xã Vĩnh Hanh	https://vinhhanh.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.782882+00	237	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.786861+00	Cổng thông tin điện tử	14	2
77	Xã Châu Thành	https://chauthanh.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:38.824973+00	222	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:38.82924+00	Cổng thông tin điện tử	14	2
13	Phường Tịnh Biên	https://tinhbien.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:44.686819+00	1342	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:44.688177+00	Cổng thông tin điện tử	14	2
44	Xã Cô Tô	https://coto.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:57:44.75836+00	1412	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:57:44.759759+00	Cổng thông tin điện tử	14	2
103	Đặc khu Phú Quốc	https://phuquoc.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:28.464991+00	112	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:28.467502+00	Cổng thông tin điện tử	14	2
8	Phường Vĩnh Tế	https://vinhte.angiang.gov.vn	GET	200	60	10		t	t	up	2026-12-18 09:58:33.486037+00	141	200		2027-05-30 03:15:46+00	162	GlobalSign GCC R46 AlphaSSL CA 2025	1	2026-12-18 09:21:54.465151+00	2026-12-18 09:58:33.487177+00	Cổng thông tin điện tử	14	2
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, username, email, password_hash, role, created_at, updated_at) FROM stdin;
1	admin	admin@internal.local	$2a$10$3v/.owHIbHavnd5wkgEozeXULmRDR3PCRIHvtUxDRUrwr3RfS7JIO	admin	2026-12-18 08:11:28.216783+00	2026-12-18 08:11:28.216783+00
2	admin1	admin@gmail.com	$2a$10$0BMAkiN7KiKl6GzvV2LfOuDdTiamNPhMo3oG4P5jEi4tLKQw9vKde	member	2026-12-18 08:38:31.992435+00	2026-12-18 08:38:31.992435+00
\.


--
-- Name: check_results_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.check_results_id_seq', 4543, true);


--
-- Name: incidents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.incidents_id_seq', 7, true);


--
-- Name: monitor_groups_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.monitor_groups_id_seq', 2, true);


--
-- Name: monitors_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.monitors_id_seq', 105, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 2, true);


--
-- Name: check_results check_results_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.check_results
    ADD CONSTRAINT check_results_pkey PRIMARY KEY (id);


--
-- Name: incidents incidents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.incidents
    ADD CONSTRAINT incidents_pkey PRIMARY KEY (id);


--
-- Name: monitor_groups monitor_groups_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.monitor_groups
    ADD CONSTRAINT monitor_groups_pkey PRIMARY KEY (id);


--
-- Name: monitors monitors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.monitors
    ADD CONSTRAINT monitors_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: idx_check_results_checked_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_check_results_checked_at ON public.check_results USING btree (checked_at);


--
-- Name: idx_incidents_monitor_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_incidents_monitor_id ON public.incidents USING btree (monitor_id);


--
-- Name: idx_incidents_started_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_incidents_started_at ON public.incidents USING btree (started_at);


--
-- Name: idx_incidents_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_incidents_status ON public.incidents USING btree (status);


--
-- Name: idx_monitor_checked_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_monitor_checked_at ON public.check_results USING btree (monitor_id, checked_at DESC);


--
-- Name: idx_monitor_groups_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_monitor_groups_name ON public.monitor_groups USING btree (name);


--
-- Name: idx_monitor_groups_sort_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_monitor_groups_sort_order ON public.monitor_groups USING btree (sort_order);


--
-- Name: idx_monitors_group_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_monitors_group_id ON public.monitors USING btree (group_id);


--
-- Name: idx_monitors_group_name; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_monitors_group_name ON public.monitors USING btree (group_name);


--
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_users_email ON public.users USING btree (email);


--
-- Name: idx_users_username; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_users_username ON public.users USING btree (username);


--
-- Name: check_results fk_check_results_monitor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.check_results
    ADD CONSTRAINT fk_check_results_monitor FOREIGN KEY (monitor_id) REFERENCES public.monitors(id) ON DELETE CASCADE;


--
-- Name: incidents fk_incidents_monitor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.incidents
    ADD CONSTRAINT fk_incidents_monitor FOREIGN KEY (monitor_id) REFERENCES public.monitors(id) ON DELETE CASCADE;


--
-- Name: monitors fk_monitors_group; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.monitors
    ADD CONSTRAINT fk_monitors_group FOREIGN KEY (group_id) REFERENCES public.monitor_groups(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict XwMvb1NDnVVuaI7zX0zgr3yH5y3KoCn3Ub3mJ9jsy40J9hsVOsihHnpfbHIY9Jh

