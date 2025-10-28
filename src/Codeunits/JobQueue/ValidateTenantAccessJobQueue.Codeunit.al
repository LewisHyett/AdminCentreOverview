codeunit 70818 "LH ACM Validate Tenant Access"
{
    trigger OnRun()
    var
        CustomerTenant: Record "LH ACM Customer Tenant";
        TenantAccessValidator: Codeunit "LH ACM Tenant Access Validator";
    begin
        // Only check tenants that haven't been checked recently
        CustomerTenant.SetFilter("Next API Access Check", '<%1|=%2', CurrentDateTime, 0DT);
        if CustomerTenant.FindSet(true) then
            repeat
                TenantAccessValidator.ValidateTenantAccess(CustomerTenant);
                Commit();
                Sleep(100); // Rate limiting
            until CustomerTenant.Next() = 0;
    end;
}