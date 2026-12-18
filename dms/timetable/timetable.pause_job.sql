--
-- Name: pause_job(text); Type: FUNCTION; Schema: timetable; Owner: pgdms
--

CREATE OR REPLACE FUNCTION timetable.pause_job(job_name text) RETURNS boolean
    LANGUAGE sql
    AS $_$
    WITH upd_chain AS (UPDATE timetable.chain SET live = false WHERE chain.chain_name = $1 RETURNING chain_id)
    SELECT EXISTS(SELECT 1 FROM upd_chain)
$_$;


ALTER FUNCTION timetable.pause_job(job_name text) OWNER TO pgdms;

--
-- Name: FUNCTION pause_job(job_name text); Type: COMMENT; Schema: timetable; Owner: pgdms
--

COMMENT ON FUNCTION timetable.pause_job(job_name text) IS 'Pause the chain (set live = false)';

