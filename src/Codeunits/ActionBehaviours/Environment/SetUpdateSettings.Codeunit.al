codeunit 70808 "LH ACM Set Update Settings" implements "LH ACM Operation"
{
    procedure InitializeActionLog(TenantId: Text[50]; EnvironmentType: Text[20]; EnvironmentName: Text[50]; OperationType: Enum "LH ACM Operation"; AppId: Text[50]; var ActionLog: Record "LH ACM Action Log")
    var
        DefaultOperation: Codeunit "LH ACM Default Operation";
    begin
        DefaultOperation.InitializeActionLog(TenantId, EnvironmentType, EnvironmentName, OperationType, AppId, ActionLog);
    end;

    procedure SetOperationParameters(var ActionLog: Record "LH ACM Action Log")
    begin
        // Parameters must be set externally: preferredStartTime, preferredEndTime, timeZoneId
    end;

    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    var
        RequestBody: JsonObject;
    begin
        RequestBody.Add('PreferredStartTime', ActionLog.GetParameter('PreferredStartTime'));
        RequestBody.Add('PreferredEndTime', ActionLog.GetParameter('PreferredEndTime'));
        RequestBody.Add('timeZoneId', ActionLog.GetParameter('timeZoneId'));
        exit(RequestBody);
    end;

    procedure Execute(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        CustomerEnvironment: Record "LH ACM Customer Environment";
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";
        RequestBody, ResponseObject : JsonObject;
        Response: Text;
    begin
        ActionLog.Status := ActionLog.Status::"In Progress";
        ActionLog.Modify();

        RequestBody := BuildRequestBody(ActionLog);
        ActionLog.SetRequestBody(RequestBody);
        Commit();

        Response := AdminCentreAPI.SetUpdateSettings(ActionLog."Tenant ID", ActionLog."Environment Name", RequestBody);

        ResponseObject.ReadFrom(Response);

        ActionLog.SetResponse(ResponseObject);
        Commit();
        if ResponseObject.Contains('code') then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := ResponseObject.GetText('message');
            ActionLog.Modify(true);
            exit(false);
        end else begin
            ActionLog.Validate(Status, ActionLog.Status::Completed);
            ActionLog.Modify(true);

            if CustomerEnvironment.Get(ActionLog."Tenant ID", ActionLog."Environment Type", ActionLog."Environment Name") then begin
                if ResponseObject.Contains('preferredStartTime') then
                    Evaluate(CustomerEnvironment."Preferred Start Time", ResponseObject.GetText('preferredStartTime'));
                if ResponseObject.Contains('preferredEndTime') then
                    Evaluate(CustomerEnvironment."Preferred End Time", ResponseObject.GetText('preferredEndTime'));
                if ResponseObject.Contains('timeZoneId') then
                    CustomerEnvironment."Time Zone Id" := ResponseObject.GetText('timeZoneId');
                CustomerEnvironment.Modify(true);
            end;
            exit(true);
        end;
    end;

    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean
    begin
        if ActionLog.GetParameter('PreferredStartTime') = '' then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := 'Preferred Start Time must be specified';
            ActionLog.Modify(true);
            exit(false);
        end;

        if ActionLog.GetParameter('PreferredEndTime') = '' then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := 'Preferred End Time must be specified';
            ActionLog.Modify(true);
            exit(false);
        end;

        exit(true);
    end;

    procedure PollOperation(var ActionLog: Record "LH ACM Action Log")
    var
        ActionLogOppScan: Codeunit "LH ACM Action Log Opp Queue";
    begin

    end;

    procedure GetDescription(var ActionLog: Record "LH ACM Action Log"): Text[250]
    var
        DescriptionLbl: Label 'Setting update window for %1', Comment = ' %1 = Environment Name';
    begin
        exit(StrSubstNo(DescriptionLbl, ActionLog."Environment Name"));
    end;

    local procedure GetDefaultErrorMessage(): Text
    begin
        exit('Failed to set Update Settings');
    end;

    procedure HandleSuccessUpdate(var ActionLog: Record "LH ACM Action Log"; Response: Text)
    begin

    end;
}
