--
-- Name: get_service_center_use_type(text, text, text, text, integer, text, text, numeric, text, text, text); Type: FUNCTION; Schema: public; Owner: d3l243
--

CREATE OR REPLACE FUNCTION public.get_service_center_use_type(_datasetname text, _experimentname text, _campaignname text, _datasettypename text, _datasetratingid integer, _instrumentname text, _instrumentgroupname text, _acqlengthminutes numeric, _separationtypename text, _separationgroupname text, _sampletypename text) RETURNS smallint
    LANGUAGE plpgsql
    AS $$
/****************************************************
**
**  Desc:
**      Determines the service center use type for the given set of metadata
**
**      Service types (tracked via table svc.t_service_type):
**
**      ID     Service Type                         Description
**      --     ------------                         -----------
**      0      Undefined                            Undefined
**      1      None                                 Not a service center tracked requested run or dataset
**      25     Ambiguous                            Unable to auto-determine the correct service type
**      100    Peptides: Advanced MS                Astral or timsTOF_SCP; any nanoPOTS sample run on Astral or timsTOF_SCP (in FY26 this was Peptides: Short Advanced MS)
**      101    Peptides: Short Standard MS          HFX, Lumos, Eclipse, or Exploris with separation time <= 60 minutes; all SRM and MRM; separation type LC-Nano-
**      103    Peptides: Long Standard MS           HFX, Lumos, Eclipse, or Exploris with separation time > 60 minutes; any nanoPOTS sample not run on Astral or timsTOF_SCP
**      104    MALDI                                MALDI (run count = hr count); includes timsTOFFlex02_Imaging
**      110    Peptides: Screening MS               All Orbitraps (including timsTOF_SCP), separation time <= 5 minutes (ultra fast), or infusion
**      113    GC-MS                                GC-MS
**      114    Lipids and Metabolites               Lipids and Metabolites
**
**      Discontinued in FY27:
**      102    Peptides: Long Advanced MS           Astral or timsTOF_SCP with separation time > 60 minutes
**      111    Lipids                               Lipids
**      112    Metabolites                          Metabolites
**
**  Arguments:
**    _datasetName              Dataset name (ignored if an empty string)
**    _experimentName           Experiment name
**    _campaignName             Campaign name
**    _datasetTypeName          Dataset type name
**    _datasetRatingID          Dataset rating ID (see t_dataset_rating_name)
**    _instrumentName           Instrument name
**    _instrumentGroupName      Instrument group name
**    _acqLengthMinutes         Acquisition time, in minutes (for requested runs, this is based on the expected acquisition length, as defined by the request's separation group)
**    _separationTypeName       Separation type name
**    _separationGroupName      Separation group name
**    _sampleTypeName           Sample type name (see t_secondary_sep_sample_type and sample_type_id in t_secondary_sep)
**
**  Logic:
**      - If dataset rating is -7 or -6 (Rerun),                                      service_type is 1 (None)
**      - If dataset rating is -5 or -4 (Not Released),                               service_type is 1 (None)
**      - If dataset rating is -2 (Data Files Missing),                               service_type is 1 (None)
**      - If dataset rating is -1 (No Data aka Blank/Bad),                            service_type is 1 (None)
**      - If dataset rating is  6 (Exclude From Service Center),                      service_type is 1 (None)
**      - If dataset rating is  7 (Method Development),                               service_type is 1 (None)
**      - If dataset type is 'DataFiles' or 'Tracking',                               service_type is 1 (None)
**      - If instrument name starts with 'External',                                  service_type is 1 (None)
**      - If the instrument has Service_Center_Eligible = false in t_instrument_name, service_type is 1 (None)
**      - If experiment name is 'Blank',                                              service_type is 1 (None)
**      - If campaign name is QC_Mammalian, QC-Standard, or QC-Shew-Standard,         service_type is 1 (None)
**      - If dataset name or experiment name starts with QC_Mam, QC_Metab, QC_Shew, or QC_BTLE, service_type is 1
**      - If dataset type is MRM, service_type is 101
**      - If instrument group contains GC, service_type is 113
**      - If instrument group is Agilent_QQQ, service_type is 113
**      - If dataset type contains GC or is EI-HMS, service_type is 113
**      - If dataset type contains MALDI, service_type is 104
**      - If instrument group contains MALDI or is EMSL_QExactive_Imaging or timsTOF_Flex, service_type is 104 (this includes MALDI_timsTOF_Imaging)
**      - If separation type or separation group is 'LC-Nano-Lipidomics' or 'LC-Nano-Metabolomics', service_type is 101
**      - If separation type or separation group is 'LC-metabolomics_Hormones' or 'LC-metabolomics_Oxylipids', service_type is 114 (later in 2026, LC-metabolomics_Oxylipids will be type 101)
**      - If sample_type for the separation type is Lipids, service_type is 114
**      - If sample_type for the separation type is Metabolites, service_type is 114
**      - If sample_type for the separation type is Glycans, service_type is 103 (long standard peptides)
**      - If acquisition time is 5 minutes or shorter, type is 110
**      - If separation type or separation group has '-NanoPot', service_type is 100
**      - If instrument group is Astral or timsTOF_SCP, service_type is 100
**      - If instrument group is Ascend, Eclipse, Exploris, Lumos, QEHFX, QExactive, VelosOrbi and separation time is > 60 minutes, service_type is 103
**      - If instrument group is Ascend, Eclipse, Exploris, Lumos, QEHFX, QExactive, VelosOrbi and separation time is <= 60 minutes, service_type is 101
**      - Otherwise, set service_type to Ambiguous
**
**  Example usage:
**      SELECT *
**      FROM get_service_center_use_type (
**           _datasetName => 'QC_Mam_23_01_R08_27June25_Monty_ES906_1602_70SPD',
**           _experimentName => 'QC_Mam_23_01',
**           _campaignName => 'QC_Mammalian',
**           _datasetTypeName => 'DIA-HMS-HCD-HMSn',
**           _datasetRatingID => 5,
**           _instrumentName => 'Astral01',
**           _instrumentGroupName => 'Astral',
**           _acqLengthMinutes => 14,
**           _separationTypeName => 'LC-Neo-Formic_20Min',
**           _separationGroupName => 'LC-Formic_20min',
**           _sampleTypeName => 'Peptides'
**      );
**
**      SELECT *
**      FROM get_service_center_use_type (
**           _datasetName => 'MoTrPAC_HM_CompRef_Plex01_G_f18_18Jan23_Bart_BEH-CoA-23-11-12',
**           _experimentName => 'MoTrPAC_HM_CompRef_Plex01_G_f18',
**           _campaignName => 'MoTrPAC',
**           _datasetTypeName => 'HMS-HCD-HMSn',
**           _datasetRatingID => 5,
**           _instrumentName => 'Exploris02',
**           _instrumentGroupName => 'Exploris',
**           _acqLengthMinutes => 120,
**           _separationTypeName => 'LC-Dionex-Formic_2hr',
**           _separationGroupName => 'LC-Formic_2hr ',
**           _sampleTypeName => 'Peptides'
**      );
**
**      -- Note that function get_dataset_svc_center_use_type references this function
**
**      SELECT DS.dataset_id,
**             DS.dataset,
**             InstName.instrument,
**             DS.service_type_id,
**             get_dataset_svc_center_use_type(DS.dataset_id),
**             DS.acq_length_minutes,
**             DS.svc_center_report_state_id,
**             DS.created
**      FROM t_dataset DS
**           INNER JOIN t_instrument_name InstName
**             ON DS.instrument_id = InstName.instrument_id
**      WHERE DS.created >= CURRENT_TIMESTAMP - Interval '2 months' AND
**            DS.dataset_type_id <> 100 AND         -- Exclude tracking datasets
**            DS.service_type_id <> get_dataset_svc_center_use_type(dataset_id)
**      ORDER BY dataset_id DESC;
**
**  Auth:   mem
**  Date:   06/28/2025 mem - Initial release
**          07/19/2025 mem - Return service type ID 1 (None) when the dataset type is 'DataFiles' or 'Tracking'
**          07/31/2025 mem - Change service type IDs to range from 100 to 107 instead of 2 to 9
**                         - Use > 60 instead of >= 60 when differentiating between "short" or "long" peptide ID
**          08/06/2025 mem - Change service type IDs (MALDI is now 104, Peptide Screening is now 110, Lipids is now 111, Metabolites is new at 112, GC-MS is now 113)
**          08/15/2025 mem - Assign service type 1 when the dataset rating is 6 (Exclude From Service Center)
**                         - No longer use service type 1 when the experiment's campaign is Blank; only use 1 if the experiment name is "Blank"
**                         - Assign 1 for service type if the dataset's instrument is not service center eligible
**          08/20/2025 mem - Reference schema svc instead of cc
**          08/21/2025 mem - Rename function
**          09/17/2025 mem - Change long NanoPOTS to type 103 (Peptides: Long Standard MS)
**                         - Return service type ID 1 if the dataset rating is 7 (Method Development)
**          09/24/2025 mem - Return service type ID 1 if the dataset rating is -7 (Rerun, superseded) or -6 (Rerun, good data)
**          10/01/2025 mem - Return service type ID 1 for QC_HeLa datasets
**                         - Return service type ID 1 for GCMS_FAMEs and GCMS_Blank datasets
**          10/22/2025 mem - Return service type 101 or 103 for IMS datasets that are not metabolites, lipids, or separation time <= 5 minutes
**          11/07/2025 mem - Rename intrument group to EMSL_QExactive_Imaging
**          02/02/2026 mem - Treat timsTOF_Flex and timsTOF_SCP the same as Astral (previously, timsTOF_Flex was always service type 104, but now it is 100, 102, or 110)
**          02/03/2026 mem - Change _acqLengthMinutes to numeric
**                         - Round acq length minutes to the nearest minute if at least 5 minutes long
**          02/04/2026 mem - Switch back to always using service type 104 for timsTOF_Flex
**          02/17/2026 mem - If separation type or separation group is 'LC-Nano-Lipidomics' or 'LC-Nano-Metabolomics', service_type is 101
**          02/24/2026 mem - Check for separation type or separation group 'LC-Nano-Lipidomics' or 'LC-Nano-Metabolomics' before checking for sample type "Lipids" or "Metabolites"
**          03/02/2026 mem - If separation type or separation group is 'LC-metabolomics_Hormones' or 'LC-metabolomics_Oxylipids', service_type is 111 (later in 2026, LC-metabolomics_Oxylipids will be type 101)
**          03/25/2026 mem - Update logic for nanoPOTS samples to use type 100 for Astral or timsTOF and type 103 for any other instrument
**          09/29/2026 mem - Remove type 102 and instead treat matching datasets as type 100 (Peptides: Advanced MS)
**                         - Treat Lipids and Metabolites as type 114, disabling types 111 (Lipids) and 112 (Metabolites)
**          10/27/2026 mem - Use service type ID 110 for separation group/type 'ISO_HILIC_5min'
**          11/23/2026 mem - Treat LC-Metabolomics separation group/types as type 114 (but only if they are not LC-Nano)
**          12/12/2026 mem - Use Like when checking for an 'MRM' dataset type (to allow for matching 'MRM_Placeholder_Dataset')
**          12/16/2026 mem - Ignore acquisition length when dataset type ends with '_PlaceholderDataset'
**
*****************************************************/
DECLARE
    _logErrors       boolean := false;
    _dataset         citext;
    _experiment      citext;
    _campaign        citext;
    _datasetType     citext;
    _instrument      citext;
    _instrumentGroup citext;
    _sampleType      citext;
    _separationType  citext;
    _separationGroup citext;
    _serviceCenterInstrument boolean;

    _sqlState text;
    _exceptionMessage text;
    _exceptionDetail text;
    _exceptionContext text;
    _message text;
    _returnCode text;
