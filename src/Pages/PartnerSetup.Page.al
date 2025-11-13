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

    actions
    {
        area(Navigation)
        {
            action(ActionLog)
            {
                Caption = 'View Action Log';
                Image = Log;
                RunObject = page "LH ACM Action Log";
            }
            action(CreateJobQueueEntry)
            {
                Caption = 'Create Get Environments Job Queue Entry';
                Image = QuestionaireSetup;
                trigger OnAction()
                var
                    GetEnvironmentsJobQueue: Codeunit "LH ACM Get Envs Job Queue";
                begin
                    GetEnvironmentsJobQueue.CreateJobQueueEntry();
                end;
            }
            action(CreateJobQQueueStorage)
            {
                Caption = 'Create Get Storage Job Queue Entry';
                Image = QuestionaireSetup;
                trigger OnAction()
                var
                    GetStorageJobQueue: Codeunit "LH ACM Get Used Storage JQ";
                begin
                    GetStorageJobQueue.CreateJobQueueEntry();
                end;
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