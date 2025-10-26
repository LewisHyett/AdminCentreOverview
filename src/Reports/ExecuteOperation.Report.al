report 70800 "LH ACM Execute Operation"
{
    UsageCategory = Tasks;
    ApplicationArea = All;
    ProcessingOnly = true;
    Caption = 'Execute Operation';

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
                        Caption = 'Operation Type';
                        ApplicationArea = All;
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
                        Caption = 'Target Version';
                        ApplicationArea = All;
                        ToolTip = 'Specify version to install or leave blank for latest';
                    }
                    field(InstallUseUpdateWindow; UseEnvironmentUpdateWindow)
                    {
                        Caption = 'Use Environment Update Window';
                        ApplicationArea = All;
                    }
                    field(AllowPreviewVersion; AllowPreviewVersion)
                    {
                        Caption = 'Allow Preview Version';
                        ApplicationArea = All;
                    }
                    field(InstallDependencies; InstallOrUpdateDependencies)
                    {
                        Caption = 'Install/Update Dependencies';
                        ApplicationArea = All;
                    }
                    field(LanguageId; LanguageId)
                    {
                        Caption = 'Language ID (e.g., en-US)';
                        ApplicationArea = All;
                    }
                }

                group(UninstallAppOptions)
                {
                    Caption = 'Uninstall App Options';
                    Visible = OperationType = OperationType::"Uninstall App";

                    field(UninstallUseUpdateWindow; UseEnvironmentUpdateWindow)
                    {
                        Caption = 'Use Environment Update Window';
                        ApplicationArea = All;
                    }
                    field(UninstallDependents; UninstallDependents)
                    {
                        Caption = 'Uninstall Dependents';
                        ApplicationArea = All;
                    }
                    field(DeleteData; DeleteData)
                    {
                        Caption = 'Delete Data';
                        ApplicationArea = All;
                        ToolTip = 'WARNING: This will permanently delete all data for this app';
                    }
                }

                group(UpdateAppOptions)
                {
                    Caption = 'Update App Options';
                    Visible = OperationType = OperationType::"Update App";

                    field(UpdateTargetVersion; TargetVersion)
                    {
                        Caption = 'Target Version';
                        ApplicationArea = All;
                        ToolTip = 'Specify version to update to. Leave blank to update to latest';
                        InstructionalText = 'Leave blank to update to latest available version.';
                    }
                    field(UpdateUseUpdateWindow; UseEnvironmentUpdateWindow)
                    {
                        Caption = 'Use Environment Update Window';
                        ApplicationArea = All;
                    }
                    field(UpdateAllowPreview; AllowPreviewVersion)
                    {
                        Caption = 'Allow Preview Version';
                        ApplicationArea = All;
                    }
                    field(UpdateDependencies; InstallOrUpdateDependencies)
                    {
                        Caption = 'Install/Update Dependencies';
                        ApplicationArea = All;
                    }
                }

                group(CopyEnvironmentOptions)
                {
                    Caption = 'Copy Environment Options';
                    Visible = OperationType = OperationType::"Copy Environment";

                    field(TargetEnvironmentName; TargetEnvironmentName)
                    {
                        Caption = 'Target Environment Name';
                        ApplicationArea = All;
                    }
                    field(EnvironmentType; EnvironmentType)
                    {
                        Caption = 'Environment Type';
                        ApplicationArea = All;
                    }
                }

                group(UpgradeEnvironmentOptions)
                {
                    Caption = 'Upgrade Environment Options';
                    Visible = OperationType = OperationType::"Upgrade Environment";

                    field(ScheduledDateTime; ScheduledDateTime)
                    {
                        Caption = 'Scheduled Date Time';
                        ApplicationArea = All;
                    }
                    field(IgnoreUpgradeWindow; IgnoreUpgradeWindow)
                    {
                        Caption = 'Ignore Upgrade Window';
                        ApplicationArea = All;
                    }
                }

                group(RestoreEnvironmentOptions)
                {
                    Caption = 'Restore Environment Options';
                    Visible = OperationType = OperationType::"Restore Environment";

                    field(RestorePointDateTime; RestorePointDateTime)
                    {
                        Caption = 'Restore Point Date Time';
                        ApplicationArea = All;
                        ToolTip = 'Specify the restore point or leave blank for latest available';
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

                group(ExecutionOptions)
                {
                    Caption = 'Execution';

                    field(ExecuteImmediately; ExecuteImmediately)
                    {
                        Caption = 'Execute Immediately';
                        ApplicationArea = All;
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

    local procedure UpdateRequestPageVisibility()
    begin
        UpgradeAppParams := OperationType = OperationType::"Update App";
        InstallAppParams := OperationType = OperationType::"Install App";
        UninstallAppParams := OperationType = OperationType::"Uninstall App";
        CopyEnvParams := OperationType = OperationType::"Copy Environment";
        UpgradeEnvParams := (OperationType = OperationType::"Upgrade Environment") or (OperationType = OperationType::"Reschedule Update");
        RestoreEnvParams := OperationType = OperationType::"Restore Environment";
        DeleteEnvParams := OperationType = OperationType::"Delete Environment";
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
        end;

        ActionLog.Modify(true);
        Commit();

        if ExecuteImmediately then
            ActionLogMgr.ExecuteActionLog(ActionLog);
    end;

    local procedure CreateEnvironmentActionLogEntry()
    var
        ActionLog: Record "LH ACM Action Log";
        ActionLogMgr: Codeunit "LH ACM Action Log Manager";
    begin
        ActionLog.Init();
        ActionLog."Tenant ID" := CustomerEnvironment."Tenant ID";
        ActionLog."Environment Name" := CustomerEnvironment."Environment Name";
        ActionLog.Operation := OperationType;
        ActionLog."Created Date Time" := CurrentDateTime;
        ActionLog."Created By" := UserId;
        ActionLog.Status := ActionLog.Status::Pending;
        ActionLog.Insert(true);

        case OperationType of
            OperationType::"Copy Environment":
                begin
                    ActionLog.SetParameter('environmentName', TargetEnvironmentName);
                    ActionLog.SetParameter('type', Format(EnvironmentType));
                end;
            OperationType::"Upgrade Environment":
                begin
                    ActionLog.SetParameter('scheduledDateTime', Format(ScheduledDateTime, 0, 9));
                    ActionLog.SetParameter('ignoreUpgradeWindow', Format(IgnoreUpgradeWindow));
                end;
            OperationType::"Delete Environment":
                begin
                    // No additional parameters needed
                end;
            OperationType::"Restore Environment":
                begin
                    if RestorePointDateTime <> 0DT then
                        ActionLog.SetParameter('restorePointDateTime', Format(RestorePointDateTime, 0, 9));
                end;
            OperationType::"Reschedule Update":
                begin
                    ActionLog.SetParameter('scheduledDateTime', Format(ScheduledDateTime, 0, 9));
                    ActionLog.SetParameter('ignoreUpgradeWindow', Format(IgnoreUpgradeWindow));
                end;
        end;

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

    var
        OperationType: Enum "LH ACM Operation";
        TargetVersion: Text[50];
        IgnoreUpdateWindow: Boolean;
        TargetEnvironmentName: Text[100];
        EnvironmentType: Option Sandbox,Production;
        ScheduledDateTime: DateTime;
        IgnoreUpgradeWindow: Boolean;
        RestorePointDateTime: DateTime;
        ExecuteImmediately: Boolean;
        UpgradeAppParams: Boolean;
        CopyEnvParams: Boolean;
        UpgradeEnvParams: Boolean;
        RestoreEnvParams: Boolean;
        DeleteEnvParams: Boolean;
        InstallAppParams: Boolean;
        UninstallAppParams: Boolean;
        UpdateAppParams: Boolean;
        AllowOperationTypeChange: Boolean;
        UseEnvironmentUpdateWindow: Boolean;
        AllowPreviewVersion: Boolean;
        InstallOrUpdateDependencies: Boolean;
        LanguageId: Text[20];
        UninstallDependents: Boolean;
        DeleteData: Boolean;
        ConfirmDeleteLbl: Label 'WARNING: This will permanently delete the selected environments!';
}
