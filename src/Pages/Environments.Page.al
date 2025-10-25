page 70803 "LH ACM Customer Environments"
{
    Caption = 'Customer Environments';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "LH ACM Customer Environment";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Control01)
            {
                FreezeColumn = "Environment Name";
                field("Tenant Id"; Rec."Tenant ID")
                {
                }
                field(Domain; Rec.Domain)
                {
                }
                field("Environment Type"; Rec."Environment Type")
                {
                }
                field("Environment Name"; Rec."Environment Name")
                {
                }
                field(Name; Rec.Name)
                {
                    Visible = false;
                }
                field("Version"; Rec."Version")
                {
                }
                field(Status; Rec.Status)
                {
                }
                field("Used Size (GB)"; Rec."Used Size (GB)")
                {
                }
                field("Country Code"; Rec."Country Code")
                {
                }
                field(Apps; Rec.Apps)
                {

                }
                field(Location; Rec.Location)
                {
                }
                field("Geo Name"; Rec."Geo Name")
                {
                }
                field("Preferred End Time"; Rec."Preferred End Time")
                {
                }
                field("Preferred Start Time"; Rec."Preferred Start Time")
                {
                }
                field("App Source Update Cadence"; Rec."App Source Update Cadence")
                {
                }
                field("Grace Period Start Date"; Rec."Grace Period Start Date")
                {
                }
                field("Enforced Update Start Date"; Rec."Enforced Update Start Date")
                {
                }
                field("Time Zone Id"; Rec."Time Zone Id")
                {
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshApps)
            {
                Caption = 'Refresh Installed Apps';
                Image = Refresh;
                Scope = Repeater;
                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                    GetApps: Codeunit "LH ACM Apps";
                begin
                    CurrPage.SetSelectionFilter(CustomerEnvironment);
                    if CustomerEnvironment.FindSet() then
                        repeat
                            CustomerEnvironment.GetInstalledApps();
                        until CustomerEnvironment.Next() = 0;
                end;
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process';

                actionref(RefreshApps_Promoted; RefreshApps)
                {
                }
            }
        }
    }
}