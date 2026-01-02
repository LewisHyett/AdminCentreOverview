codeunit 70814 "LH ACM Reschedule Upg. Date" implements "LH ACM Operation"
{
    procedure InitializeActionLog(TenantId: Text[50]; EnvironmentType: Text[20]; EnvironmentName: Text[50]; OperationType: Enum "LH ACM Operation"; AppId: Text[50]; var ActionLog: Record "LH ACM Action Log")
    var
        DefaultOperation: Codeunit "LH ACM Default Operation";
    begin
        DefaultOperation.InitializeActionLog(TenantId, EnvironmentType, EnvironmentName, OperationType, AppId, ActionLog);
    end;

    procedure SetOperationParameters(var ActionLog: Record "LH ACM Action Log")
    begin
        // Parameters must be set externally: runOn, ignoreUpgradeWindow
    end;

    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    var
        RequestBody: JsonObject;
    begin
        RequestBody.Add('runOn', ActionLog.GetParameter('runOn'));
        RequestBody.Add('ignoreUpgradeWindow', ActionLog.GetParameter('ignoreUpgradeWindow') = 'Yes');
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
        Response := AdminCentreAPI.SetUpdateDate(ActionLog."Tenant ID", ActionLog."Environment Name", RequestBody);
        exit(DefaultOperation.InitialiseOperation(Response, ActionLog, GetDefaultErrorMessage()));
    end;

    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean
    begin
        if ActionLog.GetParameter('runOn') = '' then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := 'Run On date/time must be specified';
            ActionLog.Modify(true);
            exit(false);
        end;
        exit(true);
    end;

    procedure PollOperation(var ActionLog: Record "LH ACM Action Log")
    var
        ActionLogOppScan: Codeunit "LH ACM Action Log Opp Queue";
    begin
        ActionLogOppScan.PollEnvironment(ActionLog);
    end;

    procedure HandleSuccessUpdate(var ActionLog: Record "LH ACM Action Log"; Response: Text)
    var
        CustomerEnvironment: Record "LH ACM Customer Environment";
        JsonObject: JsonObject;
        ParametersJsonObject: JsonObject;
    begin
        if ActionLog.Status <> ActionLog.Status::Completed then
            exit;

        if not CustomerEnvironment.Get(ActionLog."Tenant ID", ActionLog."Environment Type", ActionLog."Environment Name") then
            exit;

        JsonObject.ReadFrom(Response);
        ParametersJsonObject := JsonObject.GetObject('parameters', true);
        if ParametersJsonObject.Keys().Count = 0 then
            exit;

        CustomerEnvironment."Upgrade Date" := DT2Date(ParametersJsonObject.GetDateTime('newNextUpdateRunOn', false));
        CustomerEnvironment.Modify(true);
    end;

    procedure GetDescription(var ActionLog: Record "LH ACM Action Log"): Text[250]
    var
        Descriptionlbl: Label 'Rescheduling %1 upgrade', Comment = ' %1 = Environment Name';
    begin
        exit(StrSubstNo(Descriptionlbl, ActionLog."Environment Name"));
    end;

    local procedure GetDefaultErrorMessage(): Text
    begin
        exit('Failed to set Update Settings');
    end;
}
