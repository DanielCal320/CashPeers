--
-- PostgreSQL database dump
--

\restrict 0LAUizOuKPUJ55h8nELvBemdfSrm07KTxpU8aeES5yWouByLqVfE96h2buKwyGI

-- Dumped from database version 17.11
-- Dumped by pg_dump version 18.4

-- Started on 2026-11-30 12:57:01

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
-- TOC entry 4 (class 2615 OID 2200)
-- Name: public; Type: SCHEMA; Schema: -; Owner: pg_database_owner
--

CREATE SCHEMA public;


ALTER SCHEMA public OWNER TO pg_database_owner;

--
-- TOC entry 5027 (class 0 OID 0)
-- Dependencies: 4
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: pg_database_owner
--

COMMENT ON SCHEMA public IS 'standard public schema';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 222 (class 1259 OID 24742)
-- Name: cargas_archivos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cargas_archivos (
    id integer NOT NULL,
    empresa_id integer NOT NULL,
    nombre_archivo character varying(255) NOT NULL,
    tipo_archivo character varying(50) NOT NULL,
    fecha_carga character varying(30) NOT NULL,
    filas_leidas integer NOT NULL,
    filas_insertadas integer NOT NULL,
    filas_rechazadas integer NOT NULL
);


ALTER TABLE public.cargas_archivos OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 24741)
-- Name: cargas_archivos_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cargas_archivos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cargas_archivos_id_seq OWNER TO postgres;

--
-- TOC entry 5028 (class 0 OID 0)
-- Dependencies: 221
-- Name: cargas_archivos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cargas_archivos_id_seq OWNED BY public.cargas_archivos.id;


--
-- TOC entry 226 (class 1259 OID 24768)
-- Name: cuentas_bancarias; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cuentas_bancarias (
    id integer NOT NULL,
    empresa_id integer NOT NULL,
    nombre character varying(150) NOT NULL,
    numero character varying(100),
    banco character varying(150) NOT NULL,
    activa integer NOT NULL
);


ALTER TABLE public.cuentas_bancarias OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 24767)
-- Name: cuentas_bancarias_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cuentas_bancarias_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cuentas_bancarias_id_seq OWNER TO postgres;

--
-- TOC entry 5029 (class 0 OID 0)
-- Dependencies: 225
-- Name: cuentas_bancarias_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cuentas_bancarias_id_seq OWNED BY public.cuentas_bancarias.id;


--
-- TOC entry 218 (class 1259 OID 24721)
-- Name: empresas; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.empresas (
    id integer NOT NULL,
    nombre character varying(200) NOT NULL,
    nit character varying(50) NOT NULL
);


ALTER TABLE public.empresas OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 24720)
-- Name: empresas_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.empresas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.empresas_id_seq OWNER TO postgres;

--
-- TOC entry 5030 (class 0 OID 0)
-- Dependencies: 217
-- Name: empresas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.empresas_id_seq OWNED BY public.empresas.id;


--
-- TOC entry 236 (class 1259 OID 24865)
-- Name: errores_carga; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.errores_carga (
    id integer NOT NULL,
    carga_archivo_id integer NOT NULL,
    numero_fila integer NOT NULL,
    mensaje character varying(1000) NOT NULL
);


ALTER TABLE public.errores_carga OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 24864)
-- Name: errores_carga_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.errores_carga_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.errores_carga_id_seq OWNER TO postgres;

--
-- TOC entry 5031 (class 0 OID 0)
-- Dependencies: 235
-- Name: errores_carga_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.errores_carga_id_seq OWNED BY public.errores_carga.id;


--
-- TOC entry 228 (class 1259 OID 24782)
-- Name: facturas; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.facturas (
    id integer NOT NULL,
    empresa_id integer NOT NULL,
    tercero_id integer NOT NULL,
    numero_factura character varying(100) NOT NULL,
    fecha character varying(20) NOT NULL,
    valor_bruto character varying(50) NOT NULL,
    retenciones character varying(50),
    valor_neto character varying(50) NOT NULL,
    estado character varying(50) NOT NULL
);


ALTER TABLE public.facturas OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 24781)
-- Name: facturas_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.facturas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.facturas_id_seq OWNER TO postgres;

--
-- TOC entry 5032 (class 0 OID 0)
-- Dependencies: 227
-- Name: facturas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.facturas_id_seq OWNED BY public.facturas.id;


--
-- TOC entry 230 (class 1259 OID 24801)
-- Name: movimientos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.movimientos (
    id integer NOT NULL,
    empresa_id integer NOT NULL,
    cuenta_bancaria_id integer NOT NULL,
    fecha character varying(20) NOT NULL,
    descripcion character varying(500) NOT NULL,
    valor character varying(50) NOT NULL,
    tipo character varying(20) NOT NULL,
    referencia character varying(200),
    hash_dedupe character varying(200) NOT NULL
);


ALTER TABLE public.movimientos OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 24879)
-- Name: movimientos_facturas; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.movimientos_facturas (
    id integer NOT NULL,
    movimiento_id integer NOT NULL,
    factura_id integer NOT NULL,
    valor_aplicado character varying(50) NOT NULL
);


ALTER TABLE public.movimientos_facturas OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 24878)
-- Name: movimientos_facturas_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.movimientos_facturas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.movimientos_facturas_id_seq OWNER TO postgres;

--
-- TOC entry 5033 (class 0 OID 0)
-- Dependencies: 237
-- Name: movimientos_facturas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.movimientos_facturas_id_seq OWNED BY public.movimientos_facturas.id;


--
-- TOC entry 229 (class 1259 OID 24800)
-- Name: movimientos_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.movimientos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.movimientos_id_seq OWNER TO postgres;

--
-- TOC entry 5034 (class 0 OID 0)
-- Dependencies: 229
-- Name: movimientos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.movimientos_id_seq OWNED BY public.movimientos.id;


--
-- TOC entry 232 (class 1259 OID 24822)
-- Name: periodos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.periodos (
    id integer NOT NULL,
    empresa_id integer NOT NULL,
    cuenta_bancaria_id integer NOT NULL,
    anio integer NOT NULL,
    mes integer NOT NULL,
    saldo_inicial character varying(50) NOT NULL,
    saldo_final character varying(50) NOT NULL,
    estado character varying(20) NOT NULL
);


ALTER TABLE public.periodos OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 24821)
-- Name: periodos_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.periodos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.periodos_id_seq OWNER TO postgres;

--
-- TOC entry 5035 (class 0 OID 0)
-- Dependencies: 231
-- Name: periodos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.periodos_id_seq OWNED BY public.periodos.id;


--
-- TOC entry 234 (class 1259 OID 24841)
-- Name: reglas_identificacion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.reglas_identificacion (
    id integer NOT NULL,
    empresa_id integer NOT NULL,
    patron character varying(500) NOT NULL,
    tercero_id integer NOT NULL,
    usuario_id integer NOT NULL,
    activa integer NOT NULL
);


ALTER TABLE public.reglas_identificacion OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 24840)
-- Name: reglas_identificacion_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.reglas_identificacion_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.reglas_identificacion_id_seq OWNER TO postgres;

--
-- TOC entry 5036 (class 0 OID 0)
-- Dependencies: 233
-- Name: reglas_identificacion_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.reglas_identificacion_id_seq OWNED BY public.reglas_identificacion.id;


--
-- TOC entry 220 (class 1259 OID 24728)
-- Name: terceros; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.terceros (
    id integer NOT NULL,
    empresa_id integer NOT NULL,
    nit character varying(50) NOT NULL,
    nombre_legal character varying(200) NOT NULL
);


ALTER TABLE public.terceros OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 24727)
-- Name: terceros_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.terceros_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.terceros_id_seq OWNER TO postgres;

