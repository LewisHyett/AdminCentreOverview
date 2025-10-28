page 70801 "LH ACM Customer Tenant Card"
{
    ApplicationArea = All;
    Caption = 'Customer Tenant Card';
    PageType = Card;
    SourceTable = "LH ACM Customer Tenant";
    DataCaptionFields = "Customer Name", "Tenant ID";

    layout
    {
        area(Content)
        {
            group(General)
            {

                field("Tenant ID"; Rec."Tenant ID")
                {
                }
                field(Domain; Rec.Domain)
                {
                }
                field("Customer No."; Rec."Customer No.")
                {
                }
                field("Customer Name"; Rec."Customer Name")
                {
                }
                field("API Access Status"; Rec."API Access Status")
                {
                }
                field("Next API Access Check"; Rec."Next API Access Check")
                {
                }
                field("Token Expiry"; Rec."Token Expiry")
                {
                }
            }

            group(EnvironmentStats)
            {
                Caption = 'Environment Statistics';
                Editable = false;

                field(Environments; Rec.Environments)
                {
                }
                group(Quota)
                {
                    field("Sandbox Environment Quota"; Rec."Sandbox Environment Quota")
                    {
                        Caption = 'Sandbox';
                    }
                    field("Production Environment Quota"; Rec."Production Environment Quota")
                    {
                        Caption = 'Production';
                    }
                }
                group(StorageStats)
                {
                    Caption = 'Storage Statistics';
                    field("Default (Storage GB)"; Rec."Default (Storage GB)")
                    {
                    }
                    field("Additional (Storage GB)"; Rec."Additional (Storage GB)")
                    {
                    }
                    field("User License (Storage GB)"; Rec."User License (Storage GB)")
                    {
                    }
                    field("Total Capacity Allowed (GB)"; Rec."Total Capacity Allowed (GB)")
                    {
                    }
                    field("Used Capacity (GB)"; Rec."Used Capacity (GB)")
                    {
                        StyleExpr = UsedCapacityStyle;
                    }
                    field("Is Over Capacity"; Rec."Is Over Capacity")
                    {
                    }
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(GetTenantData)
            {
                Caption = 'Get Tenant Data';
                Image = Refresh;
                trigger OnAction()
                var
                    AdminTenant: Codeunit "LH ACM Admin Tenant";
                begin
                    AdminTenant.GetTenantData(Rec);
                end;
            }
            action(GetEnvironments)
            {
                Caption = 'Get Environments';
                Image = Refresh;
                trigger OnAction()
                var
                    GetEnv: Codeunit "LH ACM Get Environment";
                begin
                    GetEnv.GetEnvironments(Rec);
                end;
            }
            action(ViewTokenInfo)
            {
                Caption = 'View Token Info';
                Image = Info;
                trigger OnAction()
                begin
                    Message(Rec.GetTokenInfo());
                end;
            }
            action(RefreshAccessToken)
            {
                Caption = 'Refresh Access Token';
                Image = Refresh;
                trigger OnAction()
                begin
                    Rec.RefreshAccessToken();
                    Message('Access token refreshed successfully.');
                    CurrPage.Update(false);
                end;
            }
            action(ClearAccessToken)
            {
                Caption = 'Clear Access Token';
                Image = Delete;
                trigger OnAction()
                begin
                    if Confirm('Are you sure you want to clear the cached access token?') then begin
                        Rec.ClearAccessToken();
                        Message('Access token cleared.');
                        CurrPage.Update(false);
                    end;
                end;
            }
        }
        area(Navigation)
        {
            action(ViewEnvironments)
            {
                Caption = 'View Environments';
                Image = View;
                RunObject = page "LH ACM Customer Environments";
                RunPageLink = "Tenant ID" = field("Tenant ID");
            }
            action(OpenAdminCentre)
            {
                Caption = 'Open Admin Centre';
                Image = LinkWeb;
                trigger OnAction()
                begin
                    Rec.OpenAdminCentre();
                end;
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process';
                actionref(GetTenantData_Promoted; GetTenantData)
                {
                }
                actionref(GetEnvironments_Promoted; GetEnvironments)
                {
                }
                actionref(RefreshAccessToken_Promoted; RefreshAccessToken)
                {
                }
                actionref(ViewTokenInfo_Promoted; ViewTokenInfo)
                {
                }
            }
            group(Category_Report)
            {
                Caption = 'Navigation';

                actionref(ViewEnvironments_Promoted; ViewEnvironments)
                {
                }
                actionref(OpenAdminCentre_Promoted; OpenAdminCentre)
                {
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        SetCapacityStyle();
    end;

    local procedure SetCapacityStyle()
    begin
        if Rec."Used Capacity (GB)" > Rec."Total Capacity Allowed (GB)" then
            UsedCapacityStyle := 'Attention'
        else
            UsedCapacityStyle := 'Standard';
    end;

    var
        UsedCapacityStyle: Text;
}