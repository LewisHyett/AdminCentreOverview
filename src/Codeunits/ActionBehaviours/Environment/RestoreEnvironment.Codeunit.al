codeunit 70811 "LH ACM Restore Environment" implements "LH ACM Operation"
{
    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    var
        RequestBody: JsonObject;
    begin
        RequestBody.Add('environmentType', ActionLog.GetParameter('environmentType'));
        RequestBody.Add('environmentName', ActionLog.GetParameter('environmentName'));
        RequestBody.Add('pointInTime', ActionLog.GetParameter('pointInTime'));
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
        Response := AdminCentreAPI.RestoreEnvironment(ActionLog."Tenant ID", ActionLog."Environment Name", RequestBody);
        exit(DefaultOperation.InitialiseOperation(Response, ActionLog, GetDefaultErrorMessage()));
    end;

    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean
    begin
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
        JsonToken: JsonToken;
    begin
        // Nothing to do besides refresh environments?
    end;

    procedure GetDescription(var ActionLog: Record "LH ACM Action Log"): Text[250]
    var
        EnvironmentName: Text;
        EnvironmentType: Text;
    begin
        EnvironmentName := ActionLog.GetParameter('environmentName');
        EnvironmentType := ActionLog.GetParameter('environmentType');
        exit(StrSubstNo('Restoring %1 to %2 (%3)', ActionLog."Environment Name", EnvironmentName, EnvironmentType));
    end;

    local procedure GetDefaultErrorMessage(): Text
    begin
        exit('Failed to restore environment');
    end;
}
