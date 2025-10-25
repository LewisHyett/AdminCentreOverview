page 70804 "LH ACM Environment App"
{
    Caption = 'Environment Apps';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "LH ACM Environment App";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {

                field("App Name"; Rec."App Name")
                {
                }
                field("App ID"; Rec."App ID")
                {
                }
                field("App Publisher"; Rec."App Publisher")
                {
                }
                field("App Version"; Rec."App Version")
                {
                }
                field("Environment Name"; Rec."Environment Name")
                {
                }
                field(State; Rec.State)
                {

                }
                field("Customer Tenant"; Rec."Tenant ID")
                {
                }
            }
        }
    }
}