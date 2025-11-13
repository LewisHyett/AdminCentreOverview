report 70800 "LH ACM Execute Operation"
{
    ApplicationArea = All;
    Caption = 'Execute Operation';
    ProcessingOnly = true;
    UsageCategory = Tasks;

    dataset
    {
        dataitem(EnvironmentApp; "LH ACM Environment App")
        {
            RequestFilterFields = "Tenant ID", "Environment Name", "App ID";

            trigger OnPreDataItem()
            begin
                // Only process apps for app-level operations
                case OperationType of
                    OperationType::"Update App",
                    OperationType::"Install App",
                    OperationType::"Uninstall App":
                        ; // Process apps
                    else
                        CurrReport.Break(); // Skip for environment-level operations
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                CreateAppActionLogEntry();
            end;
        }

        dataitem(CustomerEnvironment; "LH ACM Customer Environment")
        {
            RequestFilterFields = "Tenant ID", "Environment Name";

            trigger OnPreDataItem()
            begin
                // Only process environments for environment-level operations
                case OperationType of
                    OperationType::"Update App",
                    OperationType::"Install App",
                    OperationType::"Uninstall App":
                        CurrReport.Break();
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                CreateEnvironmentActionLogEntry();
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(OperationSelection)
                {
                    Caption = 'Operation';
                    field(OperationType; OperationType)
                    {
                        ApplicationArea = All;
                        Caption = 'Operation Type';
                        Editable = AllowOperationTypeChange;

                        trigger OnValidate()
                        begin
                            UpdateRequestPageVisibility();
                        end;
                    }
                }

                group(InstallAppOptions)
                {
                    Caption = 'Install App Options';
                    Visible = OperationType = OperationType::"Install App";

                    field(InstallTargetVersion; TargetVersion)
                    {
                        ApplicationArea = All;
                        Caption = 'Target Version';
                        ToolTip = 'Specify version to install or leave blank for latest';
                    }
                    field(InstallUseUpdateWindow; UseEnvironmentUpdateWindow)
                    {
                        ApplicationArea = All;
                        Caption = 'Use Environment Update Window';
                    }
                    field(AllowPreviewVersion; AllowPreviewVersion)
                    {
                        ApplicationArea = All;
                        Caption = 'Allow Preview Version';
                    }
                    field(InstallDependencies; InstallOrUpdateDependencies)
                    {
                        ApplicationArea = All;
                        Caption = 'Install/Update Dependencies';
                    }
                    field(LanguageId; LanguageId)
                    {
                        ApplicationArea = All;
                        Caption = 'Language ID (e.g., en-US)';
                    }
                }

                group(UninstallAppOptions)
                {
                    Caption = 'Uninstall App Options';
                    Visible = OperationType = OperationType::"Uninstall App";

                    field(UninstallUseUpdateWindow; UseEnvironmentUpdateWindow)
                    {
                        ApplicationArea = All;
                        Caption = 'Use Environment Update Window';
                    }
                    field(UninstallDependents; UninstallDependents)
                    {
                        ApplicationArea = All;
                        Caption = 'Uninstall Dependents';
                    }
                    field(DeleteData; DeleteData)
                    {
                        ApplicationArea = All;
                        Caption = 'Delete Data';
                        ToolTip = 'WARNING: This will permanently delete all data for this app';
                    }
                }

                group(UpdateAppOptions)
                {
                    Caption = 'Update App Options';
                    Visible = OperationType = OperationType::"Update App";

                    field(UpdateTargetVersion; TargetVersion)
                    {
                        ApplicationArea = All;
                        Caption = 'Target Version';
                        InstructionalText = 'Leave blank to update to latest available version.';
                        ToolTip = 'Specify version to update to. Leave blank to update to latest';
                    }
                    field(UpdateUseUpdateWindow; UseEnvironmentUpdateWindow)
                    {
                        ApplicationArea = All;
                        Caption = 'Use Environment Update Window';
                    }
                    field(UpdateAllowPreview; AllowPreviewVersion)
                    {
                        ApplicationArea = All;
                        Caption = 'Allow Preview Version';
                    }
                    field(UpdateDependencies; InstallOrUpdateDependencies)
                    {
                        ApplicationArea = All;
                        Caption = 'Install/Update Dependencies';
                    }
                }
                group(CancelAppUpdateOptions)
                {
                    Caption = 'Cancel App Update Options';
                    Visible = OperationType = OperationType::"Cancel App Update";
                    field(ScheduledOperationId; OperationId)
                    {
                        ApplicationArea = All;
                        Caption = 'Scheduled Operation ID';
                        InstructionalText = 'Specify the ID of the scheduled update operation to cancel. Leave this blank to let the system determine this.';
                        ToolTip = 'Specify the ID of the scheduled update operation to cancel. Leave this blank to let the system determine this if the update was scheduled from Business Central.';
                    }
                }

                group(CopyEnvironmentOptions)
                {
                    Caption = 'Copy Environment Options';
                    Visible = OperationType = OperationType::"Copy Environment";

                    field(TargetEnvironmentName; TargetEnvironmentName)
                    {
                        ApplicationArea = All;
                        Caption = 'Target Environment Name';
                    }
                    field(EnvironmentType; EnvironmentType)
                    {
                        ApplicationArea = All;
                        Caption = 'Environment Type';
                    }
                }

                group(RestoreEnvironmentOptions)
                {
                    Caption = 'Restore Environment Options';
                    Visible = OperationType = OperationType::"Restore Environment";
                    field(RestoreEnvironmentName; TargetEnvironmentName)
                    {
                        ApplicationArea = All;
                        Caption = 'Target Environment Name';
                    }
                    field(RestoreEnvironmentType; EnvironmentType)
                    {
                        ApplicationArea = All;
                        Caption = 'Environment Type';
                    }
                    field(RestorePointDateTime; RestorePointDateTime)
                    {
                        ApplicationArea = All;
                        Caption = 'Restore Point Date Time';
                        ToolTip = 'Specify the restore point or leave blank for latest available';
                        trigger OnAssistEdit()
                        var
                            JobQueueEntry: Record "Job Queue Entry";
                        begin
                            RestorePointDateTime := LookupDateTime(RestorePointDateTime);
                        end;
                    }
                }

                group(DeleteEnvironmentOptions)
                {
                    Caption = 'Delete Environment Confirmation';
                    Visible = OperationType = OperationType::"Delete Environment";
                    field(ConfirmDeleteWarning; ConfirmDeleteLbl)
                    {
                        ApplicationArea = All;
                        Editable = false;
                        ShowCaption = false;
                        Style = Attention;
                    }
                }

                group(RecoverEnvironmentOptions)
                {
                    Caption = 'Recover Environment Options';
                    Visible = OperationType = OperationType::"Recover Environment";
                    InstructionalText = 'This operation will attempt to recover a deleted environment within the retention period.';
                }
                group(SetEnvironmentVersion)
                {
                    Caption = 'Set Environment Version Options';
                    Visible = OperationType = OperationType::"Set Upgrade Values";

                    field(TargetVersion; TargetVersion)
                    {
                        ApplicationArea = All;
                        Caption = 'Target Version';
                        InstructionalText = '26.3 or 27.0 etc. Leave empty to set to latest available version.';
                    }
                    field(SetEnvtargetScheduledDateTime; ScheduledDateTime)
                    {
                        ApplicationArea = All;
                        Caption = 'Scheduled Date Time';
                    }
                    field(UseEnvironmentUpdateWindow; UseEnvironmentUpdateWindow)
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether the update window set for the environment may be ignored for this update';
                        Caption = 'Use Environment Update Window';
                    }
                }

                group(SetUpdateSettingsOptions)
                {
                    Caption = 'Set Update Settings Options';
                    Visible = OperationType = OperationType::"Set Update Settings";

                    field(PreferredStartTime; StartTime)
                    {
                        ApplicationArea = All;
                        Caption = 'Preferred Start Time';
                    }
                    field(PreferredEndTime; EndTime)
                    {
                        ApplicationArea = All;
                        Caption = 'Preferred End Time';
                    }
                }
                group(SetUpdateDateOptions)
                {
                    Caption = 'Set Update Date Options';
                    Visible = OperationType = OperationType::"Reschedule Upgrade";

                    field(RunOn; ScheduledDateTime)
                    {
                        ApplicationArea = All;
                        Caption = 'Run On';
                        ToolTip = 'Sets the date that the upgrade should be run on';
                    }
                    field(IgnoreUpgradeWindow; IgnoreUpgradeWindow)
                    {
                        ApplicationArea = All;
                        Caption = 'Ignore Upgrade Window';
                        ToolTip = 'Specifies if the upgrade window for the environment should be respected.';
                    }
                }
                group(ExecutionOptions)
                {
                    Caption = 'Execution';

                    field(ExecuteImmediately; ExecuteImmediately)
                    {
                        ApplicationArea = All;
                        Caption = 'Execute Immediately';
                        ToolTip = 'Execute the operations immediately, or just create action log entries';
                    }
                }
            }
        }
    }

    trigger OnInitReport()
    begin
        UpdateRequestPageVisibility();
        IgnoreUpdateWindow := false;
        ExecuteImmediately := true;
        AllowOperationTypeChange := true;
        UseEnvironmentUpdateWindow := true;
        AllowPreviewVersion := false;
        InstallOrUpdateDependencies := true;
    end;

    var
        AllowOperationTypeChange: Boolean;
        AllowPreviewVersion: Boolean;
        CopyEnvParams: Boolean;
        DeleteData: Boolean;
        DeleteEnvParams: Boolean;
        ExecuteImmediately: Boolean;
        IgnoreUpdateWindow: Boolean;
        IgnoreUpgradeWindow: Boolean;
        InstallAppParams: Boolean;
        InstallOrUpdateDependencies: Boolean;
        RestoreEnvParams: Boolean;
        UninstallAppParams: Boolean;
        UninstallDependents: Boolean;
        UpgradeAppParams: Boolean;
        UpgradeEnvParams: Boolean;
        UseEnvironmentUpdateWindow: Boolean;
        RestorePointDateTime: DateTime;
        RestorePointHour: Integer;
        RestorePointMinute: Integer;
        ScheduledDateTime: DateTime;
        PreferredEndTime: DateTime;
        StartTime: Time;
        EndTime: Time;
        OperationType: Enum "LH ACM Operation";
        ConfirmDeleteLbl: Label 'WARNING: This will permanently delete the selected environments!';
        EnvironmentType: Option Sandbox,Production;
        LanguageId: Text[20];
        TargetVersion: Text[50];
        TargetEnvironmentName: Text[100];
        CancelAppParams: Boolean;
        OperationId: Text;
        SetTargetVersionParams: Boolean;
        SetUpdateSettingsParams: Boolean;
        SetUpdateDateParams: Boolean;
        RecoverEnvironmentParams: Boolean;

    local procedure UpdateRequestPageVisibility()
    begin
        UpgradeAppParams := OperationType = OperationType::"Update App";
        InstallAppParams := OperationType = OperationType::"Install App";
        UninstallAppParams := OperationType = OperationType::"Uninstall App";
        CancelAppParams := OperationType = OperationType::"Cancel App Update";
        CopyEnvParams := OperationType = OperationType::"Copy Environment";
        RestoreEnvParams := OperationType = OperationType::"Restore Environment";
        DeleteEnvParams := OperationType = OperationType::"Delete Environment";
        SetTargetVersionParams := OperationType = OperationType::"Set Upgrade Values";
        SetUpdateSettingsParams := OperationType = OperationType::"Set Update Settings";
        SetUpdateDateParams := OperationType = OperationType::"Reschedule Upgrade";
        RecoverEnvironmentParams := OperationType = OperationType::"Recover Environment";
    end;

    local procedure CreateEnvironmentActionLogEntry()
    var
        ActionLog: Record "LH ACM Action Log";
        ActionLogMgr: Codeunit "LH ACM Action Log Manager";
    begin
        ActionLog.Init();
        ActionLog."Tenant ID" := CustomerEnvironment."Tenant ID";
        ActionLog."Environment Type" := CustomerEnvironment."Environment Type";
        ActionLog."Environment Name" := CustomerEnvironment."Environment Name";
        ActionLog.Operation := OperationType;
        ActionLog."Created Date Time" := CurrentDateTime;
        ActionLog."Created By" := UserId;
        ActionLog.Status := ActionLog.Status::Pending;
        ActionLog.Insert(true);

        CustomerEnvironment.CalcFields("Available Update Version");

        case OperationType of
            OperationType::"Copy Environment":
                begin
                    ActionLog.SetParameter('environmentName', TargetEnvironmentName);
                    ActionLog.SetParameter('type', Format(EnvironmentType));
                end;
            OperationType::"Delete Environment":
                begin
                    // No additional parameters needed
                end;
            OperationType::"Restore Environment":
                begin
                    if RestorePointDateTime = 0DT then
                        Error('Restore Point Date Time is required for restoring an environment');
                    ActionLog.SetParameter('environmentType', Format(EnvironmentType));
                    ActionLog.SetParameter('environmentName', TargetEnvironmentName);
                    ActionLog.SetParameter('pointInTime', Format(RestorePointDateTime, 0, 9));
                end;
            OperationType::"Recover Environment":
                begin
                    // No additional parameters needed
                end;
            OperationType::"Set Update Settings":
                begin
                    ActionLog.SetParameter('preferredStartTime', Format(StartTime));
                    ActionLog.SetParameter('preferredEndTime', Format(EndTime));
                    ActionLog.SetParameter('timeZoneId', CustomerEnvironment."Time Zone Id");
                end;
            OperationType::"Set Upgrade Values":
                begin
                    if TargetVersion <> '' then
                        ActionLog.SetParameter('targetVersion', TargetVersion)
                    else
                        ActionLog.SetParameter('targetVersion', CustomerEnvironment."Available Update Version");

                    ActionLog.SetParameter('targetVersionType', 'GA');
                    ActionLog.SetParameter('selectedDateTime', Format(ScheduledDateTime, 0, 9));
                    ActionLog.SetParameter('ignoreUpdateWindow', Format(not UseEnvironmentUpdateWindow));
                end;
            OperationType::"Reschedule Upgrade":
                begin
                    ActionLog.SetParameter('runOn', Format(ScheduledDateTime, 0, 9));
                    ActionLog.SetParameter('ignoreUpgradeWindow', Format(IgnoreUpgradeWindow));
                end;
        end;

        ActionLog.SetDescription();
        ActionLog.Modify(true);
        Commit();

        if ExecuteImmediately then
            ActionLogMgr.ExecuteActionLog(ActionLog);
    end;

    local procedure CreateAppActionLogEntry()
    var
        ActionLog: Record "LH ACM Action Log";
        ActionLogMgr: Codeunit "LH ACM Action Log Manager";
    begin
        ActionLog.Init();
        ActionLog."Tenant ID" := EnvironmentApp."Tenant ID";
        ActionLog."Environment Name" := EnvironmentApp."Environment Name";
        ActionLog.Operation := OperationType;
        ActionLog."Created Date Time" := CurrentDateTime;
        ActionLog."Created By" := UserId;
        ActionLog.Status := ActionLog.Status::Pending;
        ActionLog.Validate("App Id", EnvironmentApp."App ID");
        ActionLog.Insert(true);

        EnvironmentApp.CalcFields("Available Update Version");

        case OperationType of
            OperationType::"Install App":
                begin
                    if TargetVersion <> '' then
                        ActionLog.SetParameter('targetVersion', TargetVersion);
                    ActionLog.SetParameter('useEnvironmentUpdateWindow', Format(UseEnvironmentUpdateWindow));
                    ActionLog.SetParameter('allowPreviewVersion', Format(AllowPreviewVersion));
                    ActionLog.SetParameter('installOrUpdateNeededDependencies', Format(InstallOrUpdateDependencies));
                    ActionLog.SetParameter('acceptIsvEula', 'true');
                    if LanguageId <> '' then
                        ActionLog.SetParameter('languageId', LanguageId);
                end;
            OperationType::"Uninstall App":
                begin
                    ActionLog.SetParameter('useEnvironmentUpdateWindow', Format(UseEnvironmentUpdateWindow));
                    ActionLog.SetParameter('uninstallDependents', Format(UninstallDependents));
                    ActionLog.SetParameter('deleteData', Format(DeleteData));
                end;
            OperationType::"Update App":
                begin
                    if EnvironmentApp."Available Update Version" = '' then
                        exit;
                    ActionLog.SetParameter('targetVersion', EnvironmentApp."Available Update Version");
                    ActionLog.SetParameter('useEnvironmentUpdateWindow', Format(UseEnvironmentUpdateWindow));
                    ActionLog.SetParameter('allowPreviewVersion', Format(AllowPreviewVersion));
                    ActionLog.SetParameter('installOrUpdateNeededDependencies', Format(InstallOrUpdateDependencies));
                end;
            OperationType::"Cancel App Update":
                begin
                    ActionLog.SetParameter('scheduledOperationId', GetLastUpdateOperationId(EnvironmentApp."Tenant ID", EnvironmentApp."Environment Name", EnvironmentApp."App ID"));
                end;
        end;

        ActionLog.SetDescription();
        ActionLog.Modify(true);
        Commit();

        if ExecuteImmediately then
            ActionLogMgr.ExecuteActionLog(ActionLog);
    end;

    procedure SetOperationType(NewOperationType: Enum "LH ACM Operation")
    begin
        OperationType := NewOperationType;
        AllowOperationTypeChange := false;
    end;

    local procedure LookupDateTime(InitDateTime: DateTime): DateTime
    var
        DateTimeDialog: Page "Date-Time Dialog";
        NewDateTime: DateTime;
    begin
        NewDateTime := InitDateTime;
        DateTimeDialog.SetDateTime(RoundDateTime(InitDateTime, 1000));
        if DateTimeDialog.RunModal() = ACTION::OK then
            NewDateTime := DateTimeDialog.GetDateTime();
        exit(NewDateTime);
    end;

    local procedure GetLastUpdateOperationId(TenantID: Text[50]; EnvironmentName: Text[100]; AppID: Text[50]): Text
    var
        ActionLog: Record "LH ACM Action Log";
    begin
        ActionLog.SetRange("Tenant ID", TenantID);
        ActionLog.SetRange("Environment Name", EnvironmentName);
        ActionLog.SetRange("App Id", AppID);
        ActionLog.SetRange(Operation, OperationType::"Update App");
        ActionLog.SetFilter("Operation Status", '%1|%2', ActionLog."Operation Status"::Scheduled, ActionLog."Operation Status"::Running);
        if ActionLog.FindLast() then
            exit(ActionLog."Operation Id");
        exit('');
    end;
}
