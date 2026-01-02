enum 70802 "LH ACM Operation" implements "LH ACM Operation"
{
    Extensible = true;

    value(0; " ")
    {
        Caption = ' ';
        Implementation = "LH ACM Operation" = "LH ACM Default Operation";
    }
    value(1; "Upgrade Environment")
    {
        Caption = 'Upgrade Environment';
        Implementation = "LH ACM Operation" = "LH ACM Set Update Settings";
    }
    value(2; "Copy Environment")
    {
        Caption = 'Copy Environment';
        Implementation = "LH ACM Operation" = "LH ACM Copy Environment";
    }
    value(3; "Delete Environment")
    {
        Caption = 'Delete Environment';
        Implementation = "LH ACM Operation" = "LH ACM Delete Environment";
    }
    value(5; "Update App")
    {
        Caption = 'Update App';
        Implementation = "LH ACM Operation" = "LH ACM Update App Operation";
    }
    value(6; "Restore Environment")
    {
        Caption = 'Restore Environment';
        Implementation = "LH ACM Operation" = "LH ACM Restore Environment";
    }
    value(7; "Install App")
    {
        Caption = 'Install App';
        Implementation = "LH ACM Operation" = "LH ACM Install App Operation";
    }
    value(8; "Uninstall App")
    {
        Caption = 'Uninstall App';
        Implementation = "LH ACM Operation" = "LH ACM Uninstall App Operation";
    }
    value(9; "Cancel App Update")
    {
        Caption = 'Cancel App Update';
        Implementation = "LH ACM Operation" = "LH ACM Ccl. App Update Op.";
    }
    value(10; "Schedule Environment Update")
    {
        Caption = 'Schedule Environment Update';
        Implementation = "LH ACM Operation" = "LH ACM Schedule Env. Update";
    }
    value(11; "Set Update Settings")
    {
        Caption = 'Set Update Settings';
        Implementation = "LH ACM Operation" = "LH ACM Set Update Settings";
    }
    value(12; "Reschedule Upgrade")
    {
        Caption = 'Reschedule Upgrade Date';
        Implementation = "LH ACM Operation" = "LH ACM Reschedule Upg. Date";
    }
    value(13; "Recover Environment")
    {
        Caption = 'Recover Environment';
        Implementation = "LH ACM Operation" = "LH ACM Recover Environment";
    }
}