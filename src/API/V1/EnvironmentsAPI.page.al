page 70809 "LH ACM Environments API"
{
    AboutText = 'Managed Customer Tenant Environments';
    APIGroup = 'acm';
    APIPublisher = 'lh';
    APIVersion = 'v1.0';
    ApplicationArea = All;
    EntityCaption = 'Customer Environment';
    EntityName = 'customerEnvironment';
    EntitySetCaption = 'Customer Environments';
    EntitySetName = 'customerEnvironments';
    InsertAllowed = false;
    ODataKeyFields = SystemId;
    PageType = API;
    SourceTable = "LH ACM Customer Environment";

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field(systemId; Rec.SystemId)
                {
                }
                field(tenantID; Rec."Tenant ID")
                {
                    Caption = 'Tenant ID';
                }
                field(customerName; Rec."Customer Name")
                {
                    Caption = 'Customer Name';
                }
                field(environmentType; Rec."Environment Type")
                {
                    Caption = 'Environment Type';
                }
                field(environmentName; Rec."Environment Name")
                {
                    Caption = 'Environment Name';
                }
                field(internalName; Rec.Name)
                {
                }
                field(status; Rec.Status)
                {
                    Caption = 'Status';
                }
                field(location; Rec.Location)
                {
                    Caption = 'Location';
                }
                field(countryCode; Rec."Country Code")
                {
                    Caption = 'Country Code';
                }
                field(usedSizeGB; Rec."Used Size (GB)")
                {
                    Caption = 'Used Size (GB)';
                }
                field(upgradeDate; Rec."Upgrade Date")
                {
                    Caption = 'Upgrade Date';
                }
                field(version; Rec.Version)
                {
                    Caption = 'Version';
                }
                field(apps; Rec.Apps)
                {
                    Caption = 'Apps';
                }
                field(availableUpdateVersion; Rec."Available Update Version")
                {
                    Caption = 'Available Update Version';
                }
                field(currentUpgradeVersion; Rec."Current Upgrade Version")
                {
                    Caption = 'Current Upgrade Version';
                }
                field(enforcedUpdateStartDate; Rec."Enforced Update Start Date")
                {
                    Caption = 'Enforced Update Start Date';
                }
                field(currentPreferredEndTime; Rec."Preferred End Time")
                {
                    Caption = 'Preferred End Time';
                }
                field(currentPreferredStartTime; Rec."Preferred Start Time")
                {
                    Caption = 'Preferred Start Time';
                }
                field(domain; Rec.Domain)
                {
                    Caption = 'Domain';
                }
                field(geoName; Rec."Geo Name")
                {
                    Caption = 'Geo Name';
                }
                field(gracePeriodStartDate; Rec."Grace Period Start Date")
                {
                    Caption = 'Grace Period Start Date';
                }
                field(timeZoneId; Rec."Time Zone Id")
                {
                    Caption = 'Time Zone Id';
                }
                field(ringName; Rec."Ring Name")
                {
                    Caption = 'Ring Name';
                }
            }
        }
    }


    [ServiceEnabled]
    procedure CopyEnvironment(var ActionContext: WebServiceActionContext)
    var
        ActionLog: Record "LH ACM Action Log";
        Environment: Record "LH ACM Customer Environment";
        ActionLogMgr: Codeunit "LH ACM Action Log Manager";
        Operation: Interface "LH ACM Operation";
    begin
        Environment.GetBySystemId(Rec.SystemId);

        Operation := Enum::"LH ACM Operation"::"Copy Environment";
        Operation.InitializeActionLog(Environment."Tenant ID", Environment."Environment Type", Environment."Environment Name", Enum::"LH ACM Operation"::"Copy Environment", '', ActionLog);
        ActionLog.SetParameter('environmentName', Environment."Environment Name" + '_Copy');
        ActionLog.SetParameter('type', Environment."Environment Type");
        ActionLog.SetDescription();
        ActionLog.Modify(true);

        ActionLogMgr.ExecuteActionLog(ActionLog);

        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"LH ACM Action Log");
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;


    /// <summary>
    /// Sets the Upgrade Date and Version for the environment.
    /// </summary>
    /// <param name="ActionContext"></param>
    [ServiceEnabled]
    procedure SetUpgradeVersionDate(var ActionContext: WebServiceActionContext; NewTargetVersion: Text; NewScheduleUpdateDate: Date)
    var
        ActionLog: Record "LH ACM Action Log";
        Environment: Record "LH ACM Customer Environment";
        ActionLogMgr: Codeunit "LH ACM Action Log Manager";
        Operation: Interface "LH ACM Operation";
        TargetVersionLocal: Text;
        TargetVersionTypeLocal: Text;
    begin
        Environment.GetBySystemId(Rec.SystemId);

        Environment.CalcFields("Available Update Version");

        // Defaults
        if NewTargetVersion = '' then
            TargetVersionLocal := Environment."Available Update Version"
        else
            TargetVersionLocal := NewTargetVersion;

        if TargetVersionLocal = '' then
            TargetVersionLocal := Environment.Version;

        TargetVersionTypeLocal := 'GA';

        Operation := Enum::"LH ACM Operation"::"Schedule Environment Update";
        Operation.InitializeActionLog(
                Environment."Tenant ID",
                Environment."Environment Type",
                Environment."Environment Name",
                Enum::"LH ACM Operation"::"Schedule Environment Update",
                '',
                ActionLog);

        ActionLog.SetParameter('targetVersionType', TargetVersionTypeLocal);
        ActionLog.SetParameter('targetVersion', TargetVersionLocal);
        ActionLog.SetParameter('ignoreUpdateWindow', Format(false));
        if NewScheduleUpdateDate <> 0D then
            ActionLog.SetParameter('selectedDateTime', Format(NewScheduleUpdateDate, 0, 9));

        ActionLog.SetDescription();
        ActionLog.Modify(true);

        ActionLogMgr.ExecuteActionLog(ActionLog);

        // Return an appropriate result code (no body necessary)
        actionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;

    /// <summary>
    /// Sets the preferred upgrade start and end date/time for the environment.
    /// </summary>
    /// <param name="ActionContext"></param>
    [ServiceEnabled]
    procedure SetUpgradeStartEndDate(StartTime: Text; EndTime: Text)
    var
        ActionLog: Record "LH ACM Action Log";
        Environment: Record "LH ACM Customer Environment";
        ActionLogMgr: Codeunit "LH ACM Action Log Manager";
        TimeZone: Codeunit "Time Zone";
        EndDateTime, StartDateTime, LocalStartDateTime, LocalEndDateTime : DateTime;
        Operation: Interface "LH ACM Operation";
        TimeZoneOffset: Duration;
        ParametersMissingErr: Label 'Either Start Time or End Time must be provided.';
    begin
        Environment.GetBySystemId(Rec.SystemId);

        // Defaults
        if (StartTime = '') and (EndTime = '') then
            Error(ParametersMissingErr);

        Operation := Enum::"LH ACM Operation"::"Set Update Settings";
        Operation.InitializeActionLog(
                Environment."Tenant ID",
                Environment."Environment Type",
                Environment."Environment Name",
                Enum::"LH ACM Operation"::"Set Update Settings",
                '',
                ActionLog);


        if StartTime <> '' then
            if not Evaluate(StartDateTime, StartTime.Trim(), 9) then
                Error('Invalid start time format: %1. Expected ISO 8601 format like 2025-11-20T07:00:00Z', StartTime);

        if EndTime <> '' then
            if not Evaluate(EndDateTime, EndTime.Trim(), 9) then
                Error('Invalid end time format: %1. Expected ISO 8601 format like 2025-11-20T22:00:00Z', EndTime);

        // Convert UTC DateTime to environment's timezone, then extract Time
        if StartDateTime <> 0DT then begin
            TimeZoneOffset := TimeZone.GetTimezoneOffset(StartDateTime, Environment."Time Zone Id");
            LocalStartDateTime := StartDateTime + TimeZoneOffset;
            ActionLog.SetParameter('PreferredStartTime', Format(LocalStartDateTime, 0, '<Hours24,2><Filler Character,0>:<Minutes,2>'));
        end else
            ActionLog.SetParameter('PreferredStartTime', Format(Environment."Preferred Start Time", 0, '<Hours24,2><Filler Character,0>:<Minutes,2>'));

        if EndDateTime <> 0DT then begin
            TimeZoneOffset := TimeZone.GetTimezoneOffset(EndDateTime, Environment."Time Zone Id");
            LocalEndDateTime := EndDateTime + TimeZoneOffset;
            ActionLog.SetParameter('PreferredEndTime', Format(LocalEndDateTime, 0, '<Hours24,2><Filler Character,0>:<Minutes,2>'));
        end else
            ActionLog.SetParameter('PreferredEndTime', Format(Environment."Preferred End Time", 0, '<Hours24,2><Filler Character,0>:<Minutes,2>'));

        ActionLog.SetParameter('timeZoneId', Environment."Time Zone Id");
        ActionLog.SetDescription();
        ActionLog.Modify(true);

        ActionLogMgr.ExecuteActionLog(ActionLog);
    end;
}