--
-- TOC entry 5037 (class 0 OID 0)
-- Dependencies: 219
-- Name: terceros_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.terceros_id_seq OWNED BY public.terceros.id;


--
-- TOC entry 224 (class 1259 OID 24754)
-- Name: usuarios; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuarios (
    id integer NOT NULL,
    empresa_id integer NOT NULL,
    username character varying(100) NOT NULL,
    password_hash character varying(255) NOT NULL,
    rol character varying(20) NOT NULL
);


ALTER TABLE public.usuarios OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 24753)
-- Name: usuarios_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.usuarios_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.usuarios_id_seq OWNER TO postgres;

--
-- TOC entry 5038 (class 0 OID 0)
-- Dependencies: 223
-- Name: usuarios_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.usuarios_id_seq OWNED BY public.usuarios.id;


--
-- TOC entry 4794 (class 2604 OID 24745)
-- Name: cargas_archivos id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cargas_archivos ALTER COLUMN id SET DEFAULT nextval('public.cargas_archivos_id_seq'::regclass);


--
-- TOC entry 4796 (class 2604 OID 24771)
-- Name: cuentas_bancarias id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cuentas_bancarias ALTER COLUMN id SET DEFAULT nextval('public.cuentas_bancarias_id_seq'::regclass);


--
-- TOC entry 4792 (class 2604 OID 24724)
-- Name: empresas id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.empresas ALTER COLUMN id SET DEFAULT nextval('public.empresas_id_seq'::regclass);


--
-- TOC entry 4801 (class 2604 OID 24868)
-- Name: errores_carga id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.errores_carga ALTER COLUMN id SET DEFAULT nextval('public.errores_carga_id_seq'::regclass);


--
-- TOC entry 4797 (class 2604 OID 24785)
-- Name: facturas id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.facturas ALTER COLUMN id SET DEFAULT nextval('public.facturas_id_seq'::regclass);


--
-- TOC entry 4798 (class 2604 OID 24804)
-- Name: movimientos id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos ALTER COLUMN id SET DEFAULT nextval('public.movimientos_id_seq'::regclass);


--
-- TOC entry 4802 (class 2604 OID 24882)
-- Name: movimientos_facturas id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_facturas ALTER COLUMN id SET DEFAULT nextval('public.movimientos_facturas_id_seq'::regclass);


--
-- TOC entry 4799 (class 2604 OID 24825)
-- Name: periodos id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.periodos ALTER COLUMN id SET DEFAULT nextval('public.periodos_id_seq'::regclass);


--
-- TOC entry 4800 (class 2604 OID 24844)
-- Name: reglas_identificacion id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reglas_identificacion ALTER COLUMN id SET DEFAULT nextval('public.reglas_identificacion_id_seq'::regclass);


--
-- TOC entry 4793 (class 2604 OID 24731)
-- Name: terceros id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.terceros ALTER COLUMN id SET DEFAULT nextval('public.terceros_id_seq'::regclass);


--
-- TOC entry 4795 (class 2604 OID 24757)
-- Name: usuarios id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios ALTER COLUMN id SET DEFAULT nextval('public.usuarios_id_seq'::regclass);


--
-- TOC entry 5005 (class 0 OID 24742)
-- Dependencies: 222
-- Data for Name: cargas_archivos; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cargas_archivos (id, empresa_id, nombre_archivo, tipo_archivo, fecha_carga, filas_leidas, filas_insertadas, filas_rechazadas) FROM stdin;
1	1	cashpeers_excel.xlsx	FACTURACION	2026-10-14 20:18:28	123	123	0
2	1	Historicodemovimientos.xls	BANCO	2026-10-27 16:46:40	141	139	2
3	1	Historicodemovimientos.xls	BANCO	2026-10-27 16:46:40	141	0	141
4	1	cashpeers_excel.xlsx	FACTURACION	2026-11-30 09:29:07	123	123	0
\.


--
-- TOC entry 5009 (class 0 OID 24768)
-- Dependencies: 226
-- Data for Name: cuentas_bancarias; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cuentas_bancarias (id, empresa_id, nombre, numero, banco, activa) FROM stdin;
1	1	Cuenta 0024	00130432000200000024	BBVA	1
\.


--
-- TOC entry 5001 (class 0 OID 24721)
-- Dependencies: 218
-- Data for Name: empresas; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.empresas (id, nombre, nit) FROM stdin;
1	DATAPEERS S.A.S	901450589
\.


--
-- TOC entry 5019 (class 0 OID 24865)
-- Dependencies: 236
-- Data for Name: errores_carga; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.errores_carga (id, carga_archivo_id, numero_fila, mensaje) FROM stdin;
\.


