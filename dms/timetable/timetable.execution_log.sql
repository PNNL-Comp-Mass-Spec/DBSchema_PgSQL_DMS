--
-- Name: execution_log; Type: TABLE; Schema: timetable; Owner: pgdms
--

CREATE TABLE timetable.execution_log (
    chain_id bigint,
    task_id bigint,
    txid bigint NOT NULL,
    last_run timestamp with time zone DEFAULT now(),
    finished timestamp with time zone,
    pid bigint,
    returncode integer,
    ignore_error boolean,
    kind timetable.command_kind,
    command text,
    output text,
    client_name text NOT NULL,
    params text
);


ALTER TABLE timetable.execution_log OWNER TO pgdms;

--
-- Name: TABLE execution_log; Type: COMMENT; Schema: timetable; Owner: pgdms
--

COMMENT ON TABLE timetable.execution_log IS 'Stores log entries of executed tasks and chains';

--
-- Name: COLUMN execution_log.params; Type: COMMENT; Schema: timetable; Owner: pgdms
--

COMMENT ON COLUMN timetable.execution_log.params IS 'Array of parameter values used during task execution';

--
-- Name: execution_log_chain_id_finished_idx; Type: INDEX; Schema: timetable; Owner: pgdms
--

CREATE INDEX execution_log_chain_id_finished_idx ON timetable.execution_log USING btree (chain_id, finished);

--
-- Name: execution_log_finished_brin_idx; Type: INDEX; Schema: timetable; Owner: pgdms
--

CREATE INDEX execution_log_finished_brin_idx ON timetable.execution_log USING brin (finished);

--
-- Name: ix_execution_log_chain_id_task_id; Type: INDEX; Schema: timetable; Owner: pgdms
--

CREATE INDEX ix_execution_log_chain_id_task_id ON timetable.execution_log USING btree (chain_id, task_id);

--
-- Name: ix_execution_log_finished; Type: INDEX; Schema: timetable; Owner: pgdms
--

CREATE INDEX ix_execution_log_finished ON timetable.execution_log USING btree (finished);

--
-- Name: ix_execution_log_last_run; Type: INDEX; Schema: timetable; Owner: pgdms
--

CREATE INDEX ix_execution_log_last_run ON timetable.execution_log USING btree (last_run);

--
-- Name: TABLE execution_log; Type: ACL; Schema: timetable; Owner: pgdms
--

GRANT SELECT ON TABLE timetable.execution_log TO writeaccess;

