page 70802 "LH ACM Partner Setup"
{
    Caption = 'Partner Setup';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "LH ACM Partner Setup";

    InsertAllowed = false;
    DeleteAllowed = false;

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