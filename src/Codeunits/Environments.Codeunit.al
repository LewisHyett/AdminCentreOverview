codeunit 70800 "LH ACM Get Environment"
{
    var
        TESAdminCentreAPI: Codeunit "LH ACM Admin Centre API";

    procedure GetEnvironments(var CustomerTenant: Record "LH ACM Customer Tenant")
    var
        Response: Text;
    begin
        ClearCustomerEnvironments(CustomerTenant);
        ProcessReponse(CustomerTenant, TESAdminCentreAPI.GetEnvironments(CustomerTenant."Tenant Id"));
        Commit();

        CustomerTenant.GetUsedStorageForEnvironments();
    end;

    local procedure ProcessReponse(CustomerTenant: Record "LH ACM Customer Tenant"; Response: Text)
    var
        JsonToken: JsonToken;
        JsonArray: JsonArray;
        Environment: JsonToken;
    begin
        if Response = '' then
            exit;

        JsonToken.ReadFrom(Response);
        if not JsonToken.SelectToken('value', JsonToken) then
            exit;

        JsonArray := JsonToken.AsArray();
        foreach Environment in JsonArray do
            ProcessEnvironment(CustomerTenant, Environment.AsObject());
    end;

    local procedure ProcessEnvironment(CustomerTenant: Record "LH ACM Customer Tenant"; EnvironmentObject: JsonObject)
    var
        CustomerEnvironment: Record "LH ACM Customer Environment";
    begin
        CustomerEnvironment.Init();
        CustomerEnvironment."Tenant ID" := CustomerTenant."Tenant ID";
        CustomerEnvironment."Environment Type" := EnvironmentObject.GetText('type');
        CustomerEnvironment."Environment Name" := EnvironmentObject.GetText('name');
        CustomerEnvironment.Name := EnvironmentObject.GetText('friendlyName');
        CustomerEnvironment.Status := EnvironmentObject.GetText('status');

        // Region
        CustomerEnvironment."Country Code" := EnvironmentObject.GetText('countryCode');
        CustomerEnvironment."Ring Name" := EnvironmentObject.GetText('ringName');
        CustomerEnvironment."Location" := EnvironmentObject.GetText('locationName');
        CustomerEnvironment."Geo Name" := EnvironmentObject.GetText('geoName');

        // Version Details
        CopyVersionObject(EnvironmentObject, CustomerEnvironment);
        CustomerEnvironment.Insert(true);

        GetRelatedValues(CustomerTenant, CustomerEnvironment);
    end;

    local procedure ClearCustomerEnvironments(var CustomerTenant: Record "LH ACM Customer Tenant")
    var
        CustomerEnvironment: Record "LH ACM Customer Environment";
    begin
        CustomerEnvironment.SetRange("Tenant ID", CustomerTenant."Tenant ID");
        CustomerEnvironment.DeleteAll(true);
    end;

    local procedure CopyVersionObject(EnvironmentObject: JsonObject; var CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        VersionJsonObject: JsonObject;
    begin
        VersionJsonObject := EnvironmentObject.GetObject('versionDetails');
        CustomerEnvironment.Version := VersionJsonObject.GetText('version');
        CustomerEnvironment."Grace Period Start Date" := VersionJsonObject.GetDateTime('gracePeriodStartDateTime', true);
        CustomerEnvironment."Enforced Update Start Date" := VersionJsonObject.GetDateTime('enforcedUpdatePeriodStartDateTime', true);
    end;

    local procedure GetRelatedValues(CustomerTenant: Record "LH ACM Customer Tenant"; var CustomerEnvironment: Record "LH ACM Customer Environment")
    begin
        GetUsedStorageForEnvironment(CustomerTenant, CustomerEnvironment);
        GetUpdateSettingsForEnvironment(CustomerTenant, CustomerEnvironment);
        GetInstalledApps(CustomerTenant, CustomerEnvironment);
    end;

    local procedure GetUsedStorageForEnvironment(CustomerTenant: Record "LH ACM Customer Tenant"; var CustomerEnvironment: Record "LH ACM Customer Environment")
    begin
        // handled via a seperate Job Queue as this can take some time
    end;

    local procedure GetInstalledApps(CustomerTenant: Record "LH ACM Customer Tenant"; var CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        GetInstalledApps: Codeunit "LH ACM Apps";
    begin
        GetInstalledApps.GetInstalledApps(CustomerEnvironment);
    end;

    local procedure GetUpdateSettingsForEnvironment(CustomerTenant: Record "LH ACM Customer Tenant"; var CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        Response: Text;
        JsonObject: JsonObject;
    begin
        Response := TESAdminCentreAPI.GetUpdateSettingsForEnvironment(CustomerTenant."Tenant Id", CustomerEnvironment."Environment Name");
        if Response = '' then
            exit;

        JsonObject.ReadFrom(Response);
        CustomerEnvironment."Preferred Start Time" := JsonObject.GetDateTime('preferredStartTimeUtc', true);
        CustomerEnvironment."Preferred End Time" := JsonObject.GetDateTime('preferredEndTimeUtc', true);
        CustomerEnvironment."Time Zone Id" := JsonObject.GetText('timeZoneId');
        CustomerEnvironment.Modify(true);
    end;
}