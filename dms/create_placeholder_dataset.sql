--
-- Name: create_placeholder_dataset(text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, text, integer, boolean, boolean, text, text, text); Type: PROCEDURE; Schema: public; Owner: d3l243
--

CREATE OR REPLACE PROCEDURE public.create_placeholder_dataset(IN _datasetname text, IN _experimentname text, IN _instrumentname text, IN _datasettype text, IN _operatorusername text, IN _lccolumnname text, IN _wellplatename text DEFAULT 'na'::text, IN _wellnumber text DEFAULT 'na'::text, IN _separationtype text DEFAULT 'na'::text, IN _comment text DEFAULT ''::text, IN _lccartname text DEFAULT ''::text, IN _lccartconfig text DEFAULT ''::text, IN _workpackage text DEFAULT 'none'::text, IN _eusproposalid text DEFAULT 'na'::text, IN _eususagetype text DEFAULT ''::text, IN _eususerslist text DEFAULT ''::text, IN _acqlengthminutes integer DEFAULT 0, IN _infoonly boolean DEFAULT false, IN _logdebugmessages boolean DEFAULT false, IN _callinguser text DEFAULT ''::text, INOUT _message text DEFAULT ''::text, INOUT _returncode text DEFAULT ''::text)
    LANGUAGE plpgsql
    AS $$
/****************************************************
**
**  Desc:
**      This procedure creates a placeholder dataset, for cases where we want to track a dataset in DMS but there is no instrument data or dataset directory
**      The dataset rating will be set to 'Released'
**
**  Arguments:
**    _datasetName              Dataset name
**    _experimentName           Experiment name
**    _instrumentName           Instrument name
**    _datasetType              Dataset type name; this procedure will append '_PlaceholderDataset' to the name
**    _operatorUsername         Instrument operator username
**    _lcColumnName             LC column name
**    _wellplateName            Wellplate name
**    _wellNumber               Well number
**    _separationType           LC Separation type
**    _comment                  Dataset comment
**    _lcCartName               LC cart name
**    _lcCartConfig             LC cart config
**    _workPackage              Work package
**    _eusProposalID            EUS proposal ID
**    _eusUsageType             EUS usage type
**    _eusUsersList             EUS users list
**    _acqLengthMinutes         Acquisition length, in minutes
**    _infoOnly                 When true, preview the placeholder dataset that would be created
**    _logDebugMessages         When true, log debug messages; will also show additional messages using RAISE INFO
**    _callingUser              Username of the calling user
**    _message                  Status message
**    _returnCode               Return code
**
**  Example Usage:
**      CALL create_placeholder_dataset (_datasetName => 'Project86712_ARL_R2M_01', _experimentName => 'ARL_R2M', _instrumentName => 'AstralZ02', _datasetType => 'DIA-HMS-HCD-HMSn', _operatorUsername => 'D3E154', _lcColumnName => 'PepMap ES 906 Easy-Spray Neo_Generic', _wellplateName => '', _wellNumber => '', _separationType => 'LC-Neo-Formic_20Min', _comment => 'Batch 1, 30 µL, 0.025 µg/µL', _lcCartName => 'Monty', _lcCartConfig => 'Monty_70SPD_Trap_And_Elute_PepMap', _workPackage => 'NX3499 ', _eusProposalID => '', _eusUsageType => 'RESOURCE_OWNER', _eusUsersList => '', _acqLengthMinutes => 59, _infoOnly => true, _logDebugMessages => false, _callingUser => 'D3L243');
**
**  Auth:   mem
**  Date:   12/16/2026 mem - Initial version
**
*****************************************************/
DECLARE
    _currentSchema text;
    _currentProcedure text;
    _nameWithSchema text;
    _authorized boolean;
    _logErrors boolean := false;

    _datasetID int;
    _datasetTypeDescription text;
    _maxDatasetTypeID int;
    _mode text;

    _formatSpecifier text;
    _infoHead text;
    _infoHeadSeparator text;
    _infoData text;

    _sqlState text;
    _exceptionMessage text;
    _exceptionDetail text;
    _exceptionContext text;
    _logMessage text;
