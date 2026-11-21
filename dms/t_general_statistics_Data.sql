--
-- PostgreSQL database dump
--

-- Dumped from database version 18.7
-- Dumped by pg_dump version 18.3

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
1000	Job_Count	All	2588051.000	2026-11-20 17:04:03.334798
1001	Job_Count	Last 7 days	823.000	2026-11-20 17:04:03.334798
1002	Job_Count	Last 30 days	10354.000	2026-11-20 17:04:03.334798
1003	Job_Count	New	10.000	2026-11-20 17:04:03.334798
1004	Campaign_Count	All	2268.000	2026-11-20 14:04:03.341923
1005	Campaign_Count	Last 7 days	2.000	2026-11-20 14:04:03.341923
1006	Campaign_Count	Last 30 days	7.000	2026-11-20 14:04:03.341923
1007	CellCulture_Count	All	20022.000	2026-11-18 17:04:03.343585
1008	CellCulture_Count	Last 7 days	0.000	2026-11-20 17:04:03.334798
1009	CellCulture_Count	Last 30 days	1.000	2026-11-18 17:04:03.343585
1010	Dataset_Count	All	1474522.000	2026-11-20 17:04:03.334798
1011	Dataset_Count	Last 7 days	749.000	2026-11-20 17:04:03.334798
1012	Dataset_Count	Last 30 days	9558.000	2026-11-20 17:04:03.334798
1013	Experiment_Count	All	465271.000	2026-11-20 17:04:03.334798
1014	Experiment_Count	Last 7 days	220.000	2026-11-20 17:04:03.334798
1015	Experiment_Count	Last 30 days	2772.000	2026-11-20 17:04:03.334798
1016	Organism_Count	All	894.000	2026-11-02 23:04:03.367488
1017	Organism_Count	Last 7 days	0.000	2026-11-04 23:04:03.365201
1018	Organism_Count	Last 30 days	1.000	2026-11-14 20:04:03.340779
1019	RawDataTB	All	1155	2026-11-18 20:04:03.34166
1020	RawDataTB	Last 7 days	1	2026-11-20 17:04:03.334798
1021	RawDataTB	Last 30 days	18	2026-11-18 14:04:03.344338
\.


--
-- Name: t_general_statistics_entry_id_seq; Type: SEQUENCE SET; Schema: public; Owner: d3l243
--

SELECT pg_catalog.setval('public.t_general_statistics_entry_id_seq', 1021, true);


--
-- PostgreSQL database dump complete
--

