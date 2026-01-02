codeunit 70809 "LH ACM Copy Environment" implements "LH ACM Operation"
{
    procedure InitializeActionLog(TenantId: Text[50]; EnvironmentType: Text[20]; EnvironmentName: Text[50]; OperationType: Enum "LH ACM Operation"; AppId: Text[50]; var ActionLog: Record "LH ACM Action Log")
    var
        DefaultOperation: Codeunit "LH ACM Default Operation";
    begin
        DefaultOperation.InitializeActionLog(TenantId, EnvironmentType, EnvironmentName, OperationType, AppId, ActionLog);
    end;

    procedure SetOperationParameters(var ActionLog: Record "LH ACM Action Log")
    begin
        // Parameters must be set externally: environmentName, type
    end;

    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    var
        RequestBody: JsonObject;
    begin
        RequestBody.Add('environmentName', ActionLog.GetParameter('environmentName'));
        RequestBody.Add('type', ActionLog.GetParameter('type'));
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
        Response := AdminCentreAPI.CopyEnvironment(ActionLog."Tenant ID", ActionLog."Environment Name", RequestBody);
        exit(DefaultOperation.InitialiseOperation(Response, ActionLog, GetDefaultErrorMessage()));
    end;

    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean
    begin
        if ActionLog."Tenant ID" = '' then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := 'Tenant ID is required.';
            ActionLog.Modify(true);
            exit(false);
        end;

        if ActionLog."Environment Name" = '' then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := 'Environment Name is required.';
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
        LHACMCustomerEnvironment: Record "LH ACM Customer Environment";
        Environment: Codeunit "LH ACM Get Environment";
        JsonObject: JsonObject;
    begin
        JsonObject.ReadFrom(Response);

        LHACMCustomerEnvironment.Init();
        LHACMCustomerEnvironment."Tenant ID" := ActionLog."Tenant ID";
        LHACMCustomerEnvironment."Environment Name" := JsonObject.GetText('environmentName');
        LHACMCustomerEnvironment.Insert(true);

        Environment.GetEnvironment(LHACMCustomerEnvironment);
    end;

    procedure GetDescription(var ActionLog: Record "LH ACM Action Log"): Text[250]
    var
        EnvironmentName: Text;
        EnvironmentType: Text;
    begin
        EnvironmentName := ActionLog.GetParameter('environmentName');
        EnvironmentType := ActionLog.GetParameter('type');
        exit(StrSubstNo('Copying %1 to %2 (%3)', ActionLog."Environment Name", EnvironmentName, EnvironmentType));
    end;

    local procedure GetDefaultErrorMessage(): Text
    begin
        exit('Failed to copy environment');
    end;
}
