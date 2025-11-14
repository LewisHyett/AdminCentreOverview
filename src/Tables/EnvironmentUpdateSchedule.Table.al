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
        field(2; "Environment Type"; Text[30])
        {
        }
        field(3; "Environment Name"; Text[50])
        {
            TableRelation = "LH ACM Customer Environment"."Environment Name" where("Tenant ID" = field("Tenant Id"), "Environment Type" = field("Environment Type"));
        }
        field(4; "Target Version"; Text[20])
        {
        }
        field(5; Selected; Boolean)
        {
        }
        field(6; Available; Boolean)
        {
        }
        field(7; "Latest Selectable DateTime"; DateTime)
        {
        }
        field(8; "Scheduled Update DateTime"; DateTime)
        {
        }
        field(9; "Ignore Update Window"; Boolean)
        {
        }
        field(10; "Rollout Status"; Text[20])
        {
        }
        field(11; "Expected Availability"; Date)
        {
        }
        field(12; "Target Version Type"; Text[20])
        {
        }
    }

    keys
    {
        key(Key1; "Tenant Id", "Environment Type", "Environment Name", "Target Version", "Target Version Type")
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