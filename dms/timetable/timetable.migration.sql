--
-- Name: migration; Type: TABLE; Schema: timetable; Owner: pgdms
--

CREATE TABLE timetable.migration (
    id bigint NOT NULL,
    version text NOT NULL
);


ALTER TABLE timetable.migration OWNER TO pgdms;

--
-- Name: migration migration_pkey; Type: CONSTRAINT; Schema: timetable; Owner: pgdms
--

ALTER TABLE ONLY timetable.migration
    ADD CONSTRAINT migration_pkey PRIMARY KEY (id);

ALTER TABLE timetable.migration CLUSTER ON migration_pkey;

--
-- Name: TABLE migration; Type: ACL; Schema: timetable; Owner: pgdms
--

GRANT SELECT ON TABLE timetable.migration TO writeaccess;

