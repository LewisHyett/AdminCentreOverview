codeunit 70800 "LH ACM Get Environment"
{
    var
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";
        TenantAccessValidator: Codeunit "LH ACM Tenant Access Validator";

    procedure GetEnvironments(var CustomerTenant: Record "LH ACM Customer Tenant")
    begin
        ClearCustomerEnvironments(CustomerTenant."Tenant ID");
        if not TenantAccessValidator.ValidateTenantAccess(CustomerTenant) then
            exit;
        ProcessReponse(CustomerTenant, AdminCentreAPI.GetEnvironments(CustomerTenant."Tenant ID"));
        Commit();

        CustomerTenant.GetUsedStorageForEnvironments();
    end;

    procedure GetEnvironment(var CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        CustomerTenant: Record "LH ACM Customer Tenant";
        EnvironmentName: Text;
    begin
        EnvironmentName := CustomerEnvironment."Environment Name";
        CustomerTenant.Get(CustomerEnvironment."Tenant ID");

        ClearCustomerEnvironment(CustomerEnvironment."Tenant ID", CustomerEnvironment."Environment Name");
        if not TenantAccessValidator.ValidateTenantAccess(CustomerTenant) then
            exit;
        ProcessReponse(CustomerTenant, AdminCentreAPI.GetEnvironment(CustomerTenant."Tenant ID", EnvironmentName));
        Commit();

        CustomerTenant.GetUsedStorageForEnvironments();
    end;

    local procedure ProcessReponse(CustomerTenant: Record "LH ACM Customer Tenant"; Response: Text)
    var
        JsonArray: JsonArray;
        Environment: JsonToken;
        JsonToken: JsonToken;
    begin
        if Response = '' then
            exit;

        JsonToken.ReadFrom(Response);
        if JsonToken.AsObject().Contains('code') then
            exit; // Error response

        if JsonToken.SelectToken('value', JsonToken) then begin
            JsonArray := JsonToken.AsArray();
            foreach Environment in JsonArray do
                ProcessEnvironment(CustomerTenant, Environment.AsObject());
        end else
            ProcessEnvironment(CustomerTenant, JsonToken.AsObject());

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
        CustomerEnvironment.Location := EnvironmentObject.GetText('locationName');
        CustomerEnvironment."Geo Name" := EnvironmentObject.GetText('geoName');
        CustomerEnvironment."App Source Update Cadence" := EnvironmentObject.GetText('appSourceAppsUpdateCadence');

        // Version Details
        CopyVersionObject(EnvironmentObject, CustomerEnvironment);
        CustomerEnvironment.Insert(true);

        GetRelatedValues(CustomerTenant, CustomerEnvironment);
    end;

    local procedure ClearCustomerEnvironments(TenantId: Text)
    var
        CustomerEnvironment: Record "LH ACM Customer Environment";
    begin
        ClearCustomerEnvironment(TenantId, '');
    end;

    local procedure ClearCustomerEnvironment(TenantId: Text; EnvironmentName: Text)
    var
        CustomerEnvironment: Record "LH ACM Customer Environment";
    begin
        CustomerEnvironment.SetRange("Tenant ID", TenantId);
        if EnvironmentName <> '' then
            CustomerEnvironment.SetRange("Environment Name", EnvironmentName);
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
        GetUpdateSettingsForEnvironment(CustomerTenant, CustomerEnvironment);
        GetScheduledUpdate(CustomerTenant, CustomerEnvironment);
        CustomerEnvironment.Modify(true);

        GetUpdateOptionsForEnvironment(CustomerEnvironment);
        GetInstalledApps(CustomerTenant, CustomerEnvironment);
    end;

    local procedure GetInstalledApps(CustomerTenant: Record "LH ACM Customer Tenant"; var CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        GetInstalledApps: Codeunit "LH ACM Apps";
    begin
        GetInstalledApps.GetInstalledApps(CustomerEnvironment);
    end;

    local procedure GetUpdateSettingsForEnvironment(CustomerTenant: Record "LH ACM Customer Tenant"; var CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        JsonObject: JsonObject;
        Response: Text;
    begin
        Response := AdminCentreAPI.GetUpdateSettingsForEnvironment(CustomerTenant."Tenant ID", CustomerEnvironment."Environment Name");
        if Response = '' then
            exit;

        JsonObject.ReadFrom(Response);
        CustomerEnvironment."Preferred Start Time" := DT2Time(JsonObject.GetDateTime('preferredStartTimeUtc', true));
        CustomerEnvironment."Preferred End Time" := DT2Time(JsonObject.GetDateTime('preferredEndTimeUtc', true));
        CustomerEnvironment."Time Zone Id" := JsonObject.GetText('timeZoneId');
    end;

    local procedure GetUpdateOptionsForEnvironment(CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        EnvUpdateSchedule: Record "LH ACM Env. Update Schedule";
        Month, Year : Integer;
        JsonArray: JsonArray;
        ExpectedAvailabilityJsonObject, ScheduleDetailsJsonObject, UpdateJsonObject : JsonObject;
        JsonToken: JsonToken;
        Update: JsonToken;
        Response: Text;
    begin
        if not CustomerEnvironment.IsActiveState() then
            exit;

        Response := AdminCentreAPI.GetUpdateOptionsForEnvironment(CustomerEnvironment);
        if Response = '' then
            exit;

        JsonToken.ReadFrom(Response);
        if not JsonToken.SelectToken('value', JsonToken) then
            exit;

        JsonArray := JsonToken.AsArray();
        foreach Update in JsonArray do begin
            UpdateJsonObject := Update.AsObject();
            EnvUpdateSchedule.Init();
            EnvUpdateSchedule."Tenant Id" := CustomerEnvironment."Tenant ID";
            EnvUpdateSchedule."Environment Type" := CustomerEnvironment."Environment Type";
            EnvUpdateSchedule."Environment Name" := CustomerEnvironment."Environment Name";
            EnvUpdateSchedule."Target Version" := UpdateJsonObject.GetText('targetVersion', true);
            EnvUpdateSchedule.Selected := UpdateJsonObject.GetBoolean('selected', true);
            EnvUpdateSchedule.Available := UpdateJsonObject.GetBoolean('available', true);

            if UpdateJsonObject.Contains('scheduleDetails') then begin
                ScheduleDetailsJsonObject := UpdateJsonObject.GetObject('scheduleDetails');
                EnvUpdateSchedule."Latest Selectable DateTime" := ScheduleDetailsJsonObject.GetDateTime('latestSelectableDateTime', true);
                EnvUpdateSchedule."Scheduled Update DateTime" := ScheduleDetailsJsonObject.GetDateTime('selectedDateTime', true);
                EnvUpdateSchedule."Ignore Update Window" := ScheduleDetailsJsonObject.GetBoolean('ignoreUpdateWindow', true);
                EnvUpdateSchedule."Rollout Status" := ScheduleDetailsJsonObject.GetText('rolloutStatus', true);
            end;

            if UpdateJsonObject.Contains('expectedAvailability') then begin
                ExpectedAvailabilityJsonObject := UpdateJsonObject.GetObject('expectedAvailability');
                Month := ExpectedAvailabilityJsonObject.GetInteger('month', true);
                Year := ExpectedAvailabilityJsonObject.GetInteger('year', true);
                EnvUpdateSchedule."Expected Availability" := DMY2Date(1, Month, Year);
            end;

            EnvUpdateSchedule."Target Version Type" := UpdateJsonObject.GetText('targetVersionType', true);

            EnvUpdateSchedule.Insert(true);
        end;
    end;

    local procedure GetScheduledUpdate(CustomerTenant: Record "LH ACM Customer Tenant"; var CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        JsonObject: JsonObject;
        Response: Text;
    begin
        Response := AdminCentreAPI.GetScheduledUpdate(CustomerEnvironment);
        if Response = '' then
            exit;

        JsonObject.ReadFrom(Response);
        CustomerEnvironment."Upgrade Date" := DT2Date(JsonObject.GetDateTime('upgradeDate', true));
        CustomerEnvironment."Current Upgrade Version" := JsonObject.GetText('targetVersion', true);
    end;
}