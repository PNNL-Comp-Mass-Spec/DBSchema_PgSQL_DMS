--
-- Name: enable_disable_all_managers(text, text, boolean, text, boolean, text, text); Type: PROCEDURE; Schema: mc; Owner: d3l243
--

CREATE OR REPLACE PROCEDURE mc.enable_disable_all_managers(IN _managertypeidlist text DEFAULT ''::text, IN _managernamelist text DEFAULT ''::text, IN _enable boolean DEFAULT true, IN _disabledcomment text DEFAULT ''::text, IN _infoonly boolean DEFAULT false, INOUT _message text DEFAULT ''::text, INOUT _returncode text DEFAULT ''::text)
    LANGUAGE plpgsql
    AS $$
/****************************************************
**
**  Desc:
**      Enable or disable all managers, optionally filtering by manager type ID or manager name
**      If _disabledComment has a value and _enable is true, only managers with the text in _disabledComment will be enabled
**
**  Arguments:
**    _managerTypeIDList    Optional: comma-separated list of manager type IDs to enable or disable, e.g. '1, 2, 3'
**                          Defined in table T_MgrTypes: 8=Space, 9=DataImport, 11=Analysis Tool Manager, 15=CaptureTaskManager; defaults to 11
**                          Use 0 to enable/disable all managers for all manager types (with t_mgr_types.mgr_type_active > 0)
**    _managerNameList      Optional: if defined, only managers specified here will be enabled or disabled;
**                          Supports the % wildcard; also supports 'All'
**    _enable               True to enable, false to disable
**    _disabledComment      Comment to add to the manager when disabling managers; comment will be removed when enabling managers
**    _infoOnly             When true, show the managers that would be updated
**    _message              Status message
**    _returnCode           Return code
**
**  Example usage:
**      -- Disable the Capture Task Managers and Analysis Managers on Pub-60 through Pub-61
**      CALL mc.enable_disable_all_managers(
**            _managerTypeIDList => '15, 11',
**            _managerNameList   => 'Pub-6[0-1]%',
**            _enable            => false,
**            _disabledComment   => '',
**            _infoOnly          => true
**          );
**
**      -- Disable all active Capture Task Managers and the Analysis Managers
**      CALL mc.enable_disable_all_managers(
**            _managerTypeIDList => '15, 11',
**            _managerNameList   => '',
**            _enable            => false,
**            _disabledComment   => 'Disabled for svc-dms password update',
**            _infoOnly          => false
**          );
**
**      -- Re-enable the Capture Task Managers and the Analysis Managers
**      CALL mc.enable_disable_all_managers(
**            _managerTypeIDList => '15, 11',
**            _managerNameList   => 'All',
**            _enable            => true,
**            _disabledComment   => 'Disabled for svc-dms password update',
**            _infoOnly          => false
**          );
**
**  Auth:   mem
**  Date:   05/09/2008
**          06/09/2011 mem - Created by extending code in DisableAllManagers
**                         - Now filtering on MT_Active > 0 in T_MgrTypes
**          01/30/2020 mem - Ported to PostgreSQL
**          03/23/2022 mem - Pass _results cursor to EnableDisableManagers
**          04/02/2022 mem - Use new procedure name
**          04/16/2022 mem - Use new object names
**          08/20/2022 mem - Concatenate messages returned by enable_disable_managers
**                         - Close the cursor after each call to enable_disable_managers
**                         - Update warnings shown when an exception occurs
**                         - Drop temp table before exiting the procedure
**          08/21/2022 mem - Replace temp table with array
**          08/24/2022 mem - Use function local_error_handler() to log errors
**          10/04/2022 mem - Change _enable and _infoOnly from integer to boolean
**          06/23/2023 mem - No longer look for "FETCH ALL FROM _results" in the output message from mc.enable_disable_managers
**          09/07/2023 mem - Align assignment statements
**          09/11/2023 mem - Adjust capitalization of keywords
**          09/13/2023 mem - Remove unnecessary delimiter argument when calling append_to_text()
**          09/14/2023 mem - Trim leading and trailing whitespace from procedure arguments
**          10/02/2023 mem - Do not include comma delimiter when calling parse_delimited_integer_list for a comma-separated list
**          01/04/2024 mem - Check for empty strings instead of using char_length()
**          05/11/2024 mem - Use => operator when calling enable_disable_managers
**
*****************************************************/
DECLARE
    _mgrTypeIDs int[];
    _mgrTypeID int;
    _msg text;
    _results refcursor;

    _sqlState text;
    _exceptionMessage text;
    _exceptionDetail text;
    _exceptionContext text;
