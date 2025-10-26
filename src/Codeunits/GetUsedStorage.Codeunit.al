codeunit 70803 "LH ACM Admin Get Used Storage"
{
    TableNo = "LH ACM Customer Tenant";

    trigger OnRun()
    var
        CustomerTenant: Record "LH ACM Customer Tenant";
    begin
        SelectLatestVersion();

        CustomerTenant.Reset();
        if Rec."Tenant ID" <> '' then
            CustomerTenant.SetRange("Tenant ID", Rec."Tenant ID");
        if CustomerTenant.FindSet() then
            repeat
                GetUsedStorageForEnvironments(CustomerTenant."Tenant ID");
            until CustomerTenant.Next() = 0;
    end;

    var
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";

    local procedure GetUsedStorageForEnvironment(var CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        CustomerTenant: Record "LH ACM Customer Tenant";
        EnvSizeKilobytes: BigInteger;
        JsonObject: JsonObject;
        Response: Text;
    begin
        if not CustomerEnvironment.IsActiveState() then
            exit;

        Response := AdminCentreAPI.GetUsedStorageForEnvironment(CustomerTenant."Tenant ID", CustomerEnvironment."Environment Name");
        if Response = '' then
            exit;

        JsonObject.ReadFrom(Response);
        EnvSizeKilobytes := JsonObject.GetBigInteger('databaseStorageInKilobytes', true);
        CustomerEnvironment."Used Size (GB)" := Round(EnvSizeKilobytes / 1024 / 1024, 0.01);
        CustomerEnvironment.Modify(true);
    end;

    procedure GetUsedStorageForEnvironments(TenantId: Text[50])
    var
        CustomerEnvironment: Record "LH ACM Customer Environment";
        JsonArray: JsonArray;
        Environment: JsonToken;
        JsonToken: JsonToken;
        Response: Text;
    begin
        Response := AdminCentreAPI.GetUsedStorageForEnvironments(TenantId);
        if Response = '' then
            exit;

        JsonToken.ReadFrom(Response);
        if not JsonToken.SelectToken('value', JsonToken) then
            exit;

        JsonArray := JsonToken.AsArray();
        foreach Environment in JsonArray do begin
            CustomerEnvironment.Reset();
            CustomerEnvironment.SetRange("Tenant ID", TenantId);
            CustomerEnvironment.SetRange("Environment Name", Environment.AsObject().GetText('environmentName'));
            if CustomerEnvironment.FindFirst() then begin
                CustomerEnvironment."Used Size (GB)" := Round(Environment.AsObject().GetBigInteger('databaseStorageInKilobytes', true) / 1024 / 1024, 0.01);
                CustomerEnvironment.Modify(true);
            end;
        end;
    end;
}