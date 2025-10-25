codeunit 70802 "LH ACM Apps"
{
    procedure GetInstalledApps(CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        CustomerTenant: Record "LH ACM Customer Tenant";
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";
        Response: Text;
    begin
        CustomerTenant.Get(CustomerEnvironment."Tenant ID");
        ClearExistingEnvironmentApps(CustomerTenant, CustomerEnvironment);
        Response := AdminCentreAPI.GetInstalledApps(CustomerTenant."Tenant Id", CustomerEnvironment."Environment Name");
        ProcessResponse(CustomerTenant, CustomerEnvironment, Response);
    end;

    local procedure ClearExistingEnvironmentApps(var CustomerTenant: Record "LH ACM Customer Tenant"; var CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        EnvironmentApps: Record "LH ACM Environment App";
    begin
        EnvironmentApps.SetRange("Tenant ID", CustomerTenant."Tenant ID");
        EnvironmentApps.SetRange("Environment Name", CustomerEnvironment."Environment Name");
        EnvironmentApps.DeleteAll(true);
    end;

    local procedure ProcessResponse(CustomerTenant: Record "LH ACM Customer Tenant"; CustomerEnvironment: Record "LH ACM Customer Environment"; Response: Text)
    var
        JsonToken: JsonToken;
        JsonArray: JsonArray;
        App: JsonToken;
    begin
        if Response = '' then
            exit;

        JsonToken.ReadFrom(Response);
        if not JsonToken.SelectToken('value', JsonToken) then
            exit;

        JsonArray := JsonToken.AsArray();
        foreach App in JsonArray do
            ProcessApp(CustomerEnvironment, App.AsObject());
    end;

    local procedure ProcessApp(CustomerEnvironment: Record "LH ACM Customer Environment"; App: JsonObject)
    var
        EnvironmentApps: Record "LH ACM Environment App";
    begin
        EnvironmentApps.Init();
        EnvironmentApps."Tenant ID" := CustomerEnvironment."Tenant ID";
        EnvironmentApps."Environment Name" := CustomerEnvironment."Environment Name";
        EnvironmentApps."App ID" := App.GetText('id');
        EnvironmentApps."App Name" := App.GetText('name');
        EnvironmentApps."App Publisher" := App.GetText('publisher');
        EnvironmentApps."App Version" := App.GetText('version');
        Evaluate(EnvironmentApps."App Type", App.GetText('appType'));
        EnvironmentApps.State := App.GetText('state');
        EnvironmentApps.Insert();
    end;

}