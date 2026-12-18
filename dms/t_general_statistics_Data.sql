--
-- PostgreSQL database dump
--

-- Dumped from database version 19.0
-- Dumped by pg_dump version 19.0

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
-- Data for Name: t_general_statistics; Type: TABLE DATA; Schema: public; Owner: d3l243
--

COPY public.t_general_statistics (entry_id, category, label, value, last_affected) FROM stdin;
1000	Job_Count	All	2596240.000	2026-12-16 17:04:03.066455
1001	Job_Count	Last 7 days	875.000	2026-12-16 17:04:03.066455
1002	Job_Count	Last 30 days	9701.000	2026-12-16 17:04:03.066455
1003	Job_Count	New	2.000	2026-12-16 05:04:03.030519
1004	Campaign_Count	All	2277.000	2026-12-16 17:04:03.066455
1005	Campaign_Count	Last 7 days	1.000	2026-12-16 17:04:03.066455
1006	Campaign_Count	Last 30 days	11.000	2026-12-16 17:04:03.066455
1007	CellCulture_Count	All	20022.000	2026-11-18 17:04:03.343585
1008	CellCulture_Count	Last 7 days	0.000	2026-11-20 17:04:03.334798
1009	CellCulture_Count	Last 30 days	1.000	2026-11-18 17:04:03.343585
1010	Dataset_Count	All	1481316.000	2026-12-16 17:04:03.066455
1011	Dataset_Count	Last 7 days	806.000	2026-12-16 17:04:03.066455
1012	Dataset_Count	Last 30 days	8053.000	2026-12-16 17:04:03.066455
1013	Experiment_Count	All	466033.000	2026-12-16 17:04:03.066455
1014	Experiment_Count	Last 7 days	87.000	2026-12-16 17:04:03.066455
1015	Experiment_Count	Last 30 days	1206.000	2026-12-16 17:04:03.066455
1016	Organism_Count	All	895.000	2026-12-07 17:04:03.866731
1017	Organism_Count	Last 7 days	0.000	2026-12-09 17:04:03.869277
1018	Organism_Count	Last 30 days	1.000	2026-12-07 17:04:03.866731
1019	RawDataTB	All	1172	2026-12-16 17:04:03.066455
1020	RawDataTB	Last 7 days	2	2026-12-16 17:04:03.066455
1021	RawDataTB	Last 30 days	19	2026-12-16 17:04:03.066455
\.


--
-- Name: t_general_statistics_entry_id_seq; Type: SEQUENCE SET; Schema: public; Owner: d3l243
--

SELECT pg_catalog.setval('public.t_general_statistics_entry_id_seq', 1021, true);


--
-- PostgreSQL database dump complete
--

