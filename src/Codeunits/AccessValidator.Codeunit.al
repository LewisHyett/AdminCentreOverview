codeunit 70820 "LH ACM Tenant Access Validator"
{
    var
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";
        CacheValidityMinutes: Integer;

    procedure ValidateTenantAccess(var CustomerTenant: Record "LH ACM Customer Tenant"): Boolean
    begin
        // Use cached result if recent
        if IsCacheValid(CustomerTenant) then
            exit(CustomerTenant."API Access Status" = CustomerTenant."API Access Status"::Accessible);

        exit(CheckAndUpdateAccess(CustomerTenant));
    end;

    local procedure IsCacheValid(CustomerTenant: Record "LH ACM Customer Tenant"): Boolean
    begin
        CacheValidityMinutes := 60; // Cache for 1 hour

        if CustomerTenant."API Access Status" <> CustomerTenant."API Access Status"::Accessible then
            exit(false);

        if CustomerTenant."Next API Access Check" = 0DT then
            exit(false);

        // Check if current time is before the next check time
        exit(CurrentDateTime < CustomerTenant."Next API Access Check");
    end;

    local procedure CheckAndUpdateAccess(var CustomerTenant: Record "LH ACM Customer Tenant"): Boolean
    var
        Response: Text;
        IsAccessible: Boolean;
    begin
        // Use a lightweight endpoint to test access
        Response := AdminCentreAPI.GetEnvironments(CustomerTenant."Tenant ID");
        IsAccessible := ValidateResponse(Response);

        // Update tenant record with next check time
        CustomerTenant."Next API Access Check" := CurrentDateTime + (CacheValidityMinutes * 60 * 1000);
        if IsAccessible then
            CustomerTenant."API Access Status" := CustomerTenant."API Access Status"::Accessible
        else
            CustomerTenant."API Access Status" := CustomerTenant."API Access Status"::"Access Denied";

        CustomerTenant.Modify(false);
        exit(IsAccessible);
    end;

    local procedure ValidateResponse(Response: Text): Boolean
    var
        JsonToken: JsonToken;
        ResponseObj: JsonObject;
    begin
        if Response = '' then
            exit(false);

        if not JsonToken.ReadFrom(Response) then
            exit(false);

        if not JsonToken.IsObject() then
            exit(false);

        ResponseObj := JsonToken.AsObject();

        // Check for error response
        if ResponseObj.Contains('code') or ResponseObj.Contains('error') then
            exit(false);

        // Valid response should have 'value' array for environments
        exit(ResponseObj.Contains('value'));
    end;

    procedure ValidateBeforeOperation(var CustomerTenant: Record "LH ACM Customer Tenant")
    begin
        if not ValidateTenantAccess(CustomerTenant) then
            Error('Access denied to tenant %1. Please verify API permissions.', CustomerTenant."Tenant ID");
    end;

    procedure GetAccessStatusText(CustomerTenant: Record "LH ACM Customer Tenant"): Text
    begin
        case CustomerTenant."API Access Status" of
            CustomerTenant."API Access Status"::Unknown:
                exit('Not checked');
            CustomerTenant."API Access Status"::Accessible:
                exit(StrSubstNo('Accessible (next check %1)', Format(CustomerTenant."Next API Access Check")));
            CustomerTenant."API Access Status"::"Access Denied":
                exit(StrSubstNo('Access denied (next check %1)', Format(CustomerTenant."Next API Access Check")));
            CustomerTenant."API Access Status"::Error:
                exit('Error during validation');
        end;
    end;
}