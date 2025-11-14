page 70808 "LH ACM App Updates"
{
    ApplicationArea = All;
    Caption = 'App Updates';
    PageType = List;
    SourceTable = "LH ACM App Update";

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("App ID"; Rec."App ID")
                {
                }
                field("App Name"; Rec."App Name")
                {
                }
                field("App Publisher"; Rec."App Publisher")
                {
                }
                field("App Version"; Rec."App Version")
                {
                }
            }
        }
    }
}