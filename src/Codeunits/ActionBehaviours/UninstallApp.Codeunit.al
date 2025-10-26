codeunit 70822 "LH ACM Uninstall App Operation" implements "LH ACM Operation"
{
    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    var
        RequestBody: JsonObject;
    begin
        // Use environment update window
        RequestBody.Add('useEnvironmentUpdateWindow', ActionLog.GetParameter('useEnvironmentUpdateWindow') = 'Yes');

        // Uninstall dependents
        RequestBody.Add('uninstallDependents', ActionLog.GetParameter('uninstallDependents') = 'Yes');

        // Delete data
        RequestBody.Add('deleteData', ActionLog.GetParameter('deleteData') = 'Yes');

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

        Response := AdminCentreAPI.UnInstallApp(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog."App Id", RequestBody);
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
                        ActionLog."Error Message" := 'Failed to unpublish app';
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

        exit(true);
    end;

    procedure PollOperation(var ActionLog: Record "LH ACM Action Log")
    begin

    end;
}
