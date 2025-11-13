page 70806 "LH ACM Action Log"
{
    ApplicationArea = All;
    Caption = 'Admin Centre Action Log';
    PageType = List;
    SourceTable = "LH ACM Action Log";
    UsageCategory = Administration;
    InsertAllowed = false;
    SourceTableView = sorting("Entry No.") order(Descending);

    layout
    {
        area(Content)
        {
            repeater(Control01)
            {
                field("Entry No."; Rec."Entry No.")
                {
                }
                field(Status; Rec.Status)
                {
                    StyleExpr = StatusStyle;
                }
                field(Operation; Rec.Operation)
                {
                }
                field(Description; Rec.Description)
                {

                }
                field("Tenant ID"; Rec."Tenant ID")
                {
                }
                field("Environment Type"; Rec."Environment Type")
                {
                }
                field("Environment Name"; Rec."Environment Name")
                {
                }
                field("App Id"; Rec."App Id")
                {
                }
                field("App Name"; Rec."App Name")
                {
                }
                field("Created Date Time"; Rec."Created Date Time")
                {
                }
                field("Created By"; Rec."Created By")
                {
                }
                field("Completed Date Time"; Rec."Completed Date Time")
                {
                }
                field("Error Message"; Rec."Error Message")
                {
                    StyleExpr = ErrorStyle;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ViewRequestBody)
            {
                Caption = 'View Request Body';
                Image = View;
                ToolTip = 'View the JSON request body sent to the API';
                trigger OnAction()
                var
                    RequestBody: JsonObject;
                    RequestBodyText: Text;
                begin
                    RequestBody := Rec.GetRequestBody();
                    RequestBody.WriteTo(RequestBodyText);
                    Message(RequestBodyText);
                end;
            }
            action(ViewResponse)
            {
                Caption = 'View Response';
                Image = ViewDetails;
                ToolTip = 'View the JSON response received from the API';
                trigger OnAction()
                var
                    Response: JsonObject;
                    ResponseText: Text;
                begin
                    Response := Rec.GetResponse();
                    Response.WriteTo(ResponseText);
                    Message(ResponseText);
                end;
            }
            action(UpdateOperationStatus)
            {
                Caption = 'Update Operation Status';
                Image = Refresh;
                ToolTip = 'Update the status of the operation from the API';
                trigger OnAction()
                var
                    ActionLog: Record "LH ACM Action Log";
                    Window: Dialog;
                begin
                    Window.Open('Updating operation statuses. Please wait...');
                    CurrPage.SetSelectionFilter(ActionLog);
                    ActionLog.SetFilter("Operation Id", '<>%1', '');
                    ActionLog.SetFilter(Status, '%1', ActionLog.Status::"In Progress");
                    if ActionLog.FindSet() then
                        repeat
                            ActionLog.PollOperation();
                        until ActionLog.Next() = 0;
                    Window.Close();
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                actionref(ViewRequestBody_Promoted; ViewRequestBody)
                {
                }
                actionref(ViewResponse_Promoted; ViewResponse)
                {
                }
                actionref(UpdateOperationStatus_Promoted; UpdateOperationStatus)
                {
                }
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        SetStyles();
    end;

    local procedure SetStyles()
    begin
        StatusStyle := '';
        ErrorStyle := '';

        case Rec.Status of
            Rec.Status::Completed:
                StatusStyle := 'Favorable';
            Rec.Status::Failed:
                StatusStyle := 'Unfavorable';
            Rec.Status::"In Progress":
                StatusStyle := 'Ambiguous';
        end;

        if Rec."Error Message" <> '' then
            ErrorStyle := 'Unfavorable';
    end;

    var
        ErrorStyle: Text;
        StatusStyle: Text;
}
