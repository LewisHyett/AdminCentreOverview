page 70806 "LH ACM Action Log"
{
    ApplicationArea = All;
    Caption = 'Admin Centre Action Log';
    PageType = List;
    SourceTable = "LH ACM Action Log";
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(Control01)
            {
                field("Tenant ID"; Rec."Tenant ID")
                {

                }
                field("Environment Name"; Rec."Environment Name")
                {

                }
                field(Operation; Rec.Operation)
                {

                }
                field("App Id"; Rec."App Id")
                {

                }
            }
        }
    }
}