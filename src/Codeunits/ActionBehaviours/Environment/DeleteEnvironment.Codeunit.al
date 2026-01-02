codeunit 70810 "LH ACM Delete Environment" implements "LH ACM Operation"
{
    procedure InitializeActionLog(TenantId: Text[50]; EnvironmentType: Text[20]; EnvironmentName: Text[50]; OperationType: Enum "LH ACM Operation"; AppId: Text[50]; var ActionLog: Record "LH ACM Action Log")
    var
        DefaultOperation: Codeunit "LH ACM Default Operation";
    begin
        DefaultOperation.InitializeActionLog(TenantId, EnvironmentType, EnvironmentName, OperationType, AppId, ActionLog);
    end;

    procedure SetOperationParameters(var ActionLog: Record "LH ACM Action Log")
    begin
        // No additional parameters needed for delete
    end;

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
        DefaultOperation.InitialiseOperation(Response, ActionLog, GetDefaultErrorMessage());
        if ActionLog.Status <> ActionLog.Status::Failed then begin
            // Set to Complete as tracking operation is not possible
            ActionLog.Status := ActionLog.Status::Completed;
            ActionLog.Modify(true);
            exit(true);
        end;
    end;

    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        CustomerEnvironment: Record "LH ACM Customer Environment";
    begin
        if not CustomerEnvironment.Get(ActionLog."Tenant ID", ActionLog."Environment Type", ActionLog."Environment Name") then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := 'Customer environment not found';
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
    begin
        if CustomerEnvironment.Get(ActionLog."Tenant ID", ActionLog."Environment Type", ActionLog."Environment Name") then
            CustomerEnvironment.Delete(true);
    end;

    procedure GetDescription(var ActionLog: Record "LH ACM Action Log"): Text[250]
    begin
        exit(StrSubstNo('Deleting environment %1', ActionLog."Environment Name"));
    end;

    local procedure GetDefaultErrorMessage(): Text
    begin
        exit('Failed to delete environment');
    end;
}
