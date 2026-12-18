--
-- Name: resume_job(text); Type: FUNCTION; Schema: timetable; Owner: pgdms
--

CREATE OR REPLACE FUNCTION timetable.resume_job(job_name text) RETURNS boolean
    LANGUAGE sql
    AS $_$
    WITH upd_chain AS (UPDATE timetable.chain SET live = true WHERE chain.chain_name = $1 RETURNING chain_id)
    SELECT EXISTS(SELECT 1 FROM upd_chain)
$_$;


ALTER FUNCTION timetable.resume_job(job_name text) OWNER TO pgdms;

--
-- Name: FUNCTION resume_job(job_name text); Type: COMMENT; Schema: timetable; Owner: pgdms
--

COMMENT ON FUNCTION timetable.resume_job(job_name text) IS 'Resume the chain (set live = true)';

