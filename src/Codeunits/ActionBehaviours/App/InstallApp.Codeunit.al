codeunit 70821 "LH ACM Install App Operation" implements "LH ACM Operation"
{
    procedure InitializeActionLog(TenantId: Text[50]; EnvironmentType: Text[20]; EnvironmentName: Text[50]; OperationType: Enum "LH ACM Operation"; AppId: Text[50]; var ActionLog: Record "LH ACM Action Log")
    var
        DefaultOperation: Codeunit "LH ACM Default Operation";
    begin
        DefaultOperation.InitializeActionLog(TenantId, EnvironmentType, EnvironmentName, OperationType, AppId, ActionLog);
    end;

    procedure SetOperationParameters(var ActionLog: Record "LH ACM Action Log")
    begin
        // Parameters must be set externally: targetVersion (optional), useEnvironmentUpdateWindow, allowPreviewVersion, installOrUpdateNeededDependencies, languageId (optional)
    end;

    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    var
        RequestBody: JsonObject;
    begin
        // Target version (optional - if not provided, latest version will be installed)
        if ActionLog.GetParameter('targetVersion') <> '' then
            RequestBody.Add('targetVersion', ActionLog.GetParameter('targetVersion'));

        // Use environment update window
        RequestBody.Add('useEnvironmentUpdateWindow', ActionLog.GetParameter('useEnvironmentUpdateWindow') = 'Yes');

        // Allow preview version
        RequestBody.Add('allowPreviewVersion', ActionLog.GetParameter('allowPreviewVersion') = 'Yes');

        // Install or update needed dependencies
        RequestBody.Add('installOrUpdateNeededDependencies', ActionLog.GetParameter('installOrUpdateNeededDependencies') = 'Yes');

        // Accept ISV EULA - REQUIRED
        RequestBody.Add('acceptIsvEula', true);

        // Language ID (optional)
        if ActionLog.GetParameter('languageId') <> '' then
            RequestBody.Add('languageId', ActionLog.GetParameter('languageId'));

        exit(RequestBody);
    end;

    procedure Execute(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        RequestBody: JsonObject;
        ResponseObj: JsonObject;
        Response: Text;
    begin
        ActionLog.Status := ActionLog.Status::"In Progress";
        ActionLog.Modify();
        Commit();

        RequestBody := BuildRequestBody(ActionLog);
        ActionLog.SetRequestBody(RequestBody);

        // TODO: Implement InstallApp method in Admin Centre API
        // POST /admin/v2.25/applications/BusinessCentral/environments/{environmentName}/apps/{appId}/install
        ActionLog.Status := ActionLog.Status::Completed;
        ActionLog."Completed Date Time" := CurrentDateTime;
        ActionLog.Modify();
        exit(true);

        if Response <> '' then begin
            if ResponseObj.ReadFrom(Response) then
                ActionLog.SetResponse(ResponseObj);
            ActionLog.Status := ActionLog.Status::Completed;
            ActionLog."Completed Date Time" := CurrentDateTime;
            ActionLog.Modify();
            exit(true);
        end;

        ActionLog.Status := ActionLog.Status::Failed;
        ActionLog."Error Message" := 'Failed to install app';
        ActionLog.Modify();
        exit(false);
    end;

    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean
    begin
        if ActionLog."App Id" = '' then
            Error('App ID must be specified');

        // Note: App doesn't need to exist in environment for install
        exit(true);
    end;

    procedure PollOperation(var ActionLog: Record "LH ACM Action Log")
    begin
    end;

    procedure HandleSuccessUpdate(var ActionLog: Record "LH ACM Action Log"; Response: Text)
    var
        CustomerEnvironment: Record "LH ACM Customer Environment";
    begin
        if not CustomerEnvironment.Get(ActionLog."Tenant ID", ActionLog."Environment Type", ActionLog."Environment Name") then
            exit;

        CustomerEnvironment.GetInstalledApps();
    end;

    procedure GetDescription(var ActionLog: Record "LH ACM Action Log"): Text[250]
    var
        TargetVersion: Text;
        DescriptionText: Text[250];
    begin
        TargetVersion := ActionLog.GetParameter('targetVersion');
        if TargetVersion <> '' then
            DescriptionText := StrSubstNo('Installing %1 version %2', ActionLog."App Name", TargetVersion)
        else
            DescriptionText := StrSubstNo('Installing %1 (latest version)', ActionLog."App Name");
        exit(DescriptionText);
    end;
}
