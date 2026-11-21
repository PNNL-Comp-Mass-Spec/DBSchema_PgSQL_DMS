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
-- Data for Name: t_usage_stats; Type: TABLE DATA; Schema: public; Owner: d3l243
--

COPY public.t_usage_stats (posted_by, last_posting_time, usage_count) FROM stdin;
CreatePSMJobRequest	2023-02-24 11:07:11	453
SetArchiveTaskBusy	2023-02-24 15:26:32	1671314
SetArchiveTaskComplete	2023-02-24 15:20:31	879396
SetArchiveUpdateRequired	2023-02-24 15:49:01	1594913
SetArchiveUpdateTaskBusy	2023-02-24 15:26:31	3634944
SetArchiveUpdateTaskComplete	2023-02-24 15:26:32	2063591
SetCaptureTaskBusy	2023-02-24 15:26:32	1742848
SetCaptureTaskComplete	2023-02-24 15:26:31	885550
SetPurgeTaskComplete	2023-02-27 16:49:15	903729
StoreDTARefMassErrorStats	2023-02-27 11:18:50	92358
StoreDatasetFileInfo	2019-04-02 18:28:21	6
StoreQCARTResults	2016-07-18 13:28:15	2489
StoreQCDMResults	2023-02-28 23:04:00	212277
StoreQuameterResults	2023-02-24 15:25:37	396122
StoreSMAQCResults	2023-02-27 16:58:37	77970
UpdateAnalysisJobProcessorGroupAssociations	2014-01-24 15:19:43	2
UpdateAnalysisJobProcessorGroupMembership	2013-01-29 17:40:39	1
UpdateAnalysisJobStateNameCached	2023-02-22 22:03:05	1789
UpdateAnalysisJobToolNameCached	2023-02-22 22:03:10	1388
UpdateAnalysisJobs	2022-10-19 10:31:36	282
UpdateCartParameters	2023-02-27 13:19:56	873444
UpdateDatasetDispositions	2023-02-25 22:00:50	22011
UpdateDatasetDispositionsByName	2023-02-25 22:00:50	1794
UpdateDatasetFileInfoXML	2023-02-24 15:26:31	866164
UpdateDatasets	2015-10-07 13:35:56	34
UpdateEUSInfoFromEUSImports	2021-05-14 10:38:52	6
UpdateEUSInstrumentsFromEUSImports	2023-02-24 06:15:30	3714
UpdateEUSProposalsFromEUSImports	2023-02-24 06:15:10	4208
UpdateEUSUsersFromEUSImports	2023-02-24 06:15:30	4210
UpdateInstrumentGroupAllowedDatasetType	2019-06-03 17:46:10	18
UpdateLCCartBlockAssignments	2012-05-03 10:05:10	8
UpdateLCCartRequestAssignments	2020-10-05 14:05:00	1009
UpdateMaterialLocations	2017-11-01 14:36:14	2
UpdateNotificationUserRegistration	2019-09-18 11:50:15	13
UpdateOrganismListForBiomaterial	2023-02-15 14:33:30	12134
UpdateRequestedRunAdmin	2023-02-22 10:42:51	1749
UpdateRequestedRunAssignments	2023-02-24 16:35:23	11234
UpdateRequestedRunBatchParameters	2023-02-26 12:57:42	6051
UpdateRequestedRunBlockingAndFactors	2023-02-26 12:57:42	7354
UpdateRequestedRunCopyFactors	2022-09-06 12:11:49	1326
UpdateRequestedRunFactors	2023-02-26 12:57:42	8687
UpdateResearchTeamForCampaign	2023-02-24 16:04:54	1671
UpdateResearchTeamObserver	2022-09-30 10:37:22	256
UpdateSampleRequestAssignments	2022-02-17 08:18:40	233
UpdateUser	2013-03-25 19:01:27	125
create_psm_job_request	2026-08-18 20:52:40.520916	50
set_archive_task_busy	2026-11-20 16:36:30.553221	820807
set_archive_task_complete	2026-11-20 16:36:30.553221	411625
set_archive_update_required	2026-11-20 16:34:00.408827	468717
set_archive_update_task_busy	2026-11-20 16:38:30.578029	1617122
set_archive_update_task_complete	2026-11-20 16:38:30.578029	817437
set_capture_task_busy	2026-11-20 16:58:30.531112	808396
set_capture_task_complete	2026-11-20 16:58:30.531112	415883
set_purge_task_complete	2026-11-20 15:45:50.335827	57579
store_dta_ref_mass_error_stats	2026-11-20 16:26:45.805578	53828
store_qcdm_results	2026-11-20 14:53:54.942625	20694
store_quameter_results	2026-11-20 16:58:09.478328	265348
store_smaqc_results	2026-11-20 15:44:22.798046	22076
update_analysis_job_processor_group_membership	2024-06-04 14:50:59	8
update_analysis_job_state_name_cached	2026-11-18 22:03:59.341236	582
update_analysis_job_tool_name_cached	2026-11-18 22:04:04.631316	582
update_analysis_jobs	2026-07-31 09:47:06.739112	5
update_cart_parameters	2026-11-20 17:44:49.45136	720056
update_dataset_acq_log_messages	2026-11-20 16:34:35.282284	14098
update_dataset_dispositions	2026-11-20 16:28:52.832737	7810
update_dataset_dispositions_by_name	2026-11-19 15:47:54.966145	1367
update_dataset_file_info_xml	2026-11-20 16:58:30.531112	395414
update_dataset_nom_stats_xml	2026-11-02 21:15:45.127511	14419
update_eus_info_from_eus_imports	2026-07-08 12:46:35.050238	2
update_eus_instruments_from_eus_imports	2026-11-20 06:17:09.758635	1367
update_eus_proposals_from_eus_imports	2026-11-20 06:15:59.357798	1364
update_eus_users_from_eus_imports	2026-11-20 06:16:26.969265	1371
update_instrument_group_allowed_dataset_type	2026-10-27 15:01:08.584856	104
update_lc_cart_request_assignments	2024-07-13 19:08:47	1
update_notification_user_registration	2024-04-03 08:00:11	1
update_organism_list_for_biomaterial	2026-11-18 16:29:25.858711	423
update_requested_run_admin	2026-11-19 15:42:32.771166	1039
update_requested_run_assignments	2026-11-20 14:01:09.890704	6991
update_requested_run_batch_parameters	2026-11-19 13:02:33.365334	1438
update_requested_run_blocking_and_factors	2026-11-19 13:02:33.365334	1623
update_requested_run_copy_factors	2025-03-14 12:21:38.261309	24
update_requested_run_factors	2026-11-19 13:02:33.365334	1764
update_research_team_for_campaign	2026-11-20 11:41:45.228653	589
update_research_team_observer	2025-12-29 11:41:51.727559	7
update_sample_request_assignments	2023-04-10 10:47:28	1
update_service_use_entries	2026-01-27 10:17:20.115358	10
\.


--
-- PostgreSQL database dump complete
--

