codeunit 70803 "LH ACM Admin Get Used Storage"
{
    TableNo = "LH ACM Customer Tenant";

    trigger OnRun()
    begin
        GetUsedStorageForEnvironments(Rec."Tenant ID");
        Rec.SetIsOverCapacity();
        Commit();
    end;

    var
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";

    procedure GetUsedStorageForEnvironment(var CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        CustomerTenant: Record "LH ACM Customer Tenant";
        Response: Text;
    begin
        if not CustomerTenant.Get(CustomerEnvironment."Tenant ID") then
            exit;

        Response := AdminCentreAPI.GetUsedStorageForEnvironment(CustomerTenant."Tenant ID", CustomerEnvironment."Environment Name");
        ProcessUsedStorage(CustomerTenant."Tenant ID", Response);
    end;

    procedure GetUsedStorageForEnvironments(TenantId: Text[50])
    var
        Response: Text;
    begin
        Response := AdminCentreAPI.GetUsedStorageForEnvironments(TenantId);
        ProcessUsedStorage(TenantId, Response);
    end;

    local procedure ProcessUsedStorage(TenantId: Text[50]; ResponseText: Text)
    var
        JsonArray: JsonArray;
        EnvironmentToken: JsonToken;
        ResponseToken: JsonToken;
    begin
        if ResponseText = '' then
            exit;

        if not ResponseToken.ReadFrom(ResponseText) then
            exit;

        if ResponseToken.SelectToken('value', ResponseToken) then begin
            JsonArray := ResponseToken.AsArray();
            foreach EnvironmentToken in JsonArray do
                ProcessSingleEnvironment(TenantId, EnvironmentToken.AsObject());
        end else
            ProcessSingleEnvironment(TenantId, ResponseToken.AsObject());
    end;

    local procedure ProcessSingleEnvironment(TenantId: Text[50]; EnvironmentObj: JsonObject)
    var
        CustomerEnvironment: Record "LH ACM Customer Environment";
        StorageInKB: BigInteger;
        EnvironmentName: Text;
    begin
        EnvironmentName := EnvironmentObj.GetText('environmentName', true);
        if EnvironmentName = '' then
            exit;

        CustomerEnvironment.SetRange("Tenant ID", TenantId);
        CustomerEnvironment.SetRange("Environment Name", EnvironmentName);
        if not CustomerEnvironment.FindFirst() then
            exit;

        StorageInKB := EnvironmentObj.GetBigInteger('databaseStorageInKilobytes', true);
        CustomerEnvironment."Used Size (GB)" := Round(StorageInKB / 1024 / 1024, 0.01);
        CustomerEnvironment.Modify(true);
    end;
}