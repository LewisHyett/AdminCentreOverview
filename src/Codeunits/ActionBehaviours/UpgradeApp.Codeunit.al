codeunit 70820 "LH ACM Upgrade App Operation" implements "LH ACM Operation"
{
    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    var
        RequestBody: JsonObject;
        CustomerEnvironment: Record "LH ACM Customer Environment";
        InstalledApp: Record "LH ACM Installed App";
    begin
        CustomerEnvironment.Get(ActionLog."Tenant ID", ActionLog."Environment Name");
        InstalledApp.Get(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog."App Id");

        RequestBody.Add('environmentName', CustomerEnvironment."Environment Name");
        RequestBody.Add('appId', InstalledApp."App ID");
        RequestBody.Add('targetVersion', ActionLog.GetTargetVersion());
        RequestBody.Add('ignoreUpdateWindow', true);

        exit(RequestBody);
    end;

    procedure Execute(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        AdminAPI: Codeunit "LH ACM Admin API";
        RequestBody: JsonObject;
        Response: JsonObject;
    begin
        ActionLog.Status := ActionLog.Status::"In Progress";
        ActionLog.Modify();
        Commit();

        RequestBody := BuildRequestBody(ActionLog);
        ActionLog.SetRequestBody(RequestBody);

        if AdminAPI.UpgradeApp(ActionLog."Tenant ID", ActionLog."Environment Name", RequestBody, Response) then begin
            ActionLog.Status := ActionLog.Status::Completed;
            ActionLog.SetResponse(Response);
            ActionLog."Completed Date Time" := CurrentDateTime;
            ActionLog.Modify();
            exit(true);
        end;

        ActionLog.Status := ActionLog.Status::Failed;
        ActionLog."Error Message" := GetLastErrorText();
        ActionLog.Modify();
        exit(false);
    end;

    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        InstalledApp: Record "LH ACM Installed App";
    begin
        if ActionLog."App Id" = '' then
            Error('App ID must be specified');

        if not InstalledApp.Get(ActionLog."Tenant ID", ActionLog."Environment Name", ActionLog."App Id") then
            Error('App not found in environment');

        exit(true);
    end;
}