--
-- TOC entry 5011 (class 0 OID 24782)
-- Dependencies: 228
-- Data for Name: facturas; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.facturas (id, empresa_id, tercero_id, numero_factura, fecha, valor_bruto, retenciones, valor_neto, estado) FROM stdin;
1	1	1	FE194	9/1	1051000	0	1051000	Abierta
2	1	2	FE195	9/1	863509	0	863509	Abierta
3	1	3	FE196	9/1	863509	0	863509	Abierta
4	1	4	FE197	9/1	863509	0	863509	Abierta
5	1	5	FE198	9/1	863509	0	863509	Abierta
6	1	6	FE199	9/1	945900	0	945900	Abierta
7	1	7	FE200	9/1	1681600	0	1681600	Abierta
8	1	8	FE201	9/1	472950	0	472950	Abierta
9	1	9	FE202	9/1	472950	0	472950	Abierta
10	1	10	FE203	9/1	420400	0	420400	Abierta
11	1	11	FE204	9/1	420400	0	420400	Abierta
12	1	12	FE205	9/1	420400	0	420400	Abierta
13	1	13	FE206	9/1	840800	0	840800	Abierta
14	1	5	FE207	9/1	1681600	0	1681600	Abierta
15	1	14	FE208	9/1	420400	0	420400	Abierta
16	1	15	FE209	9/1	840800	0	840800	Abierta
17	1	6	FE210	9/1	945900	0	945900	Abierta
18	1	7	FE211	13/2	1681600	0	1681600	Abierta
19	1	8	FE212	13/2	830950	0	830950	Abierta
20	1	9	FE213	13/2	472950	0	472950	Abierta
21	1	10	FE214	13/2	420400	0	420400	Abierta
22	1	11	FE215	13/2	420400	0	420400	Abierta
23	1	12	FE216	13/2	420400	0	420400	Abierta
24	1	13	FE217	13/2	840800	0	840800	Abierta
25	1	5	FE218	13/2	1681600	0	1681600	Abierta
26	1	15	FE219	13/2	840800	0	840800	Abierta
27	1	6	FE220	13/2	945900	0	945900	Abierta
28	1	7	FE221	6/3	1681600	0	1681600	Abierta
29	1	8	FE222	6/3	651950	0	651950	Abierta
30	1	9	FE223	6/3	472950	0	472950	Abierta
31	1	10	FE224	6/3	420400	0	420400	Abierta
32	1	11	FE225	6/3	420400	0	420400	Abierta
33	1	12	FE226	6/3	420400	0	420400	Abierta
34	1	13	FE227	6/3	840800	0	840800	Abierta
35	1	5	FE228	6/3	1681600	0	1681600	Abierta
36	1	6	FE229	6/3	945900	0	945900	Abierta
37	1	15	FE230	6/3	840800	0	840800	Abierta
38	1	16	FE231	6/3	2000000	0	2380000	Abierta
39	1	7	FE232	10/4	1681600	0	1681600	Abierta
40	1	8	FE233	10/4	651950	0	651950	Abierta
41	1	9	FE234	10/4	472950	0	472950	Abierta
42	1	10	FE235	10/4	420400	0	420400	Abierta
43	1	11	FE236	10/4	420400	0	420400	Abierta
44	1	12	FE237	10/4	420400	0	420400	Abierta
45	1	13	FE238	10/4	840800	0	840800	Abierta
46	1	5	FE239	10/4	1681600	0	1681600	Abierta
47	1	6	FE240	10/4	945900	0	945900	Abierta
48	1	15	FE241	10/4	840800	0	840800	Abierta
49	1	17	FE242	13/4	2160000	0	2160000	Abierta
50	1	17	FE243	13/4	348000	0	348000	Abierta
51	1	18	FE244	13/4	1820000	0	1820000	Abierta
52	1	19	FE245	13/4	1820000	0	1820000	Abierta
53	1	20	FE246	13/4	3640000	0	3640000	Abierta
54	1	17	FE247	21/4	6000000	0	7140000	Abierta
55	1	8	FE248	8/5	651950	0	651950	Abierta
56	1	9	FE249	8/5	472950	0	472950	Abierta
57	1	10	FE250	8/5	420400	0	420400	Abierta
58	1	11	FE251	8/5	420400	0	420400	Abierta
59	1	12	FE252	8/5	420400	0	420400	Abierta
60	1	13	FE253	8/5	840800	0	840800	Abierta
61	1	5	FE254	8/5	1681600	0	1681600	Abierta
62	1	6	FE255	8/5	945900	0	945900	Abierta
63	1	17	FE256	8/5	2160000	0	2160000	Abierta
64	1	16	FE257	11/5	800000	0	800000	Abierta
65	1	17	FE258	8/5	681600	0	681600	Abierta
66	1	16	FE259	8/5	2000000	0	2380000	Abierta
67	1	10	FE260	8/5	3000000	0	3570000	Abierta
68	1	21	FE261	22/5	2700000	0	3213000	Abierta
69	1	22	FE262	4/6	2500000	0	2975000	Abierta
70	1	21	FE263	10/6	2700000	0	3213000	Abierta
71	1	8	FE264	10/6	579000	0	579000	Abierta
72	1	9	FE265	10/6	400000	0	400000	Abierta
73	1	10	FE266	10/6	420400	0	420400	Abierta
74	1	11	FE267	12/6	420400	0	420400	Abierta
75	1	12	FE268	12/6	420400	0	420400	Abierta
76	1	13	FE269	12/6	840800	0	840800	Abierta
77	1	5	FE270	12/6	1681600	0	1681600	Abierta
78	1	6	FE271	12/6	945900	0	945900	Abierta
79	1	17	FE272	12/6	2160000	0	2160000	Abierta
80	1	16	FE273	12/6	800000	0	800000	Abierta
81	1	23	FE274	12/6	879277	0	879277	Abierta
82	1	8	FE275	9/7	579000	0	579000	Abierta
83	1	9	FE276	9/7	400000	0	400000	Abierta
84	1	10	FE277	9/7	420400	0	420400	Abierta
85	1	11	FE278	9/7	420400	0	420400	Abierta
86	1	12	FE279	9/7	420400	0	420400	Abierta
87	1	13	FE280	9/7	840800	0	840800	Abierta
88	1	6	FE281	9/7	945900	0	945900	Abierta
89	1	17	FE282	9/7	2160000	0	2160000	Abierta
90	1	16	FE283	9/7	800000	0	800000	Abierta
91	1	23	FE284	9/7	879277	0	879277	Abierta
92	1	15	FE285	9/7	840800	0	840800	Abierta
93	1	17	FE286	10/7	251400	0	251400	Abierta
94	1	21	FE287	10/7	72000	0	72000	Abierta
95	1	24	FE288	16/7	800000	0	800000	Abierta
96	1	25	FE290	23/7	1800000	0	2142000	Abierta
97	1	26	FE291	23/7	3000000	0	3000000	Abierta
98	1	27	FE292	23/7	1675000	0	1675000	Abierta
99	1	26	FE293	31/7	2800000	0	2800000	Abierta
100	1	8	FE294	11/8	179000	0	179000	Abierta
101	1	10	FE295	11/8	420400	0	420400	Abierta
102	1	11	FE296	11/8	420400	0	420400	Abierta
103	1	12	FE297	11/8	420400	0	420400	Abierta
104	1	6	FE298	11/8	945900	0	945900	Abierta
105	1	17	FE299	11/8	2160000	0	2160000	Abierta
106	1	16	FE300	11/8	800000	0	800000	Abierta
107	1	15	FE301	11/8	840800	0	840800	Abierta
108	1	24	FE302	11/8	800000	0	800000	Abierta
109	1	27	FE303	11/8	1675000	0	1675000	Abierta
110	1	27	FE304	24/8	1675000	0	1675000	Abierta
111	1	26	FE305	25/8	4200000	0	4200000	Abierta
112	1	26	FE306	1/9	7000000	0	7000000	Abierta
113	1	16	FE307	1/9	800000	0	800000	Abierta
114	1	17	FE308	1/9	2160000	0	2160000	Abierta
115	1	6	FE309	1/9	945900	0	945900	Abierta
116	1	10	FE310	1/9	800000	0	800000	Abierta
117	1	11	FE311	1/9	420400	0	420400	Abierta
118	1	12	FE312	1/9	420400	0	420400	Abierta
119	1	24	FE313	1/9	800000	0	800000	Abierta
120	1	27	FE314	1/9	1675000	0	1675000	Abierta
121	1	8	FE315	1/9	179000	0	179000	Abierta
122	1	25	FE316	1/9	364800	0	364800	Abierta
123	1	21	FE317	9/9	1700000	0	2023000	Abierta
\.


