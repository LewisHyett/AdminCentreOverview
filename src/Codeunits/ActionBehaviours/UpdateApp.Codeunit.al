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
        CustomerEnvironment: Record "LH ACM Customer Environment";
        RequestBody: JsonObject;
        Response: Text;
        ResponseObj: JsonObject;
        OperationIdToken: JsonToken;
        CodeToken: JsonToken;
        MessageToken: JsonToken;
    begin
        ActionLog.Status := ActionLog.Status::"In Progress";
        ActionLog.Modify();
        Commit();

        RequestBody := BuildRequestBody(ActionLog);
        ActionLog.SetRequestBody(RequestBody);

        Response := AdminCentreAPI.UpdateApp(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog."App Id", RequestBody);
        if Response <> '' then begin
            if ResponseObj.ReadFrom(Response) then begin
                ActionLog.SetResponse(ResponseObj);

                // Check if this is a success response (contains "id") or error response (contains "code")
                if ResponseObj.Get('id', OperationIdToken) then begin
                    // Success response - store the operation ID
                    ActionLog."Operation Id" := OperationIdToken.AsValue().AsText();
                    ActionLog.Status := ActionLog.Status::"In Progress";
                    ActionLog."Completed Date Time" := CurrentDateTime;
                    ActionLog.Modify();
                    exit(true);
                end else if ResponseObj.Get('code', CodeToken) then begin
                    // Error response - extract error message
                    ActionLog.Status := ActionLog.Status::Failed;
                    if ResponseObj.Get('message', MessageToken) then
                        ActionLog."Error Message" := CopyStr(MessageToken.AsValue().AsText(), 1, MaxStrLen(ActionLog."Error Message"))
                    else
                        ActionLog."Error Message" := 'Failed to update app';
                    ActionLog.Modify();
                    exit(false);
                end;
            end;
        end;

        // No response or unable to parse
        ActionLog.Status := ActionLog.Status::Failed;
        ActionLog."Error Message" := 'No response received or unable to parse response';
        ActionLog.Modify();
        exit(false);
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

    procedure PollOperation(var ActionLog: Record "LH ACM Action Log")
    var
        ActionLogOppScan: Codeunit "LH ACM Action Log Opp Scan";
    begin
        ActionLogOppScan.PollAppUpdate(ActionLog);
    end;
}
