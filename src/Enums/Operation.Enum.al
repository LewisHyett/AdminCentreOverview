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
        Implementation = "LH ACM Operation" = "LH ACM Upgrade Environment";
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
    value(4; "Reschedule Update")
    {
        Caption = 'Reschedule Update';
        Implementation = "LH ACM Operation" = "LH ACM Reschedule Update";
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
}