BEGIN
    _message := '';
    _returnCode := '';

    ---------------------------------------------------
    -- Verify that the user can execute this procedure from the given client host
    ---------------------------------------------------

    SELECT schema_name, object_name, name_with_schema
    INTO _currentSchema, _currentProcedure, _nameWithSchema
    FROM get_current_function_info('<auto>', _showDebug => false);

    SELECT authorized, message
    INTO _authorized, _message
    FROM public.verify_sp_authorized(_currentProcedure, _currentSchema, _logError => true);

    If Not _authorized Then
        BEGIN
            -- Commit changes to persist the message logged to public.t_log_entries
            COMMIT;
        EXCEPTION
            WHEN OTHERS THEN
            -- The commit failed, likely because this procedure was called from the DMS website, which wraps procedure calls in a transaction
            -- Ignore the commit error (t_log_entries will not be updated, but _message will be updated)
        END;

        If Coalesce(_message, '') = '' Then
            _message := format('User %s cannot use procedure %s', CURRENT_USER, _nameWithSchema);
        End If;

        RAISE EXCEPTION '%', _message;
    End If;

    BEGIN
        ---------------------------------------------------
        -- Validate the inputs
        ---------------------------------------------------

        _datasetName        := Trim(Coalesce(_datasetName, ''));
        _experimentName     := Trim(Coalesce(_experimentName, ''));
        _instrumentName     := Trim(Coalesce(_instrumentName, ''));
        _datasetType        := Trim(Coalesce(_datasetType, ''));
        _operatorUsername   := Trim(Coalesce(_operatorUsername, ''));
        _lcColumnName       := Trim(Coalesce(_lcColumnName, ''));
        _wellplateName      := Trim(Coalesce(_wellplateName, ''));
        _wellNumber         := Trim(Coalesce(_wellNumber, ''));
        _separationType     := Trim(Coalesce(_separationType, ''));
        _comment            := Trim(Coalesce(_comment, ''));
        _lcCartName         := Trim(Coalesce(_lcCartName, ''));
        _lcCartConfig       := Trim(Coalesce(_lcCartConfig, ''));
        _workPackage        := Trim(Coalesce(_workPackage, ''));
        _eusProposalID      := Trim(Coalesce(_eusProposalID, ''));
        _eusUsageType       := Trim(Coalesce(_eusUsageType, ''));
        _eusUsersList       := Trim(Coalesce(_eusUsersList, ''));
        _acqLengthMinutes   := Coalesce(_acqLengthMinutes, 0);
        _infoOnly           := Coalesce(_infoOnly, false);
        _logDebugMessages   := Coalesce(_logDebugMessages, false);

        ------------------------------------------------
        -- See if the dataset already exists
        ------------------------------------------------

        If _datasetName = '' Then
            RAISE EXCEPTION 'Dataset name must be specified';
        End If;

        SELECT dataset_id
        INTO _datasetID
        FROM t_dataset
        WHERE dataset = _datasetName;

        If FOUND Then
            _message := format('Cannot add dataset %s since it already exists (dataset ID %s)', _datasetName, _datasetID);
            RAISE WARNING '%', _message;
            RETURN;
        End If;

        _logErrors := true;

        ------------------------------------------------
        -- Validate dataset type name, then append '_PlaceholderDataset'
        ------------------------------------------------

        If _datasetType Like '%Placeholder%' Then
            _message := format('Dataset type cannot contain the text "Placeholder" since this procedure will append "_PlaceholderDataset": %s', _datasetType);
            RAISE WARNING '%', _message;
            RETURN;
        End If;

        SELECT description
        INTO _datasetTypeDescription
        FROM t_dataset_type_name
        WHERE dataset_type = _datasetType;

        If Not FOUND Then
            _message := format('Invalid dataset type; %s not found in t_dataset_type_name', _datasetType);
            RAISE WARNING '%', _message;
            RETURN;
        End If;

        _datasetType := format('%s_PlaceholderDataset', _datasetType);

        If Not Exists (SELECT dataset_type_id FROM t_dataset_type_name WHERE dataset_type = _datasetType) Then
            SELECT MAX(dataset_type_id)
            INTO _maxDatasetTypeID
            FROM t_dataset_type_name;

            _datasetTypeDescription := format('%s placeholder dataset (no actual instrument file or dataset directory, but is service center eligible)', _datasetTypeDescription);

            INSERT INTO t_dataset_type_name (dataset_type_id, dataset_type, description, active)
            VALUES (_maxDatasetTypeID + 1, _datasetType, _datasetTypeDescription, 0);

            _message := format('Added dataset type %s with ID %s', _datasetType, _maxDatasetTypeID + 1);
            RAISE INFO '%', _message;

            CALL post_log_entry ('Normal', _message, 'Create_Placeholder_Dataset');

            _message := '';
            RETURN;
        End If;


        If _infoOnly Then
            -- Preview the placeholder dataset that would be created

            RAISE INFO '';

            _formatSpecifier := '%-50s %-40s %-25s %-40s %-17s %-40s %-14s %-11s %-20s %-40s %-10s %-15s %-35s %-12s %-15s %-14s %-14s %-20s';

            _infoHead := format(_formatSpecifier,
                                'Dataset_Name',
                                'Experiment_Name',
                                'Instrument_Name',
                                'Dataset_Type',
                                'Operator_Username',
                                'Lc_Column_Name',
                                'Wellplate_Name',
                                'Well_Number',
                                'Separation_Type',
                                'Comment',
                                'Rating',
                                'LC_Cart_Name',
                                'LC_Cart_Config',
                                'Work_Package',
                                'EUS_Proposal_ID',
                                'EUS_Usage_Type',
                                'EUS_Users_List',
                                'Acq Length (minutes)'
                               );

            _infoHeadSeparator := format(_formatSpecifier,
                                         '--------------------------------------------------',
                                         '----------------------------------------',
                                         '-------------------------',
                                         '----------------------------------------',
                                         '-----------------',
                                         '----------------------------------------',
                                         '--------------',
                                         '-----------',
                                         '--------------------',
                                         '----------------------------------------',
                                         '----------',
                                         '---------------',
                                         '-----------------------------------',
                                         '------------',
                                         '---------------',
                                         '--------------',
                                         '--------------',
                                         '--------------------'
                                        );

            RAISE INFO '%', _infoHead;
            RAISE INFO '%', _infoHeadSeparator;

            _infoData := format(_formatSpecifier,
                                _datasetName,
                                _experimentName,
                                _instrumentName,
                                _datasetType,
                                _operatorUsername,
                                _lcColumnName,
                                _wellplateName,
                                _wellNumber,
                                _separationType,
                                Left(_comment, 50),
                                'Released',
                                _lcCartName,
                                _lcCartConfig,
                                _workPackage,
                                _eusProposalID,
                                _eusUsageType,
                                _eusUsersList,
                                _acqLengthMinutes
                               );

            RAISE INFO '%', _infoData;
            RAISE INFO '';
        End If;

        If _infoOnly Then
            _mode := 'check_add';
            RAISE INFO 'Check_add dataset %', _datasetName;
        Else
            _mode := 'add';
        End If;

        CALL public.add_update_dataset (
                _datasetName => _datasetName,
                _experimentName => _experimentName,
                _operatorUsername => _operatorUsername,
                _instrumentName => _instrumentName,
                _msType => _datasetType,
                _lcColumnName => _lcColumnName,
                _wellplateName => _wellplateName,
                _wellNumber => _wellNumber,
                _secSep => _separationType,
                _internalStandards => 'none',
                _comment => _comment,
                _rating => 'Released',                  -- Dataset Rating
                _lcCartName => _lcCartName,
                _lcCartConfig => _lcCartConfig,
                _eusProposalID => _eusProposalID,
                _eusUsageType => _eusUsageType,
                _eusUsersList => _eusUsersList,
                _requestID => 0,
                _workPackage => _workPackage,
                _mode => _mode,
                _callingUser => _callingUser,
                _aggregationJobDataset => false,
                _placeholderDataset => true,
                _captureSubfolder => '',
                _logDebugMessages => _logDebugMessages,
                _message => _message,                   -- Output
                _returnCode => _returnCode              -- Output
            );

        If _returnCode <> '' Then
            ------------------------------------------------
            -- Error creating dataset
            ------------------------------------------------

            _message := format('Error creating placeholder dataset %s', _datasetName);

            RAISE WARNING '%', _message;
            CALL post_log_entry ('Error', _message, 'Create_Placeholder_Dataset');

            RETURN;
        End If;

        If _infoOnly Then
            RETURN;
        End If;

        ------------------------------------------------
        -- Determine the DatasetID for the newly-created dataset
        ------------------------------------------------

        SELECT dataset_id
        INTO _datasetID
        FROM t_dataset
        WHERE dataset = _datasetName;

        If Not FOUND Then
            _message := format('Error adding placeholder dataset %s; call to add_update_dataset succeeded but dataset not found in t_dataset', _datasetName);
            RAISE WARNING '%', _message;

            CALL post_log_entry ('Error', _message, 'Create_Placeholder_Dataset');
        End If;

        ------------------------------------------------
        -- Define the acquisition length, if non-zero
        -- Set the acquisition start time to the nearest hour (rounding down)
        -- Set the acquisition end time to start time plus acquisition length
        ------------------------------------------------

        If _acqLengthMinutes > 0 Then
            UPDATE t_dataset
            SET acq_time_start = date_trunc('hour', LOCALTIMESTAMP),
                acq_time_end =   date_trunc('hour', LOCALTIMESTAMP) + make_interval(mins => _acqLengthMinutes)
            WHERE dataset_id = _datasetID;
        End If;

        RETURN;

    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS
                _sqlState         = returned_sqlstate,
                _exceptionMessage = message_text,
                _exceptionDetail  = pg_exception_detail,
                _exceptionContext = pg_exception_context;

        If _logErrors Then
            _logMessage := format('%s; Dataset %s', _exceptionMessage, _datasetName);

            _message := local_error_handler (
                            _sqlState, _logMessage, _exceptionDetail, _exceptionContext,
                            _callingProcLocation => '', _logError => true);
        Else
            _message := _exceptionMessage;
        End If;

        If Coalesce(_returnCode, '') = '' Then
            _returnCode := _sqlState;
        End If;
    END;
END
$$;


ALTER PROCEDURE public.create_placeholder_dataset(IN _datasetname text, IN _experimentname text, IN _instrumentname text, IN _datasettype text, IN _operatorusername text, IN _lccolumnname text, IN _wellplatename text, IN _wellnumber text, IN _separationtype text, IN _comment text, IN _lccartname text, IN _lccartconfig text, IN _workpackage text, IN _eusproposalid text, IN _eususagetype text, IN _eususerslist text, IN _acqlengthminutes integer, IN _infoonly boolean, IN _logdebugmessages boolean, IN _callinguser text, INOUT _message text, INOUT _returncode text) OWNER TO d3l243;

