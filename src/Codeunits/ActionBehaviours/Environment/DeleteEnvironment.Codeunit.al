codeunit 70810 "LH ACM Delete Environment" implements "LH ACM Operation"
{
    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    begin
    end;

    procedure Execute(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";
        DefaultOperation: Codeunit "LH ACM Default Operation";
        Response: Text;
    begin
        ActionLog.Status := ActionLog.Status::"In Progress";
        ActionLog.Modify();
        Commit();

        Response := AdminCentreAPI.DeleteEnvironment(ActionLog."Tenant ID", ActionLog."Environment Name");
        exit(DefaultOperation.InitialiseOperation(Response, ActionLog, GetDefaultErrorMessage()));
    end;

    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        CustomerEnvironment: Record "LH ACM Customer Environment";
    begin
        if not CustomerEnvironment.Get(ActionLog."Tenant ID", ActionLog."Environment Type", ActionLog."Environment Name") then
            Error('Customer environment not found');

        exit(true);
    end;

    local procedure GetDefaultErrorMessage(): Text
    begin
        exit('Failed to delete environment');
    end;

    procedure PollOperation(var ActionLog: Record "LH ACM Action Log")
    var
        ActionLogOppScan: Codeunit "LH ACM Action Log Opp Scan";
    begin
        ActionLogOppScan.PollEnvironment(ActionLog);
    end;
}
