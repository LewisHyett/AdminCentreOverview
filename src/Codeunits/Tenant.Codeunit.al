codeunit 70804 "LH ACM Admin Tenant"
{
    var
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";
        TenantAccessValidator: Codeunit "LH ACM Tenant Access Validator";

    procedure GetTenantData(CustomerTenant: Record "LH ACM Customer Tenant")
    begin
        ResetQuotas(CustomerTenant);
        if not TenantAccessValidator.ValidateTenantAccess(CustomerTenant) then
            exit;

        GetQuotas(CustomerTenant);
    end;

    local procedure GetQuotas(var CustomerTenant: Record "LH ACM Customer Tenant")
    var
        EnvironmentCountJsonObject: JsonObject;
        JsonObject: JsonObject;
        JsonToken: JsonToken;
        Response: Text;
    begin
        Response := AdminCentreAPI.GetQuotas(CustomerTenant."Tenant ID");
        if Response = '' then
            exit;

        JsonObject.ReadFrom(Response);
        if JsonObject.SelectToken('environmentsCount', JsonToken) then begin
            EnvironmentCountJsonObject := JsonToken.AsObject();
            CustomerTenant."Production Environment Quota" := EnvironmentCountJsonObject.GetInteger('production', true);
            CustomerTenant."Sandbox Environment Quota" := EnvironmentCountJsonObject.GetInteger('sandbox', true);
        end;
        if JsonObject.SelectToken('storageInKilobytes', JsonToken) then begin
            EnvironmentCountJsonObject := JsonToken.AsObject();
            CustomerTenant."Default (Storage GB)" := ConvertKiloBytesToGigabytes(EnvironmentCountJsonObject.GetBigInteger('default', true));
            CustomerTenant."User License (Storage GB)" := ConvertKiloBytesToGigabytes(EnvironmentCountJsonObject.GetBigInteger('userLicenses', true));
            CustomerTenant."Additional (Storage GB)" := ConvertKiloBytesToGigabytes(EnvironmentCountJsonObject.GetBigInteger('additionalCapacity', true));
            CustomerTenant."Total Capacity Allowed (GB)" := ConvertKiloBytesToGigabytes(EnvironmentCountJsonObject.GetBigInteger('total', true));
        end;
        CustomerTenant.Modify(true);
    end;

    local procedure ConvertKiloBytesToGigabytes(Kilobytes: BigInteger): Decimal
    begin
        exit(Round(Kilobytes / 1024 / 1024, 0.01));
    end;

    local procedure ResetQuotas(var CustomerTenant: Record "LH ACM Customer Tenant")
    begin
        CustomerTenant."Total Capacity Allowed (GB)" := 0;
        CustomerTenant."User License (Storage GB)" := 0;
        CustomerTenant."Default (Storage GB)" := 0;
        CustomerTenant."Additional (Storage GB)" := 0;
        CustomerTenant."Production Environment Quota" := 0;
        CustomerTenant."Sandbox Environment Quota" := 0;
        CustomerTenant.Modify(true);
    end;
}