codeunit 70815 "LH ACM Action Log Manager"
{
    procedure ExecuteActionLog(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        Operation: Interface "LH ACM Operation";
    begin
        Operation := GetOperation(ActionLog.Operation);

        if not Operation.Validate(ActionLog) then
            exit(false);

        exit(Operation.Execute(ActionLog));
    end;

    procedure ExecutePendingActions()
    var
        ActionLog: Record "LH ACM Action Log";
    begin
        ActionLog.SetRange(Status, ActionLog.Status::Pending);
        if ActionLog.FindSet() then
            repeat
                ExecuteActionLog(ActionLog);
                Commit();
            until ActionLog.Next() = 0;
    end;

    local procedure GetOperation(OperationType: Enum "LH ACM Operation"): Interface "LH ACM Operation"
    var
        CopyEnvironment: Codeunit "LH ACM Copy Environment";
        InstallAppOp: Codeunit "LH ACM Install App Operation";
        UninstallAppOp: Codeunit "LH ACM Uninstall App Operation";
        UpgradeAppOp: Codeunit "LH ACM Update App Operation";
        RestoreEnvironment: Codeunit "LH ACM Restore Environment";
        UpgradeEnvironment: Codeunit "LH ACM Upgrade Environment";
        DeleteEnvironment: Codeunit "LH ACM Delete Environment";
    begin
        case OperationType of
            OperationType::"Update App":
                exit(UpgradeAppOp);
            OperationType::"Install App":
                exit(InstallAppOp);
            OperationType::"Uninstall App":
                exit(UninstallAppOp);
            OperationType::"Copy Environment":
                exit(CopyEnvironment);
            OperationType::"Restore Environment":
                exit(RestoreEnvironment);
            OperationType::"Upgrade Environment":
                exit(UpgradeEnvironment);
            OperationType::"Delete Environment":
                exit(DeleteEnvironment);

            else
                Error('Operation type %1 is not implemented', OperationType);
        end;
    end;
}
