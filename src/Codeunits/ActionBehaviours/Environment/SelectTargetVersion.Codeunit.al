codeunit 70812 "LH ACM Schedule Env. Update" implements "LH ACM Operation"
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
        JsonObject: JsonObject;
        JsonScheduleDetails: JsonObject;
        SelectedDate: Date;
        SelectedDateTime: DateTime;
    begin
        JsonObject.Add('selected', true);
        Evaluate(SelectedDate, ActionLog.GetParameter('selectedDateTime'));
        if SelectedDate <> 0D then begin
            SelectedDateTime := CreateDateTime(SelectedDate, 0T);
            JsonObject.Add('selectedDateTime', Format(SelectedDate, 0, 9));
            JsonScheduleDetails.Add('selectedDateTime', SelectedDateTime);
            JsonScheduleDetails.Add('ignoreUpdateWindow', false);
            JsonObject.Add('scheduleDetails', JsonScheduleDetails);
        end;
        exit(JsonObject);
    end;

    procedure Execute(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        CustomerEnvironment: Record "LH ACM Customer Environment";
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

            if not CustomerEnvironment.Get(ActionLog."Tenant ID", ActionLog."Environment Type", ActionLog."Environment Name") then
                exit;

            CustomerEnvironment."Current Upgrade Version" := ActionLog.GetParameter('targetVersion');

            if ActionLog.GetParameter('selected') = 'true' then
                Evaluate(CustomerEnvironment."Upgrade Date", ActionLog.GetParameter('selectedDateTime'));
            CustomerEnvironment.Modify(true);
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
    begin
    end;

    procedure HandleSuccessUpdate(var ActionLog: Record "LH ACM Action Log"; Response: Text)
    begin

    end;

    procedure GetDescription(var ActionLog: Record "LH ACM Action Log"): Text[250]
    var
        DescriptionLbl: Label 'Scheduling %1 upgrade to version %2', Comment = ' %1 = Environment Name, %2 = Target Version';
        TargetVersion: Text;
    begin
        TargetVersion := ActionLog.GetParameter('targetVersion');
        exit(StrSubstNo(DescriptionLbl, ActionLog."Environment Name", TargetVersion));
    end;

    local procedure GetDefaultErrorMessage(): Text
    begin
        exit('Failed to set target update version');
    end;
}
