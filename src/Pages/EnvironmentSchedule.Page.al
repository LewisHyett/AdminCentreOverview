page 70807 "LH ACM Environment Schedule"
{
    ApplicationArea = All;
    Caption = 'Environment Schedule';
    DataCaptionFields = "Environment Name";
    DeleteAllowed = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = List;
    SourceTable = "LH ACM Env. Update Schedule";
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Environment Name"; Rec."Environment Name")
                {
                    Visible = false;
                }
                field("Target Version"; Rec."Target Version")
                {
                }
                field("Target Version Type"; Rec."Target Version Type")
                {
                }
                field(Available; Rec.Available)
                {
                }
                field("Scheduled Update DateTime"; Rec."Scheduled Update DateTime")
                {
                }
                field("Expected Availability"; Rec."Expected Availability")
                {
                }
                field("Rollout Status"; Rec."Rollout Status")
                {
                }
            }
        }
    }
}