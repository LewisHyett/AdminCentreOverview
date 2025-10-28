codeunit 70801 "LH ACM Admin Centre API"
{
    SingleInstance = true;

    var
        PartnerSetup: Record "LH ACM Partner Setup";
        RestClient: Codeunit "Rest Client";
        Initialised: Boolean;
        GlobalTenantId: Text;
        Client: HttpClient;
        ClientInitialized: Boolean;

    procedure Initialise(TenantId: Text)
    var
        HttpAuthOAuthClientCredentials: Codeunit HttpAuthOAuthClientCredentials;
        CustomerTenant: Record "LH ACM Customer Tenant";
    begin
        if Initialised and (GlobalTenantId = TenantId) then
            exit;

        if not ClientInitialized then begin
            Client.Timeout(300000); // 5 minutes - set ONCE
            ClientInitialized := true;
        end;

        GlobalTenantId := TenantId;

        Initialised := true;
    end;

    local procedure GetAuthUrl(NewTenantId: Text): Text
    var
        AuthLbl: Label 'https://login.microsoftonline.com/%1/oauth2/v2.0/token';
    begin
        exit(StrSubstNo(AuthLbl, NewTenantId));
    end;

    local procedure GetScopes(): List of [Text]
    var
        Scopes: List of [Text];
    begin
        Scopes.Add('https://api.businesscentral.dynamics.com/.default');
        exit(Scopes);
    end;

    procedure GetScope(): Text
    begin
        exit('https://api.businesscentral.dynamics.com/.default');
    end;

    local procedure GetBaseUrl(): Text
    begin
        exit('https://api.businesscentral.dynamics.com/');
    end;

    local procedure Get(Url: Text): Text;
    begin
        exit(Call(Url, Enum::"Http Method"::Get));
    end;

    local procedure Post(Url: Text; RequestBody: JsonObject): Text
    begin
        exit(Call(Url, Enum::"Http Method"::DELETE, RequestBody));
    end;

    local procedure Patch(Url: Text; RequestBody: JsonObject): Text
    begin
        exit(Call(Url, Enum::"Http Method"::PATCH, RequestBody));
    end;

    local procedure Put(Url: Text; RequestBody: JsonObject): Text
    begin
        exit(Call(Url, Enum::"Http Method"::PUT, RequestBody));
    end;

    local procedure Delete(Url: Text): Text
    begin
        exit(Call(Url, Enum::"Http Method"::DELETE));
    end;

    local procedure Call(Url: Text; HttpMethod: Enum "Http Method"): text
    var
        JsonObject: JsonObject;
    begin
        exit(Call(Url, HttpMethod, JsonObject));
    end;

    local procedure Call(Url: Text; HttpMethod: Enum "Http Method"; RequestBody: JsonObject): text
    var
        GetAccesssToken: Codeunit "LH ACM Get Accesss Token";
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        RequestHeaders: HttpHeaders;
        RequestMessage: HttpRequestMessage;
        ResponseMessage: HttpResponseMessage;
        RequestAsText: Text;
        Response: Text;
    begin
        // Set authorization header
        RequestHeaders := Client.DefaultRequestHeaders();
        RequestHeaders.Clear();
        RequestHeaders.Add('Authorization', 'Bearer ' + GetAccesssToken.GetAccessToken(GlobalTenantId));

        // Only set content if we have a request body
        if RequestBody.Keys().Count() > 0 then begin
            RequestBody.WriteTo(RequestAsText);
            Content.WriteFrom(RequestAsText);

            Content.GetHeaders(ContentHeaders);
            if ContentHeaders.Contains('Content-Type') then
                ContentHeaders.Remove('Content-Type');
            ContentHeaders.Add('Content-Type', 'application/json');

            RequestMessage.Content := Content;
        end;

        RequestMessage.SetRequestUri(Url);
        RequestMessage.Method(Format(HttpMethod));

        if not Client.Send(RequestMessage, ResponseMessage) then
            exit('');

        ResponseMessage.Content().ReadAs(Response);
        exit(Response);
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
        exit(Get(GetBaseUrl() + 'admin/v2.26/applications/BusinessCentral/environments/' + EnvironmentName + '/usedStorage'));
    end;

    procedure GetUsedStorageForEnvironments(TenantId: Text): Text
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + 'admin/v2.26/environments/usedstorage'));
    end;

    procedure GetUpdateSettingsForEnvironment(TenantId: Text; EnvironmentName: Text): Text
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + 'admin/v2.26/applications/BusinessCentral/environments/' + EnvironmentName + '/settings/upgrade'));
    end;

    procedure CopyEnvironment(TenantId: Text; SourceEnvironmentName: Text; RequestBody: JsonObject): Text
    begin
        Initialise(TenantId);
        exit(Post(GetBaseUrl() + 'admin/v2.26/applications/BusinessCentral/environments/' + SourceEnvironmentName + '/copy', RequestBody));
    end;

    procedure DeleteEnvironment(TenantId: Text; EnvironmentName: Text): Text
    begin
        Initialise(TenantId);
        exit(Delete(GetBaseUrl() + 'admin/v2.26/applications/BusinessCentral/environments/' + EnvironmentName));
    end;

    procedure RestoreEnvironment(TenantId: Text; SourceEnvironmentName: Text; RequestBody: JsonObject): Text
    begin
        Initialise(TenantId);
        exit(Post(GetBaseUrl() + 'admin/v2.26/applications/BusinessCentral/environments/' + SourceEnvironmentName + '/restore', RequestBody));
    end;

    procedure SetTargetVersionEnvironment(TenantId: Text; EnvironmentName: Text; TargetVersion: Text; RequestBody: JsonObject): Text
    begin
        Initialise(TenantId);
        exit(Patch(GetBaseUrl() + 'admin/v2.27/applications/BusinessCentral/environments/' + EnvironmentName + '/updates/' + TargetVersion, RequestBody));
    end;

    procedure SetUpdateSettings(TenantId: Text; EnvironmentName: Text; RequestBody: JsonObject): Text
    begin
        Initialise(TenantId);
        exit(Put(GetBaseUrl() + 'admin/v2.24/applications/BusinessCentral/environments/' + EnvironmentName + '/settings/upgrade', RequestBody));
    end;

    procedure SetUpdateDate(TenantId: Text; EnvironmentName: Text; RequestBody: JsonObject): Text
    begin
        Initialise(TenantId);
        exit(Put(GetBaseUrl() + 'admin/v2.24/applications/BusinessCentral/environments/' + EnvironmentName + '/upgrade', RequestBody));
    end;

    procedure GetEnvironmentOperation(TenantId: Text; EnvironmentName: Text; OperationId: Text): Text
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + 'admin/v2.25/applications/BusinessCentral/environments/' + EnvironmentName + '/operations/' + OperationId));
    end;

    procedure GetInstalledApps(TenantId: Text; EnvironmentName: Text): Text
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + 'admin/v2.25/applications/BusinessCentral/environments/' + EnvironmentName + '/apps'));
    end;

    internal procedure GetQuotas(TenantId: Text): Text
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + 'admin/v2.26/environments/quotas'));
    end;

    internal procedure GetUpdateOptionsForEnvironment(var CustomerEnvironment: Record "LH ACM Customer Environment"): Text
    begin
        Initialise(CustomerEnvironment."Tenant ID");
        exit(Get(GetBaseUrl() + 'admin/v2.27/applications/BusinessCentral/environments/' + CustomerEnvironment."Environment Name" + '/updates'));
    end;

    internal procedure GetScheduledUpdate(var CustomerEnvironment: Record "LH ACM Customer Environment"): Text
    begin
        Initialise(CustomerEnvironment."Tenant ID");
        exit(Get(GetBaseUrl() + 'admin/v2.24/applications/BusinessCentral/environments/' + CustomerEnvironment."Environment Name" + '/upgrade'));
    end;

    internal procedure GetAvailableAppUpdates(CustomerEnvironment: Record "LH ACM Customer Environment"): Text
    begin
        Initialise(CustomerEnvironment."Tenant ID");
        exit(Get(GetBaseUrl() + 'admin/v2.25/applications/BusinessCentral/environments/' + CustomerEnvironment."Environment Name" + '/apps/availableUpdates'));
    end;

    procedure UpdateApp(TenantId: Text; EnvironmentName: Text; AppId: Text; RequestBody: JsonObject): Text
    begin
        Initialise(TenantId);
        exit(Post(GetBaseUrl() + 'admin/v2.25/applications/BusinessCentral/environments/' + EnvironmentName + '/apps/' + AppId + '/update', RequestBody));
    end;

    procedure UnInstallApp(TenantId: Text; EnvironmentName: Text; AppId: Text; RequestBody: JsonObject): Text
    begin
        Initialise(TenantId);
        exit(Post(GetBaseUrl() + 'admin/v2.25/applications/BusinessCentral/environments/' + EnvironmentName + '/apps/' + AppId + '/uninstall', RequestBody));
    end;

    procedure GetAppOperation(TenantId: Text; EnvironmentName: Text; AppId: Text; OperationId: Text): Text
    begin
        Initialise(TenantId);
        exit(Get(GetBaseUrl() + 'admin/v2.25/applications/BusinessCentral/environments/' + EnvironmentName + '/apps/' + AppId + '/operations/' + OperationId));
    end;

    procedure CancelAppUpdate(TenantId: Text; EnvironmentName: Text; AppId: Text; RequestBody: JsonObject): Text
    begin
        Initialise(TenantId);
        exit(Post(GetBaseUrl() + 'admin/v2.25/applications/BusinessCentral/environments/' + EnvironmentName + '/apps/' + AppId + '/update/cancel', RequestBody));
    end;
}
