codeunit 70812 "LH ACM Set Environment Version" implements "LH ACM Operation"
{
    procedure InitializeActionLog(TenantId: Text[50]; EnvironmentType: Text[20]; EnvironmentName: Text[50]; OperationType: Enum "LH ACM Operation"; AppId: Text[50]; var ActionLog: Record "LH ACM Action Log")
    var
        DefaultOperation: Codeunit "LH ACM Default Operation";
    begin
        DefaultOperation.InitializeActionLog(TenantId, EnvironmentType, EnvironmentName, OperationType, AppId, ActionLog);
    end;

    procedure SetOperationParameters(var ActionLog: Record "LH ACM Action Log")
    begin
        // Parameters must be set externally: targetVersion, targetVersionType, selectedDateTime, ignoreUpdateWindow
    end;

    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    var
        RequestBody: JsonObject;
        ScheduleDetails: JsonObject;
    begin
        RequestBody.Add('selected', true);
        RequestBody.Add('targetVersionType', ActionLog.GetParameter('targetVersionType'));
        ScheduleDetails.Add('selectedDateTime', ActionLog.GetParameter('selectedDateTime'));
        ScheduleDetails.Add('ignoreUpdateWindow', ActionLog.GetParameter('ignoreUpdateWindow') = 'Yes');
        RequestBody.Add('scheduleDetails', ScheduleDetails);
        exit(RequestBody);
    end;

    procedure Execute(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";
        RequestBody: JsonObject;
        ResponseObject: JsonObject;
        Response: Text;
    begin
        ActionLog.Status := ActionLog.Status::"In Progress";
        ActionLog.Modify();
        Commit();

        RequestBody := BuildRequestBody(ActionLog);
        ActionLog.SetRequestBody(RequestBody);
        Response := AdminCentreAPI.SetTargetVersionEnvironment(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog.GetParameter('targetVersion'), RequestBody);

        ResponseObject.ReadFrom(Response);
        if ResponseObject.Contains('code') then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := ResponseObject.GetText('message');
            ActionLog.Modify(true);
            exit(false);
        end else begin
            ActionLog.Validate(Status, ActionLog.Status::Completed);
            ActionLog.Modify(true);
            exit(true);
        end;
    end;

    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean
    begin
        if ActionLog.GetParameter('targetVersionType') = '' then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := 'Target Version Type must be specified';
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

        CustomerEnvironment."Current Upgrade Version" := ParametersJsonObject.GetText('targetUpdateVersion', false);
        CustomerEnvironment.Modify(true);
    end;

    procedure GetDescription(var ActionLog: Record "LH ACM Action Log"): Text[250]
    var
        TargetVersion: Text;
    begin
        TargetVersion := ActionLog.GetParameter('targetVersion');
        exit(StrSubstNo('Scheduling %1 upgrade to version %2', ActionLog."Environment Name", TargetVersion));
    end;

    local procedure GetDefaultErrorMessage(): Text
    begin
        exit('Failed to set target update version');
    end;
}
