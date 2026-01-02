codeunit 70806 "LH ACM Action Log Opp Queue"
{
    trigger OnRun()
    begin
        ScanActionLogOperations();
    end;

    local procedure ScanActionLogOperations()
    var
        ActionLog: Record "LH ACM Action Log";
    begin
        ActionLog.SetRange(Status, ActionLog.Status::"In Progress");
        ActionLog.SetFilter("Operation Id", '<>%1', '');
        if ActionLog.FindSet() then
            repeat
                ActionLog.PollOperation();
            until ActionLog.Next() = 0;
    end;

    procedure PollApp(var ActionLog: Record "LH ACM Action Log")
    var
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";
        JsonObject: JsonObject;
        Result: Text;
    begin
        Result := AdminCentreAPI.GetAppOperation(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog."App Id", ActionLog."Operation Id");
        if Result = '' then
            exit;

        JsonObject.ReadFrom(Result);

        if not JsonObject.Contains('status') then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := CopyStr(JsonObject.GetText('message', true), 1, MaxStrLen(ActionLog."Error Message"));
            ActionLog.Modify(true);
            exit;
        end;

        Evaluate(ActionLog."Operation Status", JsonObject.GetText('status', true));

        case ActionLog."Operation Status" of
            "LH ACM Operation Status"::Succeeded, "LH ACM Operation Status"::Skipped, "LH ACM Operation Status"::Canceled:
                begin
                    ActionLog.Status := ActionLog.Status::Completed;
                    ActionLog."Completed Date Time" := CurrentDateTime;
                end;
            "LH ACM Operation Status"::Failed:
                begin
                    ActionLog.Status := ActionLog.Status::Failed;
                    ActionLog."Error Message" := JsonObject.GetText('errorMessage', true);
                end;
        end;
        ActionLog.Modify(true);
    end;

    procedure PollEnvironment(var ActionLog: Record "LH ACM Action Log")
    var
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";
        JsonObject: JsonObject;
        Result: Text;
    begin
        Result := AdminCentreAPI.GetEnvironmentOperation(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog."Operation Id");
        if Result = '' then
            exit;

        JsonObject.ReadFrom(Result);

        if not JsonObject.Contains('status') then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := CopyStr(JsonObject.GetText('message', true), 1, MaxStrLen(ActionLog."Error Message"));
            ActionLog.Modify(true);
            exit;
        end;

        Evaluate(ActionLog."Operation Status", JsonObject.GetText('status', true));

        case ActionLog."Operation Status" of
            "LH ACM Operation Status"::Succeeded, "LH ACM Operation Status"::Skipped, "LH ACM Operation Status"::Canceled:
                begin
                    ActionLog.Status := ActionLog.Status::Completed;
                    ActionLog."Completed Date Time" := CurrentDateTime;
                end;
            "LH ACM Operation Status"::Failed:
                begin
                    ActionLog.Status := ActionLog.Status::Failed;
                    ActionLog."Error Message" := JsonObject.GetText('errorMessage', true);
                end;
        end;
        ActionLog.Modify(true);

        if ActionLog."Operation Status" = "LH ACM Operation Status"::Succeeded then
            ActionLog.GetImplementation().HandleSuccessUpdate(ActionLog, Result);
    end;
}