--
-- TOC entry 5013 (class 0 OID 24801)
-- Dependencies: 230
-- Data for Name: movimientos; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.movimientos (id, empresa_id, cuenta_bancaria_id, fecha, descripcion, valor, tipo, referencia, hash_dedupe) FROM stdin;
1	1	1	08-09-2026	ABONO INTERESES GANADOS	4	CRÉDITO	000003494	42faf5fd8b770a25693925198939bc068027b53d6ce94e0e7c5999d056d17b0a
2	1	1	09-09-2026	Microsoft-G182662	358	DÉBITO	000003495	2bb4ae0977efdff738c305186cd46ab33c5d500421294a3ec3cdf4f284633278
3	1	1	09-09-2026	Microsoft-G182662	89393.22	DÉBITO	000003496	9edffaca0574d6022eaa6acdb5a4c9b6fe3febb48d321cfe4f13fcc988fc8ebd
4	1	1	09-09-2026	LANGCHAIN LANGSMI	491	DÉBITO	000003497	268a67fd1e1e21813b923cb8cd528a4a10bd4012544dd406b15a443065c02bbd
5	1	1	09-09-2026	LANGCHAIN LANGSMI	122707.77	DÉBITO	000003498	b4936d9963526f41fe05b7f057b4cff1298f3e65032b00c5ee26d093bd534a05
6	1	1	09-09-2026	TEMU COM	353	DÉBITO	000003499	135e31dc45213eb7066bee52a7c5b57eb248d38300ff3af11b82154e897a11e0
7	1	1	09-09-2026	TEMU COM	88178	DÉBITO	000003500	367429a82e275ff5b753c194273c8e4cbbdc15dde163e5df90d6b3f5cf231735
8	1	1	09-09-2026	TEMU COM	153	DÉBITO	000003501	67a47b6a32c96c77bd6dc3f41998c42f4a4228b32396525decf100c65e7e8777
9	1	1	09-09-2026	TEMU COM	38368	DÉBITO	000003502	25d70a8fc4596b95003507ff601296de3cf72afde3c8531d316ad406f64b57bc
10	1	1	09-09-2026	TEMU COM	148	DÉBITO	000003503	1dc6f5d1fe29ef875d4f6eeffcc385ba7fb770cf2279897d2864d9fc3d2d6581
11	1	1	09-09-2026	TEMU COM	37037	DÉBITO	000003504	98ff6a11d690818fcbaac59a8edfe4ea395d4ae902a927cda6702f49cbdb24a0
12	1	1	09-09-2026	TEMU COM	134	DÉBITO	000003505	6e878ba04f630f7ce211f7fc0b17363f75983710923d1549936acfb96866ca14
13	1	1	09-09-2026	TEMU COM	33525	DÉBITO	000003506	f80aa09972b56e6d35843dacce80830fd0e8392fd300a90b1c812f11f5f6f717
14	1	1	09-09-2026	TEMU COM	129	DÉBITO	000003507	1ce474166329abfb5c5eed6b5096b6847bd660f4097f35f28e33156833ee5785
15	1	1	09-09-2026	TEMU COM	32282	DÉBITO	000003508	8c570b90222189c87eb0a79129ee04612246c7645b5b3e1522e9dae5c6b5663d
16	1	1	09-09-2026	TEMU COM	489	DÉBITO	000003509	64bb7cde17b79169f01f4db512b20676aa895fca1d418ba3e88b4a778479579b
17	1	1	09-09-2026	TEMU COM	122215	DÉBITO	000003510	4c1609b37918de0d2a45f4ee5d27b8c4620f4de6f4b18b32fa79bd409d1fbf45
18	1	1	09-09-2026	TEMU COM	144	DÉBITO	000003511	dba89368cd08ee46729aa47e28699db86802d3898db1207da2bb1877a12cb5e4
19	1	1	09-09-2026	TEMU COM	35967	DÉBITO	000003512	5e6a4baff2adf3f63030fbee3cf7cf6b19a4d72fe4ecb8d38c469514d8285c18
20	1	1	09-09-2026	ABONO INTERESES GANADOS	4	CRÉDITO	000003513	61ecf69a935de608acec05d229d4b527ab0ff3845c5f00c41859366250d8a8cd
21	1	1	10-09-2026	ZAPSIGN	498	DÉBITO	000003514	f1b65b1852b3df4b12262d86f15670866025a90ac7ddaecd5a933942a8170585
22	1	1	10-09-2026	ZAPSIGN	124385.14	DÉBITO	000003515	046341d47ceda0ad4195cc6039a70e1235345562ffe180a4cd1f376bbb8df30e
23	1	1	10-09-2026	ABONO INTERESES GANADOS	4	CRÉDITO	000003516	ac22a44f89e59305876d343a818167423fd2f1038f0227cf1e300437fe668ea0
24	1	1	11-09-2026	ABONO INTERESES GANADOS	12	CRÉDITO	000003517	fd2291e925467648152523d67b45ac17d73f91d94b976995c248553ce236284d
25	1	1	12-09-2026	FRAMER.COM	511	DÉBITO	000003518	8a232628f69582a73ae83aa4279b23e5403080ae48e1e380362bde7708d1642f
26	1	1	12-09-2026	FRAMER.COM	127637.01	DÉBITO	000003519	64cb11c4245e87a299fe6111e726f896fa78df9ea2efa7cf84ef007db7e6dd08
27	1	1	12-09-2026	TEMU COM	1187	DÉBITO	000003520	11c0bad3ed22a57216ad9d092ab0df780bae15251636041917da89dce4caf367
28	1	1	12-09-2026	TEMU COM	296651	DÉBITO	000003521	9c0df5128bfe8a7573e7be5a5f8a4ccd596d005dc0c11cf765c312603a4f9359
29	1	1	12-09-2026	FARMATODO LA FLOR	76	DÉBITO	000003522	e6acded2ad0e270f6a0b825e1561be5eec450dab7de49b784c4488e8d6547455
30	1	1	12-09-2026	FARMATODO LA FLOR	18950	DÉBITO	000003523	ab861cd447bf281baa168ae14413274a03d894868c5faf5d4e0f421295925618
31	1	1	14-09-2026	IMP. DECRETO	74	DÉBITO	000003524	dedd41c9d457e7f90acd955114ad20701d6dcdd44a8405edad2d84bba1cb4049
32	1	1	14-09-2026	CUOTA TARJ DEB	18390	DÉBITO	000003525	3c7f9c7b49cdc3a4f45bf7776c17c35e72d12ac59b2611621022f9a0ed570693
33	1	1	14-09-2026	CARGO PAGO PSE	1009	DÉBITO	000003526	5273fc4390a3f5f986b7fdcb3be7948323b99d5c0cb558662e4c7c7d5ff939be
34	1	1	14-09-2026	CARGO PAGO PSE	252163	DÉBITO	000003527	6c83db4e5837231049fbd1350c25d9dfba027114a28964941a5d28ff17194ce6
35	1	1	14-09-2026	Microsoft-G184961	61	DÉBITO	000003528	15cdeaa3ca1970c95f7674ba1ab6f73e36f2a199090bbe67441ee0844f609d36
36	1	1	14-09-2026	Microsoft-G184961	15174.57	DÉBITO	000003529	3be3b03cc0ab8f6a8edcdd7f3c701a6158e46f37641a7ddaef4f6f92f0bd9d90
37	1	1	14-09-2026	ABONO INTERESES GANADOS	4	CRÉDITO	000003530	e5cac24c97b19aa69aa339f471983c8cf169a68d90206ffa58caaf1c1d94322d
38	1	1	15-09-2026	GODADDY#703201228	759	DÉBITO	000003531	8ee3884c24bcf1fab186e922a06daefdda04b37924cb490b131e02217ef01325
39	1	1	15-09-2026	GODADDY#703201228	189650.47	DÉBITO	000003532	d16f2a0825e04197ad6be577abebddd81b2e7fe95cc0170e337377bcff956a2a
40	1	1	15-09-2026	DISP.CAJ.BCO  075506	400	DÉBITO	000003533	c4a8d53737fcdca7098ce133d78314bccf1bbec1eab5f437eae82d8678aefe4d
41	1	1	15-09-2026	DISP.CAJ.BCO  075506	100000	DÉBITO	000003534	e3e60c900cd66ec99f466728104b9819e5d9d7324ce3625ad6321e3421b7c8fa
42	1	1	15-09-2026	EDIFICIO CENTRO C	48	DÉBITO	000003535	34b6c7f28c70b437d187c5629c5a3e56d78530d9132c195bc3a31280f4c683c9
43	1	1	15-09-2026	EDIFICIO CENTRO C	12000	DÉBITO	000003536	fd6e3a6bdfa45eef29ca66d09c02a2637b8873be3ecd0b0c3675192c97c111ae
44	1	1	15-09-2026	CENTRO MEDICO ANG	3200	DÉBITO	000003537	f3c93bbea7fdedbf566077cc6889de5c02fcb1dfeadc798d57d46b4a8a740931
45	1	1	15-09-2026	CENTRO MEDICO ANG	800000	DÉBITO	000003538	6499b9419b17aa9bc03c49b79d5acf9bbf23ebb1bdb828f9b865465b1a1d62d3
46	1	1	15-09-2026	R05TERA COLECTIV000710069	2084400	CRÉDITO	000003539	f8518b7be6e2e9a5f9322d6f74d9118e26328694ab639f8737ae9fc07e77e489
47	1	1	15-09-2026	MSFT * E05010DJN4	77	DÉBITO	000003540	f249cf951609e6bfa96427a3831edc08a927868e8ab4a4b8bb9ad6db9b2d9547
48	1	1	15-09-2026	MSFT * E05010DJN4	19196.81	DÉBITO	000003541	7238956e334e6759f32ceed88ecd42db19d5590b3e290fed29696a3f199f94a7
49	1	1	15-09-2026	FARMATODO LA FLOR	336	DÉBITO	000003542	d181b3a23682ac0fa61e29f2747913d5ea5fb499c2eb53eebaf9d745b01607af
50	1	1	15-09-2026	FARMATODO LA FLOR	84028	DÉBITO	000003543	6ab8c575f298acb174e6c543f18b7b049d858c0cb69c460148c137df4179d330
51	1	1	15-09-2026	ABONO INTERESES GANADOS	4	CRÉDITO	000003544	5ef1e665b372b2be47a3f0d8692c7e022b475fc48d7b51ef55b15341d3f25789
52	1	1	16-09-2026	00230875  N03RA COMISION	33	DÉBITO	000003545	6fc58b4f3325190ab107e82003ba4f6885dd83df45d6a3452b349b833f0b2122
53	1	1	16-09-2026	00230875  N03RA COMISION	8350	DÉBITO	000003546	aff3f15feacec0a670148c12224d128fe67e62a0cdf79adb06482e8a610790ac
54	1	1	16-09-2026	00230875  N03RO IMPUESTO	6	DÉBITO	000003547	1c9804fd50a7fda5531ad837fce6370f0e87c5b3c875d103094026361e7e7b7f
55	1	1	16-09-2026	00230875  N03RO IMPUESTO	1587	DÉBITO	000003548	ce932eb00fb706ea26f0f1e4cf45e985ce84bb6391510624a9d5bca9a08f5996
56	1	1	16-09-2026	00230875  N0330875  C0017	1000	DÉBITO	000003549	9b429b3035d3c8a1351c8c67efaf9c47dcf9cb892b690fc7d5b1dbadf57acc1d
57	1	1	16-09-2026	00230875  N0330875  C0017	250000	DÉBITO	000003550	76ed1d86ebe5a1dfbe4376d1811029b7b4d30fa5b3f805f2ff1717ce12756735
58	1	1	16-09-2026	CINEPOLIS PLAZA M	170	DÉBITO	000003551	f660a36767367e17096d243dc4c9e06dfcbd0cc8d94090f4c10c9e2742e18207
59	1	1	16-09-2026	CINEPOLIS PLAZA M	42500	DÉBITO	000003552	134dab150b8e5102c4884cbd3971636996415963801141751fd632b5124315e3
60	1	1	16-09-2026	ABONO INTERESES GANADOS	4	CRÉDITO	000003553	bfdc8d6923b81937d16b34b82dbb823edebeae8be0dc881404ee23552f5617b9
61	1	1	17-09-2026	CURSOR, AI POWERE	261	DÉBITO	000003554	a42a8159bd6598c2f76ec18730bc54e2b090dca29fd5db355b23e4d3231084c2
62	1	1	17-09-2026	CURSOR, AI POWERE	65324.99	DÉBITO	000003555	3a7fb28452bdc7c489b17696ed02806bedaea25aab7585e2c3e0bae882415843
63	1	1	17-09-2026	HIGGSFIELD INC.	641	DÉBITO	000003558	986feb19db9af21ec476e230c4a7fd80170301d645ad83ece6fb36fffd56bf9b
64	1	1	17-09-2026	HIGGSFIELD INC.	160370.59	DÉBITO	000003559	d02ab8ecb963ef1bc72b0a53aca06a22279e8201233b336469586ce40f0f5136
65	1	1	17-09-2026	ABONO INTERESES GANADOS	4	CRÉDITO	000003560	436e7cda0da4cbf505803d738c028ebe9c5da57e4ce1db030bcadade212d2a8c
66	1	1	18-09-2026	00230875  N09RA COMISION	33	DÉBITO	000003561	631c3bf657861dfe3eb463a588e716f4425283a5964b0f9d53fcd8cb79b3a4b0
67	1	1	18-09-2026	00230875  N09RA COMISION	8350	DÉBITO	000003562	be299fb00f76a30dc39c50330001f10978380003dac6ba05a9acf74caa799ba3
68	1	1	18-09-2026	00230875  N09RO IMPUESTO	6	DÉBITO	000003563	8a65aecfd9d8c1bc300aa3f0c61adef526406321736ddce87f5decb54f54e832
69	1	1	18-09-2026	00230875  N09RO IMPUESTO	1587	DÉBITO	000003564	51844681b4b90ac137dcb0602f4fa115feed7ded17576cb9776973b5c87fb61e
70	1	1	18-09-2026	00230875  N0930875  C0017	2400	DÉBITO	000003565	718a978e9b1b9a77e5d47a583817375334299e835f27692d6d70759acd0b5c70
71	1	1	18-09-2026	00230875  N0930875  C0017	600000	DÉBITO	000003566	f5874b9a57ed935d3818a19f7f0997eca8b0bc6960e3319b34621f282b7bb72f
72	1	1	18-09-2026	R03STRUCTORA URB000710069	405686	CRÉDITO	000003567	b4ef2b436a7b12cc8a4b6ab9ac78d1c6257c045f541c6abfa6afb15676493ece
73	1	1	18-09-2026	R05ERSIONES LA M000710069	405686	CRÉDITO	000003568	587460138e5d2be7cbfdb432ab412a27334eb93df5fbc4da4d08621a9017c55d
74	1	1	18-09-2026	ABONO INTERESES GANADOS	12	CRÉDITO	000003569	07bf8654a2cf78ef360874d90796c417c4134e8a8f8a74f896ffd2c9c35a4d93
75	1	1	19-09-2026	SPAGO BISTRONOMIA	348	DÉBITO	000003570	2cd53f43b87255872f7ab57444b36c0b8bc8739ec81d7377b0b5a51171cef2cb
76	1	1	19-09-2026	SPAGO BISTRONOMIA	86900	DÉBITO	000003571	c66d8769dc723b658362b1eeaa7bb73dfcf1ae5751936a4786665ede7e13caa3
77	1	1	20-09-2026	SUPERMERCADO EL A	138	DÉBITO	000003572	50ae822a768e678f58258bf43f5538605158547758d1c322b7b8afb9add8538e
78	1	1	20-09-2026	SUPERMERCADO EL A	34600	DÉBITO	000003573	42d66b6cfd4287256e77c026531dc83911e7d338d9e9cbed41cc48a740f1b535
79	1	1	21-09-2026	R01ZU INMOBILIAR000710069	405686	CRÉDITO	000003574	e137a0b586ebbb65e80bc5be74f37070fa1e0ec4b6d9040eb89b4b474678cb0c
80	1	1	21-09-2026	CARGO PAGO PSE	564	DÉBITO	000003575	82772f793946db0fa4ce2e390edf4b4e0f9795a30da07a9739ca1a16ac19cd06
81	1	1	21-09-2026	CARGO PAGO PSE	141000	DÉBITO	000003576	2a5f4b6bfc119614bc9dd0b8ad0f188c2e7fcfaed0f4270009f965b3627f5bf4
82	1	1	21-09-2026	CARGO PAGO PSE	11172	DÉBITO	000003577	11847aec0863deb513517bcf9f66d4cd1766b2a31d662f74c706ffb043d0f34e
83	1	1	21-09-2026	CARGO PAGO PSE	2793000	DÉBITO	000003578	7012401597f6cd8d8645283d22b4482a219679dd1b82c3e66b7a8f963c71d37b
84	1	1	21-09-2026	CARGO PAGO PSE	2952	DÉBITO	000003579	3d694fb1b8a2b624ffeb4c950872d9dbf7fe83f87b831490031f7ac746a15107
85	1	1	21-09-2026	CARGO PAGO PSE	738000	DÉBITO	000003580	8b454920599a02f2897185f6307c3aee58bd0a8c2411143ab87158f569cd7711
86	1	1	21-09-2026	ABONO INTERESES GANADOS	3	CRÉDITO	000003581	963a3526d9c766e72a40ef11d942d4560572ec31cb0935eb4465ab4f8c6995d0
87	1	1	22-09-2026	AIRBNB * HM4XQ4TT	3620	DÉBITO	000003582	dc7219e52633a32db255ec984d4b0b02653c98f5747ed9df45c127184622b44f
88	1	1	22-09-2026	AIRBNB * HM4XQ4TT	905000	DÉBITO	000003583	9a6cc1a41dd8b7a674311a75a77eb74b5d02fcba922d1c51ab4ef80ef96b6f22
89	1	1	22-09-2026	ABONO INTERESES GANADOS	2	CRÉDITO	000003584	5b2e3ca907f4425fd7b44a31b46aac8230cb8424f08569caf632d99cae49f1b4
90	1	1	23-09-2026	ABONO INTERESES GANADOS	2	CRÉDITO	000003585	cb85ade88cfa837b438d73a10ed7f04036cf774c78733459215da20931f673c7
91	1	1	24-09-2026	OPENAI	133	DÉBITO	000003586	89dea96123c170698affd78988db669b8fc71e077aefbdea9a5d0f69ac8ae7ea
92	1	1	24-09-2026	OPENAI	33281.2	DÉBITO	000003587	7ab3937354917d574f201601259cbebae28f8b6ba437f0c1122186483d208058
93	1	1	24-09-2026	SUPERMERCADO EL A	237	DÉBITO	000003588	84a53f8d6ef722e4f9a94bb9d3d0bc0c5073aeb3807be2ed48b8ee1f9a99349b
94	1	1	24-09-2026	SUPERMERCADO EL A	59358	DÉBITO	000003589	dabe3ca7a71e6959bc7a843fe99199b89307b5e35145b1d0a4b7af91a28e35bb
95	1	1	24-09-2026	CARGO PAGO PSE	2506	DÉBITO	000003590	8abeb40b8a7ea706f33e49d3d9874ae063c806147269638bd6e633486397f996
96	1	1	24-09-2026	CARGO PAGO PSE	626594.06	DÉBITO	000003591	205e652f20a524f574151a6e20931dab39d6415b37d9b61d15bd0cf4d7bda9cc
97	1	1	24-09-2026	ABONO INTERESES GANADOS	2	CRÉDITO	000003592	6bd27a66eefda0b544d4e5046b37253e2a6b6f694cc762a256729cb191c67b53
98	1	1	25-09-2026	FARMATODO LA FLOR	133	DÉBITO	000003593	e101033e481c1a7149561d42b31b38bbf8cca7a81ceca103f03830287b734c85
99	1	1	25-09-2026	FARMATODO LA FLOR	33350	DÉBITO	000003594	f16caef710330f85381bae19e0ac91aa6e33b550f31489d44d670dd7aa0a4800
100	1	1	25-09-2026	ANIMALS CLUB MANI	132	DÉBITO	000003595	41484a9829dc935d0dccfb35d9b25a6e632a8d7da7faf46e3b06a5a8f7528670
101	1	1	25-09-2026	ANIMALS CLUB MANI	32900	DÉBITO	000003596	6930c2d85bc09d027979c87aac29cc685b3ac99ec8dd8eb7105a86d9b9fa70e7
102	1	1	25-09-2026	R05TERA COLECTIV000710069	2084400	CRÉDITO	000003597	dd13e6d75dcbe58c39b57ffc4bb99c098824ba6c9798d533abd42ab5243bfece
103	1	1	25-09-2026	SUPERMERCADO EL A	475	DÉBITO	000003598	103fcd9e0bd618d1bcd62a76142d5846d9607f9e9c2ffcdd7aeacc2f8269baff
104	1	1	25-09-2026	SUPERMERCADO EL A	118764	DÉBITO	000003599	0908aecfbee0b4fc568fc0a1c6e515311645ea93a8bdfb4b4420e8792f8b750d
105	1	1	25-09-2026	ABONO INTERESES GANADOS	9	CRÉDITO	000003600	bbf058e4d1d0c1d22be4d5038cb6b19896d08986adc16e3f5e3c7f99945ae406
106	1	1	26-09-2026	RESTAURANTE DONDE	520	DÉBITO	000003601	9b0171feb10ff011477c1a0fb28ef6f1b95f633cea90cee26a47167edfe4e082
107	1	1	26-09-2026	RESTAURANTE DONDE	130000	DÉBITO	000003602	6e5ba12f4fd7b97009496d4d1aa9146acd11ff07e8130c0735478e3633e91562
108	1	1	26-09-2026	DEL CAMPO SUPERMA	198	DÉBITO	000003603	7a86017f216da84ce2d4c7119e4c8b2a005fcdfeb17feba96e01397bbb05e161
109	1	1	26-09-2026	DEL CAMPO SUPERMA	49530	DÉBITO	000003604	ce33bf543f9d28825fe238fb759398b7bd1b0c908733654703b4296501f04eb0
110	1	1	27-09-2026	SUPERMERCADO EL A	595	DÉBITO	000003605	8e504ce751423efb637254920dad6fc45dab5667ddc304e18489e715afa3a15e
111	1	1	27-09-2026	SUPERMERCADO EL A	148638	DÉBITO	000003606	0335fc6369e7219483d267807f7716ad4dd5d1ff858657b99d6183e8b34191c4
112	1	1	28-09-2026	COMCEL CAV SAC MA	367	DÉBITO	000003607	91f5aa42ca30d85b445f4ba33def501a21e2a5481361fcc0b562d064e5f4c9c1
113	1	1	28-09-2026	COMCEL CAV SAC MA	91629	DÉBITO	000003608	db9b01d29ee6ec750baecc8c3c81cbf1a8fd326f0a2b4ce2143d27f679ee3e81
114	1	1	28-09-2026	COMCEL CAV SAC MA	291	DÉBITO	000003609	4533859d6511a9c3ead13c12f17a81de5c6fe773eff5075cc67234caf9deca64
115	1	1	28-09-2026	COMCEL CAV SAC MA	72660	DÉBITO	000003610	39335bbab6e3cd3101a0f2d7576240621a51b8152a7f5c4f2e46a7887b6698cf
116	1	1	28-09-2026	EDIFICIO CENTRO C	32	DÉBITO	000003611	a3185132074a8bb3cc8790864c25a79ceedb9c97314e3fc70b94f400d4e2c05f
117	1	1	28-09-2026	EDIFICIO CENTRO C	8000	DÉBITO	000003612	998562c97075d04a871e6420a05b77d5976673b23ba99eadbad3aed64ca5198e
118	1	1	28-09-2026	BOLD SA*teckel	235	DÉBITO	000003613	6d3af9ec977a466676aa253889074173f1703a14491de0bc9f00557631e3200d
119	1	1	28-09-2026	BOLD SA*teckel	58800	DÉBITO	000003614	0d6c5ff8229ec662df052b03efd41b7578f017b18dbb4923528a4ce10c00b510
120	1	1	28-09-2026	AIRBNB * HM4XQ4TT	3620	DÉBITO	000003615	04472a3f2550b81f33e80e9ac578c59acf06101b5e6d3cc1756977736caa5828
121	1	1	28-09-2026	AIRBNB * HM4XQ4TT	905000	DÉBITO	000003616	194ad06034759c7606b198b539ca7cdd90e3add57fdca25dd36a3b8b359fcdb5
122	1	1	28-09-2026	COBRO COMISION BBVA NETCA	369	DÉBITO	000003617	c70a3329a3bc99fc88b1718c7e7761cef3b5ad2c6eb7065fa4a4944d4f84c88e
123	1	1	28-09-2026	COBRO COMISION BBVA NETCA	92210	DÉBITO	000003618	2686fb55b051dd32c7c78f1ed43ab2f92336bc36df50eda39a3bf50440bede59
124	1	1	28-09-2026	COBRO IVA COMISION BBVA N	70	DÉBITO	000003619	b8164947c82461924026d9cecd32155b6df787eb577746ccbada7e7d451463e6
125	1	1	28-09-2026	COBRO IVA COMISION BBVA N	17520	DÉBITO	000003620	dc75d586fffd5b6bbb8284c38fe376f30a733ecb9afbf32f75df7d095b37f1b6
126	1	1	28-09-2026	ABONO INTERESES GANADOS	3	CRÉDITO	000003621	dd51c9b9b264c8f5e7253080d4340153466f53551f2c11a7fc1b2659fdd32be5
127	1	1	29-09-2026	COMERCIAL CALDAS	747	DÉBITO	000003622	c680514b319616bddfcc96d9edd46526e59b41d79eb40aeb86ab36bc97a5b497
128	1	1	29-09-2026	COMERCIAL CALDAS	186822	DÉBITO	000003623	4f5aab8c2e1cbfc570157693f56169e4e3b44fe16b96c0e84cf98788973afd9e
129	1	1	29-09-2026	TIENDA D1 VILLAMA	476	DÉBITO	000003624	562a14d5b8f029bbb41c311efe3280aa647801a61e56cb0ffda691ab293f01d8
130	1	1	29-09-2026	TIENDA D1 VILLAMA	119110	DÉBITO	000003625	5b3dac55792e13475bd273f007a7b799094b3537130b6e959c9feaa767d251e6
131	1	1	29-09-2026	ABONO INTERESES GANADOS	2	CRÉDITO	000003626	880f96ca6dff814ccefd6175e317b0f01605da46e240ef3ec49207c71174a6df
132	1	1	30-09-2026	CARGO PAGO PSE	48	DÉBITO	000003627	04671805dae2c277507af76c0612fcf6d7cb2a399ce1d70097110b384905dbdb
133	1	1	30-09-2026	CARGO PAGO PSE	12100	DÉBITO	000003628	185524e57e5d3a3d5368b5432324e9bed3d1efef5b7d755045ea094ae3d951cd
134	1	1	30-09-2026	CARGO PAGO PSE	18919	DÉBITO	000003629	59d266533ba0c21d428ce9f966ee189b25ee28460c2efb690bfe5c0307785d73
135	1	1	30-09-2026	CARGO PAGO PSE	4729766	DÉBITO	000003630	547d50d4927be69d9ac5f99b1bccd941de56f3d550372ddb68418b024a9f38be
136	1	1	30-09-2026	GODADDY#703534261	717	DÉBITO	000003631	f7acfe40bb71d9103de8c25f8b5e77888dae2a8a19f93a8faf8d96238bb0a72a
137	1	1	30-09-2026	GODADDY#703534261	179197.8	DÉBITO	000003632	2432d74b2e1237a4650c26d68c8cf314290f522340346f873740d8cd9282f745
138	1	1	30-09-2026	CARGO PAGO PSE	7327	DÉBITO	000003633	dfcd04e9c9c1c483776b1b59794159bfe800c6f9b63b4e016acb656a03d3b132
139	1	1	30-09-2026	CARGO PAGO PSE	1831714	DÉBITO	000003634	7aaed956400e3b2f9aa98919d155a38857b14d27d80ea17a2ab7035122380682
\.