BEGIN
    ---------------------------------------------------
    -- Validate the inputs
    ---------------------------------------------------

    _datasetName         := Trim(Coalesce(_datasetName, ''));
    _experimentName      := Trim(Coalesce(_experimentName, ''));
    _campaignName        := Trim(Coalesce(_campaignName, ''));
    _datasetTypeName     := Trim(Coalesce(_datasetTypeName, ''));
    _datasetRatingID     := Coalesce(_datasetRatingID, 0);
    _instrumentName      := Trim(Coalesce(_instrumentName, ''));
    _instrumentGroupName := Trim(Coalesce(_instrumentGroupName, ''));
    _acqLengthMinutes    := Coalesce(_acqLengthMinutes, 0);
    _separationTypeName  := Trim(Coalesce(_separationTypeName, ''));
    _separationGroupName := Trim(Coalesce(_separationGroupName, ''));
    _sampleTypeName      := Trim(Coalesce(_sampleTypeName, ''));

    _logErrors := true;

    ---------------------------------------------------
    -- Initialize the citext versions of several names
    ---------------------------------------------------

    _dataset         := _datasetName;
    _experiment      := _experimentName;
    _campaign        := _campaignName;
    _datasetType     := _datasetTypeName;
    _instrument      := _instrumentName;
    _instrumentGroup := _instrumentGroupName;
    _separationType  := _separationTypeName;
    _separationGroup := _separationGroupName;
    _sampleType      := _sampleTypeName;

    ---------------------------------------------------
    -- Round acq length minutes to the nearest minute if at least 5 minutes long
    ---------------------------------------------------

    If _acqLengthMinutes >= 5 Then
        _acqLengthMinutes = Round(_acqLengthMinutes, 0);
    End If;

    ---------------------------------------------------
    -- Lookup sample type name if not defined, but separation type is defined
    ---------------------------------------------------

    If _sampleType = '' And _separationType <> '' Then
        SELECT SST.name
        INTO _sampleType
        FROM t_secondary_sep SS
             INNER JOIN t_secondary_sep_sample_type SST
               ON SS.sample_type_id = SST.sample_type_id
        WHERE separation_type = _separationType;

        _sampleType := Trim(Coalesce(_sampleType, ''));
    End If;

    ---------------------------------------------------
    -- Determine the service type ID
    ---------------------------------------------------

    -- Check for a dataset rating of 'Not Released' or 'Not released (allow analysis)'
    If _datasetRatingID IN (-4, -5) Then
        RETURN 1;       -- Service type: None
    End If;

    -- Check for a dataset rating of 'Rerun (Superseded)' or 'Rerun (Good Data)'
    If _datasetRatingID IN (-6, -7) Then
        RETURN 1;       -- Service type: None
    End If;

    -- Check for a dataset rating of 'No Data (Blank/Bad)'
    If _datasetRatingID = -1 Then
        RETURN 1;       -- Service type: None
    End If;

    -- Check for a dataset rating of 'Data Files Missing'
    If _datasetRatingID = -2 Then
        RETURN 1;       -- Service type: None
    End If;

    -- Check for a dataset rating of 'Exclude From Service Center'
    If _datasetRatingID = 6 Then
        RETURN 1;       -- Service type: None
    End If;

    -- Check for a dataset rating of 'Method Development'
    If _datasetRatingID = 7 Then
        RETURN 1;       -- Service type: None
    End If;

    -- Check for a dataset associated with an External instrument
    If _instrument LIKE 'External%' Then
        RETURN 1;       -- Service type: None
    End If;

    If _instrument <> '' Then
        -- Check for a service center eligible instrument
        SELECT Service_Center_Eligible
        INTO _serviceCenterInstrument
        FROM t_instrument_name
        WHERE instrument = _instrument;

        If Not FOUND Then
            -- Instrument not found
            RETURN 25;      -- Ambiguous
        End If;

        If Not _serviceCenterInstrument Then
            RETURN 1;       -- Service type: None
        End If;
    End If;

    -- Check for the 'Blank' experiment
    If _experiment = 'Blank' Then
        RETURN 1;       -- Service type: None
    End If;

    If _experimentName <> '' And _campaignName = '' Then
        -- Lookup the campaign for the experiment
        SELECT C.campaign
        INTO _campaign
        FROM t_experiments E
             INNER JOIN t_campaign C
               ON E.campaign_id = C.campaign_id
        WHERE experiment = _experiment;

        _campaign := Coalesce(_campaign, '');
    End If;

    -- Check for a QC campaign
    If _campaign IN ('QC_Mammalian', 'QC-Standard', 'QC-Shew-Standard') Then
        RETURN 1;       -- Service type: None
    End If;

    -- Check for dataset name or experiment name starting with a QC sample type name
    If _dataset    LIKE 'QC_BTLE%'  OR
       _experiment LIKE 'QC_BTLE%'  OR
       _dataset    LIKE 'QC_HeLa%'  OR
       _experiment LIKE 'QC_HeLa%'  OR
       _dataset    LIKE 'QC_Mam%'   OR
       _experiment LIKE 'QC_Mam%'   OR
       _dataset    LIKE 'QC_Metab%' OR
       _experiment LIKE 'QC_Metab%' OR
       _dataset    LIKE 'QC_Shew%'  OR
       _experiment LIKE 'QC_Shew%'
    Then
        RETURN 1;       -- Service type: None
    End If;

    -- Check for dataset name matching a GCMS FAMEs or Blank dataset
    If _dataset LIKE 'GCMS_FAMEs%' OR
       _dataset LIKE 'GCMS_Blank%'
    Then
        RETURN 1;       -- Service type: None
    End If;

    -- Check for a data package based dataset (which has dataset type 'DataFiles') or a tracking dataset
    If _datasetType IN ('DataFiles', 'Tracking') Then
        RETURN 1;       -- Service type: None
    End If;

    -- Check for LC-metabolomics datasets
    If _separationType  LIKE 'LC%Metabolomics%' And NOT _separationType  LIKE 'LC-Nano%' OR
       _separationGroup LIKE 'LC%Metabolomics%' And NOT _separationGroup LIKE 'LC-Nano%'
    Then
        RETURN 114;       -- Lipids or Metabolites
    End If;

    -- Check for an MRM (aka SRM) dataset
    If _datasetType LIKE 'MRM%' Then
        RETURN 101;       -- Peptides: Short standard MS
    End If;

    -- Check for a GC instrument group
    If _instrumentGroup LIKE '%GC%' OR _instrumentGroup = 'Agilent_QQQ' Then
        RETURN 113;       -- GC-MS
    End If;

    -- Check for a GC dataset
    If _datasetType LIKE '%GC%' OR _datasetType LIKE 'EI-HMS%' Then
        RETURN 113;       -- GC-MS
    End If;

    -- Check for a MALDI dataset
    If _datasetType LIKE '%MALDI%' Then
        RETURN 104;       -- MALDI
    End If;

    -- Check for a MALDI instrument group (this includes MALDI_timsTOF_Imaging)
    If _instrumentGroup LIKE '%MALDI%' OR _instrumentGroup IN ('EMSL_QExactive_Imaging', 'timsTOF_Flex') Then
        RETURN 104;       -- MALDI
    End If;

    -- Check for LC-Nano datasets
    If _separationType IN ('LC-Nano-Lipidomics', 'LC-Nano-Metabolomics') OR _separationGroup IN ('LC-Nano-Lipidomics', 'LC-Nano-Metabolomics') Then
        RETURN 101;   -- Peptides: Short Standard MS
    End If;

    -- Check for ISO_HILIC_5min datasets
    If _separationType IN ('ISO_HILIC_5min') OR _separationGroup IN ('ISO_HILIC_5min') Then
        RETURN 110;   -- Peptides: Screening MS
    End If;

    -- Check for a lipid sample
    If _sampleType IN ('Lipids') Then
        RETURN 114;       -- Lipids
    End If;

    -- Check for a metabolite sample
    If _sampleType IN ('Metabolites') Then
        RETURN 114;       -- Metabolites
    End If;

    -- Check for a glycan sample
    If _sampleType IN ('Glycans') Then
        RETURN 103;       -- Peptides: Long Standard MS
    End If;

    -- Check for an undefined acquisition length
    If _acqLengthMinutes <= 0 AND Not _datasetType LIKE '%_PlaceholderDataset' Then
        RETURN 25;      -- Ambiguous
    End If;

    -- Check for short datasets
    -- Do not assign type 110 to Placeholder Datasets that have an acquisition length of 0 minutes
    If _acqLengthMinutes <= 5 And Not (_acqLengthMinutes <= 0 AND _datasetType LIKE '%_PlaceholderDataset') Then
        RETURN 110;       -- Peptides: Screening MS
    End If;

    -- Check for NanoPots datasets (note that 'timsTOF_Flex' datasets were handled above)
    If _separationType LIKE '%NanoPot%' OR _separationGroup LIKE '%NanoPot%' Then
        If _instrumentGroup LIKE '%Astral%' OR _instrumentGroup LIKE 'timsTOF%' Then
            RETURN 100;   -- Peptides: Short Advanced MS
        Else
            RETURN 103;   -- Peptides: Long Standard MS
        End If;
    End If;

    -- Check for Astral or timsTOF_SCP datasets
    If _instrumentGroup LIKE '%Astral%' OR _instrumentGroup LIKE 'timsTOF%' Then
        RETURN 100;   -- Peptides: Advanced MS
    End If;

    -- Check for an unrecognized timsTOF instrument group
    If _instrumentGroup LIKE '%timsTOF%' Then
        RETURN 25;      -- Ambiguous
    End If;

    -- Check for Orbitrap or IMS datasets
    If _instrumentGroup IN ('Ascend', 'Eclipse', 'Exploris', 'IMS', 'Lumos', 'QEHFX', 'QExactive', 'VelosOrbi') Then
        If _acqLengthMinutes <= 60 Then
            RETURN 101;   -- Peptides: Short Standard MS
        Else
            RETURN 103;   -- Peptides: Long Standard MS
        End If;
    End If;

    ---------------------------------------------------
    -- None of the criteria were matched, return service type 25
    ---------------------------------------------------

    RETURN 25; -- Ambiguous

EXCEPTION
    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS
            _sqlState         = returned_sqlstate,
            _exceptionMessage = message_text,
            _exceptionDetail  = pg_exception_detail,
            _exceptionContext = pg_exception_context;

    If _logErrors Then
        _message := local_error_handler (
                        _sqlState, _exceptionMessage, _exceptionDetail, _exceptionContext,
                        _callingProcLocation => '', _logError => true);
    Else
        _message := _exceptionMessage;
    End If;

    If Coalesce(_returnCode, '') = '' Then
        _returnCode := _sqlState;
    End If;

    If Position(_returnCode In _message) = 0 Then
        _message := format('%s (%s)', _message, _returnCode);
    End If;

    RAISE WARNING '%', _message;

    RETURN 25; -- Ambiguous
END
$$;


ALTER FUNCTION public.get_service_center_use_type(_datasetname text, _experimentname text, _campaignname text, _datasettypename text, _datasetratingid integer, _instrumentname text, _instrumentgroupname text, _acqlengthminutes numeric, _separationtypename text, _separationgroupname text, _sampletypename text) OWNER TO d3l243;

