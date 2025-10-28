codeunit 70802 "LH ACM Apps"
{
    var
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";
        TenantAccessValidator: Codeunit "LH ACM Tenant Access Validator";

    procedure GetInstalledApps(CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        CustomerTenant: Record "LH ACM Customer Tenant";
        Response: Text;
    begin
        CustomerTenant.Get(CustomerEnvironment."Tenant ID");
        ClearExistingEnvironmentApps(CustomerTenant, CustomerEnvironment);
        if not TenantAccessValidator.ValidateTenantAccess(CustomerTenant) then
            exit;

        Response := AdminCentreAPI.GetInstalledApps(CustomerTenant."Tenant ID", CustomerEnvironment."Environment Name");
        ProcessResponse(CustomerTenant, CustomerEnvironment, Response);
    end;

    local procedure ClearExistingEnvironmentApps(var CustomerTenant: Record "LH ACM Customer Tenant"; var CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        EnvironmentApps: Record "LH ACM Environment App";
    begin
        EnvironmentApps.SetRange("Tenant ID", CustomerTenant."Tenant ID");
        EnvironmentApps.SetRange("Environment Type", CustomerEnvironment."Environment Type");
        EnvironmentApps.SetRange("Environment Name", CustomerEnvironment."Environment Name");
        EnvironmentApps.DeleteAll(true);
    end;

    local procedure ProcessResponse(CustomerTenant: Record "LH ACM Customer Tenant"; CustomerEnvironment: Record "LH ACM Customer Environment"; Response: Text)
    var
        JsonToken: JsonToken;
    begin
        if Response = '' then
            exit;

        JsonToken.ReadFrom(Response);

        if JsonToken.AsObject().Contains('code') then
            exit; // Error response

        if not JsonToken.SelectToken('value', JsonToken) then
            exit;

        ProcessApps(CustomerEnvironment, JsonToken);
    end;

    local procedure ProcessApps(var CustomerEnvironment: Record "LH ACM Customer Environment"; var JsonToken: JsonToken)
    var
        JsonArray: JsonArray;
        App: JsonToken;
    begin
        JsonArray := JsonToken.AsArray();
        foreach App in JsonArray do
            ProcessApp(CustomerEnvironment, App.AsObject());

        GetRelatedValues(CustomerEnvironment);
    end;

    local procedure ProcessApp(CustomerEnvironment: Record "LH ACM Customer Environment"; App: JsonObject)
    var
        EnvironmentApps: Record "LH ACM Environment App";
    begin
        EnvironmentApps.Init();
        EnvironmentApps."Tenant ID" := CustomerEnvironment."Tenant ID";
        EnvironmentApps."Environment Type" := CustomerEnvironment."Environment Type";
        EnvironmentApps."Environment Name" := CustomerEnvironment."Environment Name";
        EnvironmentApps."App ID" := App.GetText('id');
        EnvironmentApps."App Name" := App.GetText('name');
        EnvironmentApps."App Publisher" := App.GetText('publisher');
        EnvironmentApps."App Version" := App.GetText('version');
        Evaluate(EnvironmentApps."App Type", App.GetText('appType'));
        EnvironmentApps.State := App.GetText('state');
        EnvironmentApps.Insert();
    end;

    local procedure GetRelatedValues(CustomerEnvironment: Record "LH ACM Customer Environment"; EnvironmentApps: Record "LH ACM Environment App")
    begin
    end;

    local procedure GetRelatedValues(CustomerEnvironment: Record "LH ACM Customer Environment")
    begin
        GetAppUpdates(CustomerEnvironment);
    end;

    local procedure GetAppUpdates(var CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        AppUpdate: Record "LH ACM App Update";
        AppUJsonArrays: JsonArray;
        App: JsonToken;
        JsonToken: JsonToken;
        Response: Text;
    begin
        Response := AdminCentreAPI.GetAvailableAppUpdates(CustomerEnvironment);
        if Response = '' then
            exit;

        JsonToken.ReadFrom(Response);
        if not JsonToken.SelectToken('value', JsonToken) then
            exit;

        AppUJsonArrays := JsonToken.AsArray();
        foreach App in AppUJsonArrays do begin

            AppUpdate.Reset();
            AppUpdate.SetRange("Tenant ID", CustomerEnvironment."Tenant ID");
            AppUpdate.SetRange("Environment Type", CustomerEnvironment."Environment Type");
            AppUpdate.SetRange("Environment Name", CustomerEnvironment."Environment Name");
            AppUpdate.SetRange("App ID", App.AsObject().GetText('appId'));
            AppUpdate.DeleteAll(true);

            AppUpdate.Init();
            AppUpdate."Tenant ID" := CustomerEnvironment."Tenant ID";
            AppUpdate."Environment Type" := CustomerEnvironment."Environment Type";
            AppUpdate."Environment Name" := CustomerEnvironment."Environment Name";
            AppUpdate."App ID" := App.AsObject().GetText('appId');
            AppUpdate."App Version" := App.AsObject().GetText('version');
            AppUpdate."App Name" := App.AsObject().GetText('name');
            AppUpdate."App Publisher" := App.AsObject().GetText('publisher');
            AppUpdate.Insert();
        end;
    end;
}