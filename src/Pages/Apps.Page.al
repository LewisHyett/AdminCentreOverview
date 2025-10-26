page 70804 "LH ACM Environment App"
{
    ApplicationArea = All;
    Caption = 'Environment Apps';
    DeleteAllowed = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = List;
    SourceTable = "LH ACM Environment App";
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Customer Tenant"; Rec."Tenant ID")
                {
                }
                field("Environment Name"; Rec."Environment Name")
                {
                }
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
                field("Available Update Version"; Rec."Available Update Version")
                {
                }
                field("App Type"; Rec."App Type")
                {
                }
                field(State; Rec.State)
                {
                }
            }
        }
    }
}