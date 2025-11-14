codeunit 70807 "LH ACM Default Operation" implements "LH ACM Operation"
{
    procedure InitializeActionLog(TenantId: Text[50]; EnvironmentType: Text[20]; EnvironmentName: Text[50]; OperationType: Enum "LH ACM Operation"; AppId: Text[50]; var ActionLog: Record "LH ACM Action Log")
    begin
        ActionLog.Init();
        ActionLog."Tenant ID" := TenantId;
        ActionLog."Environment Name" := EnvironmentName;
        ActionLog.Operation := OperationType;
        ActionLog."Created Date Time" := CurrentDateTime;
        ActionLog."Created By" := UserId;
        ActionLog.Status := ActionLog.Status::Pending;
        if AppId <> '' then
            ActionLog.Validate("App Id", AppId);
        if EnvironmentType <> '' then
            ActionLog."Environment Type" := EnvironmentType;
        ActionLog.Insert(true);
    end;

    procedure SetOperationParameters(var ActionLog: Record "LH ACM Action Log")
    begin
        // Default implementation - no operation-specific parameters
    end;

    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject
    begin
    end;

    procedure Execute(var ActionLog: Record "LH ACM Action Log"): Boolean
    begin
    end;

    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean
    begin
    end;

    procedure PollOperation(var ActionLog: Record "LH ACM Action Log")
    begin
    end;

    procedure InitialiseOperation(Response: Text; var ActionLog: Record "LH ACM Action Log"; DefaultError: Text): Boolean
    var
        ResponseObj: JsonObject;
        CodeToken, MessageToken, OperationIdToken : JsonToken;
    begin
        if Response <> '' then
            if ResponseObj.ReadFrom(Response) then begin
                ActionLog.SetResponse(ResponseObj);

                // Check if this is a success response (contains "id") or error response (contains "code")
                if ResponseObj.Get('id', OperationIdToken) then begin
                    // Success response - store the operation ID
                    ActionLog."Operation Id" := OperationIdToken.AsValue().AsText();
                    ActionLog.Status := ActionLog.Status::"In Progress";
                    ActionLog.Modify();
                    exit(true);
                end else
                    if ResponseObj.Get('code', CodeToken) then begin
                        // Error response - extract error message
                        ActionLog.Status := ActionLog.Status::Failed;
                        if ResponseObj.Get('message', MessageToken) then
                            ActionLog."Error Message" := CopyStr(MessageToken.AsValue().AsText(), 1, MaxStrLen(ActionLog."Error Message"))
                        else
                            ActionLog."Error Message" := DefaultError;
                        ActionLog.Modify();
                        exit(false);
                    end;
            end;

        // No response or unable to parse
        ActionLog.Status := ActionLog.Status::Failed;
        ActionLog."Error Message" := 'No response received or unable to parse response';
        ActionLog.Modify();
        exit(false);
    end;

    procedure HandleSuccessUpdate(var ActionLog: Record "LH ACM Action Log"; Response: Text)
    begin
    end;

    procedure GetDescription(var ActionLog: Record "LH ACM Action Log"): Text[250]
    begin
        exit(Format(ActionLog.Operation));
    end;
}