codeunit 70823 "LH ACM Update App Operation" implements "LH ACM Operation"
{
    procedure InitializeActionLog(TenantId: Text[50]; EnvironmentType: Text[20]; EnvironmentName: Text[50]; OperationType: Enum "LH ACM Operation"; AppId: Text[50]; var ActionLog: Record "LH ACM Action Log")
    var
        DefaultOperation: Codeunit "LH ACM Default Operation";
    begin
        DefaultOperation.InitializeActionLog(TenantId, EnvironmentType, EnvironmentName, OperationType, AppId, ActionLog);
    end;

    procedure SetOperationParameters(var ActionLog: Record "LH ACM Action Log")
    begin
        // Parameters must be set externally: targetVersion, useEnvironmentUpdateWindow, allowPreviewVersion, installOrUpdateNeededDependencies
    end;

    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    var
        RequestBody: JsonObject;
    begin
        // Use environment update window
        RequestBody.Add('useEnvironmentUpdateWindow', ActionLog.GetParameter('useEnvironmentUpdateWindow') = 'Yes');

        // Target version - REQUIRED (no option to update to latest automatically)
        if ActionLog.GetParameter('targetVersion') <> '' then
            RequestBody.Add('targetVersion', ActionLog.GetParameter('targetVersion'))
        else
            Error('Target version is required for app updates');

        // Allow preview version
        RequestBody.Add('allowPreviewVersion', ActionLog.GetParameter('allowPreviewVersion') = 'Yes');

        // Install or update needed dependencies
        RequestBody.Add('installOrUpdateNeededDependencies', ActionLog.GetParameter('installOrUpdateNeededDependencies') = 'Yes');

        exit(RequestBody);
    end;

    procedure Execute(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";
        DefaultOperation: Codeunit "LH ACM Default Operation";
        RequestBody: JsonObject;
        Response: Text;
    begin
        ActionLog.Status := ActionLog.Status::"In Progress";
        ActionLog.Modify();
        Commit();

        RequestBody := BuildRequestBody(ActionLog);
        ActionLog.SetRequestBody(RequestBody);

        Response := AdminCentreAPI.UpdateApp(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog."App Id", RequestBody);
        exit(DefaultOperation.InitialiseOperation(Response, ActionLog, GetDefaultErrorMessage()));
    end;

    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        EnvironmentApp: Record "LH ACM Environment App";
    begin
        if ActionLog."App Id" = '' then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := 'App ID must be specified';
            ActionLog.Modify(true);
            exit(false);
        end;

        if not EnvironmentApp.Get(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog."App Id") then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := 'App not found in environment';
            ActionLog.Modify(true);
            exit(false);
        end;

        if ActionLog.GetParameter('targetVersion') = '' then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := 'Target version must be specified for app updates';
            ActionLog.Modify(true);
            exit(false);
        end;

        exit(true);
    end;

    local procedure GetDefaultErrorMessage(): Text
    begin
        exit('Failed to Update app');
    end;

    procedure PollOperation(var ActionLog: Record "LH ACM Action Log")
    var
        ActionLogOppScan: Codeunit "LH ACM Action Log Opp Queue";
    begin
        ActionLogOppScan.PollApp(ActionLog);
    end;

    procedure HandleSuccessUpdate(var ActionLog: Record "LH ACM Action Log"; Response: Text)
    var
        AppUpdate: Record "LH ACM App Update";
        EnvironmentApp: Record "LH ACM Environment App";
        JsonObject: JsonObject;
    begin
        if ActionLog.Status <> ActionLog.Status::Completed then
            exit;

        if not EnvironmentApp.Get(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog."App Id") then
            exit;

        JsonObject.ReadFrom(Response);
        EnvironmentApp."App Version" := JsonObject.GetText('targetAppVersion', false);
        EnvironmentApp.Modify(true);

        AppUpdate.SetRange("Tenant ID", ActionLog."Tenant ID");
        AppUpdate.SetRange("Environment Type", ActionLog."Environment Type");
        AppUpdate.SetRange("Environment Name", ActionLog."Environment Name");
        AppUpdate.SetRange("App ID", ActionLog."App Id");
        AppUpdate.SetRange("App Version", EnvironmentApp."App Version");
        AppUpdate.DeleteAll(true);
    end;

    procedure GetDescription(var ActionLog: Record "LH ACM Action Log"): Text[250]
    var
        TargetVersion: Text;
        DescriptionText: Text[250];
    begin
        TargetVersion := ActionLog.GetParameter('targetVersion');
        if TargetVersion <> '' then
            DescriptionText := StrSubstNo('Updating %1 to version %2', ActionLog."App Name", TargetVersion)
        else
            DescriptionText := StrSubstNo('Updating %1', ActionLog."App Name");
        exit(DescriptionText);
    end;
}
