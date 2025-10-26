permissionset 70800 LHACMPermission
{
    Assignable = true;
    Caption = 'LH Admin Centre Manager';
    Permissions = tabledata "LH ACM Action Log" = RIMD,
        tabledata "LH ACM Admin Centre Overview" = RIMD,
        tabledata "LH ACM Customer Environment" = RIMD,
        tabledata "LH ACM Customer Tenant" = RIMD,
        tabledata "LH ACM Environment App" = RIMD,
        tabledata "LH ACM Partner Setup" = RIMD,
        table "LH ACM Action Log" = X,
        table "LH ACM Admin Centre Overview" = X,
        table "LH ACM Customer Environment" = X,
        table "LH ACM Customer Tenant" = X,
        table "LH ACM Environment App" = X,
        table "LH ACM Partner Setup" = X,
        codeunit "LH ACM Admin Centre API" = X,
        codeunit "LH ACM Admin Get Used Storage" = X,
        codeunit "LH ACM Admin Tenant" = X,
        codeunit "LH ACM Apps" = X,
        codeunit "LH ACM Get Environment" = X,
        page "LH ACM Action Log" = X,
        page "LH ACM Admin Centre Overview" = X,
        page "LH ACM Customer Environments" = X,
        page "LH ACM Customer Tenant Card" = X,
        page "LH ACM Customer Tenants" = X,
        page "LH ACM Environment App" = X,
        page "LH ACM Partner Setup" = X,
        tabledata "LH ACM Env. Update Schedule" = RIMD,
        table "LH ACM Env. Update Schedule" = X,
        tabledata "LH ACM App Update" = RIMD,
        table "LH ACM App Update" = X,
        page "LH ACM Environment Schedule" = X;
}