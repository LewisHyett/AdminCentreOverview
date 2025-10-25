table 70803 "LH ACM Environment App"
{
    Caption = 'Environment App';
    DataClassification = ToBeClassified;
    LookupPageId = "LH ACM Environment App";
    DrillDownPageId = "LH ACM Environment App";

    fields
    {
        field(1; "Tenant ID"; Text[50])
        {
            TableRelation = "LH ACM Customer Tenant"."Tenant ID";
        }
        field(2; "Environment Name"; Text[100])
        {

        }
        field(4; "App ID"; Text[50])
        {
        }
        field(5; "App Name"; Text[100])
        {
        }
        field(6; "App Publisher"; Text[100])
        {
        }
        field(7; "App Version"; Text[20])
        {
        }
        field(8; "App Type"; Text[50])
        {
        }
        field(9; "State"; Text[50])
        {
        }
    }

    keys
    {
        key(Key1; "Tenant ID", "Environment Name", "App ID")
        {
            Clustered = true;
        }
        key(Key2; "App Publisher", "App Name")
        {

        }
    }

}