--
-- TOC entry 5021 (class 0 OID 24879)
-- Dependencies: 238
-- Data for Name: movimientos_facturas; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.movimientos_facturas (id, movimiento_id, factura_id, valor_aplicado) FROM stdin;
\.


--
-- TOC entry 5015 (class 0 OID 24822)
-- Dependencies: 232
-- Data for Name: periodos; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.periodos (id, empresa_id, cuenta_bancaria_id, anio, mes, saldo_inicial, saldo_final, estado) FROM stdin;
\.


--
-- TOC entry 5017 (class 0 OID 24841)
-- Dependencies: 234
-- Data for Name: reglas_identificacion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.reglas_identificacion (id, empresa_id, patron, tercero_id, usuario_id, activa) FROM stdin;
\.


--
-- TOC entry 5003 (class 0 OID 24728)
-- Dependencies: 220
-- Data for Name: terceros; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.terceros (id, empresa_id, nit, nombre_legal) FROM stdin;
1	1	890803025	Camacol Regional
2	1	900984243	INVERSIONES
3	1	901394465	EL EDEN
4	1	900896782	INVERSIONES
5	1	900827487	Constructora
6	1	800215370	Perfek
7	1	816001249	Asul S.A.S
8	1	900534488	Trujillo Gutierrez &
9	1	901813432	Promotora la
10	1	900018934	CONSTRUCTORA
11	1	810004405	Inversiones La
12	1	901884591	Mizzu Inmobiliaria
13	1	901360990	Desarrollos
14	1	900098143	ORGANIZACION
15	1	900422831	ARQ Project S.A.S
16	1	900894005	QUICK TICKET
17	1	810002455	Construcciones
18	1	901519845	Las Camelias
19	1	901571869	Montevilla
20	1	900087656	Linares
21	1	890911625	Avicola Nacional
22	1	891702877	CONSTRUCTORA
23	1	900931035	CVG SEGURIDAD
24	1	890501357	Viviendas y
25	1	902022225	QUATRUM S.A.S.
26	1	890801042	Camara de
27	1	900082077	Constructora JYP  
\.


