codeunit 70801 "LH ACM Admin Centre API"
{
    trigger OnRun()
    begin
    end;

    var
        PartnerSetup: Record "LH ACM Partner Setup";
        HttpAuthOAuthClientCredentials: Codeunit HttpAuthOAuthClientCredentials;
        RestClient: Codeunit "Rest Client";
        Initialised: Boolean;
        GlobalTenantId: Text;

    procedure Initialise(TenantId: Text)
    begin
        if Initialised and (GlobalTenantId = TenantId) then
            exit;

        Initialised := true;
        PartnerSetup.GetRecordOnce();
        GlobalTenantId := TenantId;
        HttpAuthOAuthClientCredentials.Initialize(GetAuthUrl(GlobalTenantId), PartnerSetup."Client Id", PartnerSetup."Client Secret", GetScopes());
        RestClient.Initialize(HttpAuthOAuthClientCredentials);
    end;

    local procedure GetAuthUrl(TenantId: Text): Text
    var
        AuthLbl: Label 'https://login.microsoftonline.com/%1/oauth2/v2.0/token';
    begin
        exit(StrSubstNo(AuthLbl, TenantId));
    end;

    local procedure GetScopes(): List of [Text]
    var
        Scopes: List of [Text];
    begin
        Scopes.Add('https://api.businesscentral.dynamics.com/.default');
        exit(Scopes);
    end;

    local procedure GetBaseUrl(): Text
    begin
        exit('https://api.businesscentral.dynamics.com/');
    end;

    local procedure Get(Url: Text): Text;
    var
        HttpResponseMessage: Codeunit "Http Response Message";
    begin
        HttpResponseMessage := RestClient.Get(Url);
        exit(HttpResponseMessage.GetContent().AsText());
    end;

    local procedure Post(Url: Text; RequestBody: JsonObject): Text
    var
        HttpContent: Codeunit "Http Content";
        HttpResponseMessage: Codeunit "Http Response Message";
    begin
        HttpContent.Create(RequestBody);
        HttpResponseMessage := RestClient.Post(Url, HttpContent);
        exit(HttpResponseMessage.GetContent().AsText());
    end;

    local procedure Delete(Url: Text): Text
    var
        HttpResponseMessage: Codeunit "Http Response Message";
    begin
        HttpResponseMessage := RestClient.Delete(Url);
        exit(HttpResponseMessage.GetContent().AsText());
    end;

    procedure GetEnvironments(TenantId: Text): Text
    var
        EnvironmentsUrl: Label 'admin/v2.26/applications/BusinessCentral/environments';
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + EnvironmentsUrl));
    end;

    procedure GetEnvironment(TenantId: Text; EnvironmentName: Text): Text
    var
        EnvironmentUrl: Label 'admin/v2.26/applications/BusinessCentral/environments/%1';
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + StrSubstNo(EnvironmentUrl, EnvironmentName)));
    end;

    procedure GetUsedStorageForEnvironment(TenantId: Text; EnvironmentName: Text): Text
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + '/admin/v2.26/applications/BusinessCentral/environments/' + EnvironmentName + '/usedStorage'));
    end;

    procedure GetUsedStorageForEnvironments(TenantId: Text): Text
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + '/admin/v2.26/environments/usedstorage'));
    end;

    procedure GetUpdateSettingsForEnvironment(TenantId: Text; EnvironmentName: Text): Text
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + '/admin/v2.26/applications/BusinessCentral/environments/' + EnvironmentName + '/settings/upgrade'));
    end;

    procedure CopyEnvironment(TenantId: Text; SourceEnvironmentName: Text; RequestBody: JsonObject): Text
    begin
        Initialise(TenantId);
        exit(Post(GetBaseUrl() + '/admin/v2.26/applications/BusinessCentral/environments/' + SourceEnvironmentName + '/copy', RequestBody));
    end;

    procedure DeleteEnvironment(TenantId: Text; EnvironmentName: Text): Text
    begin
        Initialise(TenantId);
        exit(Delete(GetBaseUrl() + '/admin/v2.26/applications/BusinessCentral/environments/' + EnvironmentName));
    end;

    procedure RestoreEnvironment(TenantId: Text; SourceEnvironmentName: Text; RequestBody: JsonObject): Text
    begin
        Initialise(TenantId);
        exit(Post(GetBaseUrl() + '/admin/v2.26/applications/BusinessCentral/environments/' + SourceEnvironmentName + '/restore', RequestBody));
    end;

    procedure GetEnvironmentOperation(TenantId: Text; EnvironmentName: Text; OperationId: Text): Text
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + '/admin/v2.25/applications/BusinessCentral/environments/' + EnvironmentName + '/operations/' + OperationId));
    end;

    procedure GetInstalledApps(TenantId: Text; EnvironmentName: Text): Text
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + '/admin/v2.25/applications/BusinessCentral/environments/' + EnvironmentName + '/apps'));
    end;

    internal procedure GetQuotas(TenantId: Text): Text
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + '/admin/v2.26/environments/quotas'));
    end;

    internal procedure GetUpdateOptionsForEnvironment(var CustomerEnvironment: Record "LH ACM Customer Environment"): Text
    begin
        Initialise(CustomerEnvironment."Tenant ID");
        exit(Get(GetBaseUrl() + 'admin/v2.27/applications/BusinessCentral/environments/' + CustomerEnvironment."Environment Name" + '/updates'));
    end;

    internal procedure GetAvailableAppUpdates(CustomerEnvironment: Record "LH ACM Customer Environment"): Text
    begin
        Initialise(CustomerEnvironment."Tenant ID");
        exit(Get(GetBaseUrl() + '/admin/v2.25/applications/BusinessCentral/environments/' + CustomerEnvironment."Environment Name" + '/apps/availableUpdates'));
    end;

    procedure UpdateApp(TenantId: Text; EnvironmentName: Text; AppId: Text; RequestBody: JsonObject): Text
    begin
        Initialise(TenantId);
        exit(Post(GetBaseUrl() + '/admin/v2.25/applications/BusinessCentral/environments/' + EnvironmentName + '/apps/' + AppId + '/update', RequestBody));
    end;

    procedure UnInstallApp(TenantId: Text; EnvironmentName: Text; AppId: Text; RequestBody: JsonObject): Text
    begin
        Initialise(TenantId);
        exit(Post(GetBaseUrl() + '/admin/v2.25/applications/BusinessCentral/environments/' + EnvironmentName + '/apps/' + AppId + '/uninstall', RequestBody));
    end;

    procedure GetAppOperation(TenantId: Text; EnvironmentName: Text; AppId: Text; OperationId: Text): Text
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + '/admin/v2.25/applications/BusinessCentral/environments/' + EnvironmentName + '/apps/' + AppId + '/operations/' + OperationId));
    end;
}
