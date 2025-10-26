codeunit 70823 "LH ACM Update App Operation" implements "LH ACM Operation"
{
    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    var
        RequestBody: JsonObject;
    begin
        // Use environment update window
        RequestBody.Add('useEnvironmentUpdateWindow', ActionLog.GetParameter('useEnvironmentUpdateWindow') = 'Yes');

        // Target version - REQUIRED (no option to update to latest automatically)
        if ActionLog.GetParameter('targetVersion') <> '' then
            RequestBody.Add('targetVersion', ActionLog.GetParameter('targetVersion'))
        else
            Error('Target version is required for app updates');

        // Allow preview version
        RequestBody.Add('allowPreviewVersion', ActionLog.GetParameter('allowPreviewVersion') = 'Yes');

        // Install or update needed dependencies
        RequestBody.Add('installOrUpdateNeededDependencies', ActionLog.GetParameter('installOrUpdateNeededDependencies') = 'Yes');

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

        Response := AdminCentreAPI.UpdateApp(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog."App Id", RequestBody);
        exit(DefaultOperation.InitialiseOperation(Response, ActionLog, GetDefaultErrorMessage()));
    end;

    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        EnvironmentApp: Record "LH ACM Environment App";
    begin
        if ActionLog."App Id" = '' then
            Error('App ID must be specified');

        if not EnvironmentApp.Get(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog."App Id") then
            Error('App not found in environment');

        if ActionLog.GetParameter('targetVersion') = '' then
            Error('Target version must be specified for app updates');

        exit(true);
    end;

    local procedure GetDefaultErrorMessage(): Text
    begin
        exit('Failed to Update app');
    end;

    procedure PollOperation(var ActionLog: Record "LH ACM Action Log")
    var
        ActionLogOppScan: Codeunit "LH ACM Action Log Opp Scan";
    begin
        ActionLogOppScan.PollApp(ActionLog);
    end;
}
