codeunit 70813 "LH ACM Get Used Storage JQ"
{

    trigger OnRun()
    var
        CustomerTenant: Record "LH ACM Customer Tenant";
        AdminGetUsedStorage: Codeunit "LH ACM Admin Get Used Storage";
    begin
        SelectLatestVersion();

        CustomerTenant.Reset();
        CustomerTenant.SetRange("API Access Status", CustomerTenant."API Access Status"::Accessible);
        if CustomerTenant.FindSet() then
            repeat
                AdminGetUsedStorage.GetUsedStorageForEnvironments(CustomerTenant."Tenant ID");
            until CustomerTenant.Next() = 0;
    end;
}