BEGIN
    _message := '';
    _returnCode := '';

    -----------------------------------------------
    -- Validate the inputs
    -----------------------------------------------

    _enable            := Coalesce(_enable, false);
    _managerTypeIDList := Trim(Coalesce(_managerTypeIDList, ''));
    _managerNameList   := Trim(Coalesce(_managerNameList, ''));
    _disabledComment   := Trim(Coalesce(_disabledComment, ''));
    _infoOnly          := Coalesce(_infoOnly, false);

    If _managerTypeIDList <> '' Then
        -- Parse _managerTypeIDList

        _mgrTypeIDs := ARRAY (
                        SELECT DISTINCT value
                        FROM public.parse_delimited_integer_list(_managerTypeIDList)
                        ORDER BY Value);
    Else
        -- Populate _mgrTypeIDs with all manager types in mc.t_mgr_types

        _mgrTypeIDs := ARRAY (
                        SELECT DISTINCT mgr_type_id
                        FROM mc.t_mgr_types
                        WHERE mgr_type_active > 0
                        ORDER BY mgr_type_id);
    End If;

    -----------------------------------------------
    -- Loop through the manager types in _mgrTypeIDs
    -- For each, call enable_disable_managers
    -----------------------------------------------

    FOREACH _mgrTypeID IN ARRAY _mgrTypeIDs
    LOOP
        CALL mc.enable_disable_managers (
                    _enable          => _enable,
                    _managerTypeID   => _mgrTypeID,
                    _managerNameList => _managerNameList,
                    _disabledComment => _disabledComment,
                    _infoOnly        => _infoOnly,
                    _results         => _results,
                    _message         => _msg,
                    _returnCode      => _returnCode);

        -- Close the cursor
        If Not _results Is Null Then
            Close _results;
        End If;

        If Trim(Coalesce(_msg, '')) <> '' Then
            _message := public.append_to_text(_message, _msg);
        End If;
    END LOOP;

EXCEPTION
    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS
            _sqlState         = returned_sqlstate,
            _exceptionMessage = message_text,
            _exceptionDetail  = pg_exception_detail,
            _exceptionContext = pg_exception_context;

    _message := local_error_handler (
                    _sqlState, _exceptionMessage, _exceptionDetail, _exceptionContext,
                    _logError => true);

    _returnCode := _sqlState;
END
$$;


ALTER PROCEDURE mc.enable_disable_all_managers(IN _managertypeidlist text, IN _managernamelist text, IN _enable boolean, IN _disabledcomment text, IN _infoonly boolean, INOUT _message text, INOUT _returncode text) OWNER TO d3l243;

--
-- Name: PROCEDURE enable_disable_all_managers(IN _managertypeidlist text, IN _managernamelist text, IN _enable boolean, IN _disabledcomment text, IN _infoonly boolean, INOUT _message text, INOUT _returncode text); Type: COMMENT; Schema: mc; Owner: d3l243
--

COMMENT ON PROCEDURE mc.enable_disable_all_managers(IN _managertypeidlist text, IN _managernamelist text, IN _enable boolean, IN _disabledcomment text, IN _infoonly boolean, INOUT _message text, INOUT _returncode text) IS 'EnableDisableAllManagers';