--
-- TOC entry 5007 (class 0 OID 24754)
-- Dependencies: 224
-- Data for Name: usuarios; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.usuarios (id, empresa_id, username, password_hash, rol) FROM stdin;
\.


--
-- TOC entry 5039 (class 0 OID 0)
-- Dependencies: 221
-- Name: cargas_archivos_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cargas_archivos_id_seq', 4, true);


--
-- TOC entry 5040 (class 0 OID 0)
-- Dependencies: 225
-- Name: cuentas_bancarias_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cuentas_bancarias_id_seq', 1, true);


--
-- TOC entry 5041 (class 0 OID 0)
-- Dependencies: 217
-- Name: empresas_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.empresas_id_seq', 1, true);


--
-- TOC entry 5042 (class 0 OID 0)
-- Dependencies: 235
-- Name: errores_carga_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.errores_carga_id_seq', 1, false);


--
-- TOC entry 5043 (class 0 OID 0)
-- Dependencies: 227
-- Name: facturas_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.facturas_id_seq', 123, true);


--
-- TOC entry 5044 (class 0 OID 0)
-- Dependencies: 237
-- Name: movimientos_facturas_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.movimientos_facturas_id_seq', 1, false);


--
-- TOC entry 5045 (class 0 OID 0)
-- Dependencies: 229
-- Name: movimientos_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.movimientos_id_seq', 139, true);


