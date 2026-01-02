codeunit 70815 "LH ACM Action Log Manager"
{
    var
        TenantAccessValidator: Codeunit "LH ACM Tenant Access Validator";

    procedure ExecuteActionLog(var ActionLog: Record "LH ACM Action Log"): Boolean
    var
        CustomerTenant: Record "LH ACM Customer Tenant";
        Operation: Interface "LH ACM Operation";
    begin
        Operation := GetOperation(ActionLog.Operation);

        CustomerTenant.Get(ActionLog."Tenant ID");
        if not TenantAccessValidator.ValidateTenantAccess(CustomerTenant) then begin
            ActionLog.Status := ActionLog.Status::Failed;
            ActionLog."Error Message" := 'API Access Denied for Tenant';
            ActionLog.Modify(true);
            exit(false);
        end;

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
        CclAppUpdateOp: Codeunit "LH ACM Ccl. App Update Op.";
        CopyEnvironment: Codeunit "LH ACM Copy Environment";
        DeleteEnvironment: Codeunit "LH ACM Delete Environment";
        InstallAppOp: Codeunit "LH ACM Install App Operation";
        RecoverEnvironment: Codeunit "LH ACM Recover Environment";
        SetUpdateDate: Codeunit "LH ACM Reschedule Upg. Date";
        RestoreEnvironment: Codeunit "LH ACM Restore Environment";
        ScheduleEnvironmentUpdate: Codeunit "LH ACM Schedule Env. Update";
        SetUpdateSettings: Codeunit "LH ACM Set Update Settings";
        UpgradeEnvironment: Codeunit "LH ACM Set Update Settings";
        UninstallAppOp: Codeunit "LH ACM Uninstall App Operation";
        UpgradeAppOp: Codeunit "LH ACM Update App Operation";
    begin
        case OperationType of
            OperationType::"Update App":
                exit(UpgradeAppOp);
            OperationType::"Install App":
                exit(InstallAppOp);
            OperationType::"Uninstall App":
                exit(UninstallAppOp);
            OperationType::"Cancel App Update":
                exit(CclAppUpdateOp);
            OperationType::"Copy Environment":
                exit(CopyEnvironment);
            OperationType::"Restore Environment":
                exit(RestoreEnvironment);
            OperationType::"Recover Environment":
                exit(RecoverEnvironment);
            OperationType::"Upgrade Environment":
                exit(UpgradeEnvironment);
            OperationType::"Delete Environment":
                exit(DeleteEnvironment);
            OperationType::"Set Update Settings":
                exit(SetUpdateSettings);
            OperationType::"Schedule Environment Update":
                exit(ScheduleEnvironmentUpdate);
            OperationType::"Reschedule Upgrade":
                exit(SetUpdateDate);
            else
                Error('Operation type %1 is not implemented', OperationType);
        end;
    end;
}
