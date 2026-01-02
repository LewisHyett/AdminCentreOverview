codeunit 70817 "LH ACM Page Actions"
{
    var
        ExecuteOperation: Report "LH ACM Execute Operation";

    procedure CopyEnvironments(var CustomerEnvironment: Record "LH ACM Customer Environment")
    begin
        Initialise();
        CustomerEnvironment.SetRange(Status, 'Active');
        ExecuteOperation.SetTableView(CustomerEnvironment);
        ExecuteOperation.SetOperationType("LH ACM Operation"::"Copy Environment");
        ExecuteOperation.RunModal();
    end;

    procedure DeleteEnvironments(var CustomerEnvironment: Record "LH ACM Customer Environment")
    begin
        Initialise();
        CustomerEnvironment.SetRange(Status, 'Active');
        CustomerEnvironment.SetFilter("Environment Type", '<>%1', 'Production');
        ExecuteOperation.SetTableView(CustomerEnvironment);
        ExecuteOperation.SetOperationType("LH ACM Operation"::"Delete Environment");
        ExecuteOperation.RunModal();
    end;

    procedure RestoreEnvironments(var CustomerEnvironment: Record "LH ACM Customer Environment")
    begin
        Initialise();
        CustomerEnvironment.SetRange(Status, 'Active');
        ExecuteOperation.SetTableView(CustomerEnvironment);
        ExecuteOperation.SetOperationType("LH ACM Operation"::"Restore Environment");
        ExecuteOperation.RunModal();
    end;

    procedure RecoverEnvironments(var CustomerEnvironment: Record "LH ACM Customer Environment")
    begin
        Initialise();
        CustomerEnvironment.SetRange(Status, 'SoftDeleted');
        ExecuteOperation.SetTableView(CustomerEnvironment);
        ExecuteOperation.SetOperationType("LH ACM Operation"::"Recover Environment");
        ExecuteOperation.RunModal();
    end;

    procedure SetUpdateSettings(var CustomerEnvironment: Record "LH ACM Customer Environment")
    begin
        Initialise();
        CustomerEnvironment.SetRange(Status, 'Active');
        ExecuteOperation.SetTableView(CustomerEnvironment);
        ExecuteOperation.SetOperationType("LH ACM Operation"::"Set Update Settings");
        ExecuteOperation.RunModal();
    end;

    procedure SetTargetVersionDate(var CustomerEnvironment: Record "LH ACM Customer Environment")
    begin
        Initialise();
        CustomerEnvironment.SetRange(Status, 'Active');
        ExecuteOperation.SetTableView(CustomerEnvironment);
        ExecuteOperation.SetOperationType("LH ACM Operation"::"Schedule Environment Update");
        ExecuteOperation.RunModal();
    end;

    procedure RescheduleUpgradeDate(var CustomerEnvironment: Record "LH ACM Customer Environment")
    begin
        Initialise();
        CustomerEnvironment.SetRange(Status, 'Active');
        CustomerEnvironment.SetFilter("Upgrade Date", '<>%1', 0D);
        ExecuteOperation.SetTableView(CustomerEnvironment);
        ExecuteOperation.SetOperationType("LH ACM Operation"::"Reschedule Upgrade");
        ExecuteOperation.RunModal();
    end;

    procedure UpdateApps(var EnvironmentApp: Record "LH ACM Environment App")
    begin
        Initialise();
        ExecuteOperation.SetTableView(EnvironmentApp);
        ExecuteOperation.SetOperationType("LH ACM Operation"::"Update App");
        ExecuteOperation.RunModal();
    end;

    procedure UninstallApps(var EnvironmentApp: Record "LH ACM Environment App")
    begin
        Initialise();
        ExecuteOperation.SetTableView(EnvironmentApp);
        ExecuteOperation.SetOperationType("LH ACM Operation"::"Uninstall App");
        ExecuteOperation.RunModal();
    end;

    procedure CancelAppUpdate(var EnvironmentApp: Record "LH ACM Environment App")
    begin
        Initialise();
        ExecuteOperation.SetTableView(EnvironmentApp);
        ExecuteOperation.SetOperationType("LH ACM Operation"::"Cancel App Update");
        ExecuteOperation.RunModal();
    end;

    local procedure Initialise()
    begin
        Clear(ExecuteOperation);
    end;
}