--
-- TOC entry 5046 (class 0 OID 0)
-- Dependencies: 231
-- Name: periodos_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.periodos_id_seq', 1, false);


--
-- TOC entry 5047 (class 0 OID 0)
-- Dependencies: 233
-- Name: reglas_identificacion_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.reglas_identificacion_id_seq', 1, false);


--
-- TOC entry 5048 (class 0 OID 0)
-- Dependencies: 219
-- Name: terceros_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.terceros_id_seq', 27, true);


--
-- TOC entry 5049 (class 0 OID 0)
-- Dependencies: 223
-- Name: usuarios_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.usuarios_id_seq', 1, false);


--
-- TOC entry 4810 (class 2606 OID 24747)
-- Name: cargas_archivos cargas_archivos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cargas_archivos
    ADD CONSTRAINT cargas_archivos_pkey PRIMARY KEY (id);


--
-- TOC entry 4816 (class 2606 OID 24773)
-- Name: cuentas_bancarias cuentas_bancarias_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cuentas_bancarias
    ADD CONSTRAINT cuentas_bancarias_pkey PRIMARY KEY (id);


--
-- TOC entry 4804 (class 2606 OID 24726)
-- Name: empresas empresas_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.empresas
    ADD CONSTRAINT empresas_pkey PRIMARY KEY (id);


