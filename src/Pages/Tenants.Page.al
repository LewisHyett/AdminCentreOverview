page 70800 "LH ACM Customer Tenants"
{
    ApplicationArea = All;
    Caption = 'Customer Tenants';
    CardPageId = "LH ACM Customer Tenant Card";
    Editable = false;
    PageType = List;
    SourceTable = "LH ACM Customer Tenant";
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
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
                field(Environments; Rec.Environments)
                {
                }
                field("API Access Status"; Rec."API Access Status")
                {
                }
                field("Last API Access Check"; Rec."Next API Access Check")
                {
                }
            }
        }
    }
}