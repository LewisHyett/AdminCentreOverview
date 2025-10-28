table 70807 "LH ACM App Update"
{
    Caption = 'App Update';
    DataClassification = ToBeClassified;
    LookupPageId = "LH ACM App Updates";
    DrillDownPageId = "LH ACM App Updates";

    fields
    {
        field(1; "Tenant ID"; Text[50])
        {
            TableRelation = "LH ACM Customer Tenant"."Tenant ID";
        }
        field(2; "Environment Type"; Text[20])
        {
        }
        field(3; "Environment Name"; Text[100])
        {
            TableRelation = "LH ACM Customer Environment"."Environment Name" where("Tenant ID" = field("Tenant ID"), "Environment Type" = field("Environment Type"));
        }
        field(4; "App ID"; Text[50])
        {
        }
        field(5; "App Name"; Text[100])
        {
        }
        field(6; "App Version"; Text[20])
        {
        }
        field(7; "App Publisher"; Text[20])
        {
        }
    }

    keys
    {
        key(Key1; "Tenant ID", "Environment Type", "Environment Name", "App ID")
        {
            Clustered = true;
        }
    }
}