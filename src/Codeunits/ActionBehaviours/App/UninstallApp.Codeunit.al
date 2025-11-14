codeunit 70822 "LH ACM Uninstall App Operation" implements "LH ACM Operation"
{
    procedure InitializeActionLog(TenantId: Text[50]; EnvironmentType: Text[20]; EnvironmentName: Text[50]; OperationType: Enum "LH ACM Operation"; AppId: Text[50]; var ActionLog: Record "LH ACM Action Log")
    var
        DefaultOperation: Codeunit "LH ACM Default Operation";
    begin
        DefaultOperation.InitializeActionLog(TenantId, EnvironmentType, EnvironmentName, OperationType, AppId, ActionLog);
    end;

    procedure SetOperationParameters(var ActionLog: Record "LH ACM Action Log")
    begin
        // Parameters must be set externally: useEnvironmentUpdateWindow, uninstallDependents, deleteData
    end;

    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    var
        RequestBody: JsonObject;
    begin
        // Use environment update window
        RequestBody.Add('useEnvironmentUpdateWindow', ActionLog.GetParameter('useEnvironmentUpdateWindow') = 'Yes');

        // Uninstall dependents
        RequestBody.Add('uninstallDependents', ActionLog.GetParameter('uninstallDependents') = 'Yes');

        // Delete data
        RequestBody.Add('deleteData', ActionLog.GetParameter('deleteData') = 'Yes');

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

        Response := AdminCentreAPI.UnInstallApp(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog."App Id", RequestBody);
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

        exit(true);
    end;

    local procedure GetDefaultErrorMessage(): Text
    begin
        exit('Failed to uninstall app');
    end;

    procedure PollOperation(var ActionLog: Record "LH ACM Action Log")
    var
        ActionLogOppScan: Codeunit "LH ACM Action Log Opp Queue";
    begin
        ActionLogOppScan.PollApp(ActionLog);
    end;

    procedure HandleSuccessUpdate(var ActionLog: Record "LH ACM Action Log"; Response: Text)
    var
        EnvironmentApp: Record "LH ACM Environment App";
    begin
        if ActionLog.Status <> ActionLog.Status::Completed then
            exit;

        if not EnvironmentApp.Get(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog."App Id") then
            exit;

        EnvironmentApp.Delete(true);
    end;

    procedure GetDescription(var ActionLog: Record "LH ACM Action Log"): Text[250]
    begin
        exit(StrSubstNo('Uninstalling %1', ActionLog."App Name"));
    end;
}