--
-- TOC entry 4834 (class 2606 OID 24872)
-- Name: errores_carga errores_carga_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.errores_carga
    ADD CONSTRAINT errores_carga_pkey PRIMARY KEY (id);


--
-- TOC entry 4820 (class 2606 OID 24787)
-- Name: facturas facturas_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.facturas
    ADD CONSTRAINT facturas_pkey PRIMARY KEY (id);


--
-- TOC entry 4836 (class 2606 OID 24884)
-- Name: movimientos_facturas movimientos_facturas_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_facturas
    ADD CONSTRAINT movimientos_facturas_pkey PRIMARY KEY (id);


--
-- TOC entry 4824 (class 2606 OID 24808)
-- Name: movimientos movimientos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos
    ADD CONSTRAINT movimientos_pkey PRIMARY KEY (id);


--
-- TOC entry 4828 (class 2606 OID 24827)
-- Name: periodos periodos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.periodos
    ADD CONSTRAINT periodos_pkey PRIMARY KEY (id);


--
-- TOC entry 4832 (class 2606 OID 24848)
-- Name: reglas_identificacion reglas_identificacion_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reglas_identificacion
    ADD CONSTRAINT reglas_identificacion_pkey PRIMARY KEY (id);


--
-- TOC entry 4806 (class 2606 OID 24733)
-- Name: terceros terceros_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.terceros
    ADD CONSTRAINT terceros_pkey PRIMARY KEY (id);


--
-- TOC entry 4818 (class 2606 OID 24775)
-- Name: cuentas_bancarias uq_cuenta_empresa_banco_numero; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cuentas_bancarias
    ADD CONSTRAINT uq_cuenta_empresa_banco_numero UNIQUE (empresa_id, banco, numero);


--
-- TOC entry 4822 (class 2606 OID 24789)
-- Name: facturas uq_factura_empresa_numero; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.facturas
    ADD CONSTRAINT uq_factura_empresa_numero UNIQUE (empresa_id, numero_factura);


--
-- TOC entry 4826 (class 2606 OID 24810)
-- Name: movimientos uq_movimiento_empresa_hash; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos
    ADD CONSTRAINT uq_movimiento_empresa_hash UNIQUE (empresa_id, hash_dedupe);


--
-- TOC entry 4838 (class 2606 OID 24886)
-- Name: movimientos_facturas uq_movimiento_factura; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_facturas
    ADD CONSTRAINT uq_movimiento_factura UNIQUE (movimiento_id, factura_id);


--
-- TOC entry 4830 (class 2606 OID 24829)
-- Name: periodos uq_periodo_empresa_cuenta_mes; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.periodos
    ADD CONSTRAINT uq_periodo_empresa_cuenta_mes UNIQUE (empresa_id, cuenta_bancaria_id, anio, mes);


--
-- TOC entry 4808 (class 2606 OID 24735)
-- Name: terceros uq_tercero_empresa_nit; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.terceros
    ADD CONSTRAINT uq_tercero_empresa_nit UNIQUE (empresa_id, nit);


--
-- TOC entry 4812 (class 2606 OID 24761)
-- Name: usuarios uq_usuario_empresa_username; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT uq_usuario_empresa_username UNIQUE (empresa_id, username);


--
-- TOC entry 4814 (class 2606 OID 24759)
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id);


--
-- TOC entry 4840 (class 2606 OID 24748)
-- Name: cargas_archivos cargas_archivos_empresa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cargas_archivos
    ADD CONSTRAINT cargas_archivos_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES public.empresas(id);


--
-- TOC entry 4842 (class 2606 OID 24776)
-- Name: cuentas_bancarias cuentas_bancarias_empresa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cuentas_bancarias
    ADD CONSTRAINT cuentas_bancarias_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES public.empresas(id);


--
-- TOC entry 4852 (class 2606 OID 24873)
-- Name: errores_carga errores_carga_carga_archivo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.errores_carga
    ADD CONSTRAINT errores_carga_carga_archivo_id_fkey FOREIGN KEY (carga_archivo_id) REFERENCES public.cargas_archivos(id);


--
-- TOC entry 4843 (class 2606 OID 24790)
-- Name: facturas facturas_empresa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.facturas
    ADD CONSTRAINT facturas_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES public.empresas(id);


--
-- TOC entry 4844 (class 2606 OID 24795)
-- Name: facturas facturas_tercero_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.facturas
    ADD CONSTRAINT facturas_tercero_id_fkey FOREIGN KEY (tercero_id) REFERENCES public.terceros(id);


--
-- TOC entry 4845 (class 2606 OID 24816)
-- Name: movimientos movimientos_cuenta_bancaria_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos
    ADD CONSTRAINT movimientos_cuenta_bancaria_id_fkey FOREIGN KEY (cuenta_bancaria_id) REFERENCES public.cuentas_bancarias(id);


--
-- TOC entry 4846 (class 2606 OID 24811)
-- Name: movimientos movimientos_empresa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos
    ADD CONSTRAINT movimientos_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES public.empresas(id);


--
-- TOC entry 4853 (class 2606 OID 24892)
-- Name: movimientos_facturas movimientos_facturas_factura_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_facturas
    ADD CONSTRAINT movimientos_facturas_factura_id_fkey FOREIGN KEY (factura_id) REFERENCES public.facturas(id);


--
-- TOC entry 4854 (class 2606 OID 24887)
-- Name: movimientos_facturas movimientos_facturas_movimiento_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_facturas
    ADD CONSTRAINT movimientos_facturas_movimiento_id_fkey FOREIGN KEY (movimiento_id) REFERENCES public.movimientos(id);


--
-- TOC entry 4847 (class 2606 OID 24835)
-- Name: periodos periodos_cuenta_bancaria_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.periodos
    ADD CONSTRAINT periodos_cuenta_bancaria_id_fkey FOREIGN KEY (cuenta_bancaria_id) REFERENCES public.cuentas_bancarias(id);


--
-- TOC entry 4848 (class 2606 OID 24830)
-- Name: periodos periodos_empresa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.periodos
    ADD CONSTRAINT periodos_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES public.empresas(id);


--
-- TOC entry 4849 (class 2606 OID 24849)
-- Name: reglas_identificacion reglas_identificacion_empresa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reglas_identificacion
    ADD CONSTRAINT reglas_identificacion_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES public.empresas(id);


--
-- TOC entry 4850 (class 2606 OID 24854)
-- Name: reglas_identificacion reglas_identificacion_tercero_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reglas_identificacion
    ADD CONSTRAINT reglas_identificacion_tercero_id_fkey FOREIGN KEY (tercero_id) REFERENCES public.terceros(id);


--
-- TOC entry 4851 (class 2606 OID 24859)
-- Name: reglas_identificacion reglas_identificacion_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reglas_identificacion
    ADD CONSTRAINT reglas_identificacion_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id);


--
-- TOC entry 4839 (class 2606 OID 24736)
-- Name: terceros terceros_empresa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.terceros
    ADD CONSTRAINT terceros_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES public.empresas(id);


--
-- TOC entry 4841 (class 2606 OID 24762)
-- Name: usuarios usuarios_empresa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES public.empresas(id);


-- Completed on 2026-11-30 12:57:02

--
-- PostgreSQL database dump complete
--

\unrestrict 0LAUizOuKPUJ55h8nELvBemdfSrm07KTxpU8aeES5yWouByLqVfE96h2buKwyGI

