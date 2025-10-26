codeunit 70808 "LH ACM Upgrade Environment" implements "LH ACM Operation"
{
    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    begin
    end;

    procedure Execute(var ActionLog: Record "LH ACM Action Log"): Boolean
    begin
    end;

    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean
    begin
        exit(true);
    end;

    procedure PollOperation(var ActionLog: Record "LH ACM Action Log")
    begin
    end;
}
