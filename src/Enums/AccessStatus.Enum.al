enum 70805 "LH ACM API Access Status"
{
    Extensible = true;

    value(0; Unknown)
    {
        Caption = 'Unknown';
    }
    value(1; Accessible)
    {
        Caption = 'Accessible';
    }
    value(2; "Access Denied")
    {
        Caption = 'Access Denied';
    }
    value(3; Error)
    {
        Caption = 'Error';
    }
}