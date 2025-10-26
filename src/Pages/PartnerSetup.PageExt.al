page 70802 "LH ACM Partner Setup"
{
    ApplicationArea = All;
    Caption = 'Partner Setup';
    DeleteAllowed = false;
    InsertAllowed = false;
    PageType = Card;
    SourceTable = "LH ACM Partner Setup";
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Client Id"; Rec."Client Id")
                {
                }
                field("Client Secret"; Rec."Client Secret")
                {
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;
}