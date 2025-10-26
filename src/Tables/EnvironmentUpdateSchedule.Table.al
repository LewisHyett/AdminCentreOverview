table 70806 "LH ACM Env. Update Schedule"
{
    Caption = 'Environment Update Schedule';
    DataClassification = ToBeClassified;
    DrillDownPageId = "LH ACM Environment Schedule";
    LookupPageId = "LH ACM Environment Schedule";

    fields
    {
        field(1; "Tenant Id"; Text[50])
        {
        }
        field(2; "Environment Name"; Text[50])
        {
        }
        field(3; "Target Version"; Text[20])
        {
        }
        field(4; Selected; Boolean)
        {
        }
        field(5; Available; Boolean)
        {
        }
        field(6; "Latest Selectable DateTime"; DateTime)
        {
        }
        field(7; "Scheduled Update DateTime"; DateTime)
        {
        }
        field(8; "Ignore Update Window"; Boolean)
        {
        }
        field(9; "Rollout Status"; Text[20])
        {
        }
        field(10; "Expected Availability"; Date)
        {
        }
        field(11; "Target Version Type"; Text[20])
        {
        }
    }

    keys
    {
        key(Key1; "Tenant Id", "Environment Name", "Target Version")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Environment Name", "Target Version", "Scheduled Update DateTime", "Expected Availability", "Rollout Status")
        {
        }
    }
}