table 70805 "LH ACM Action Log"
{
    Caption = 'Action Log';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            AutoIncrement = true;
        }
        field(2; "Tenant ID"; Text[50])
        {
            TableRelation = "LH ACM Customer Tenant"."Tenant ID";
        }
        field(3; "Environment Name"; Text[50])
        {
            TableRelation = "LH ACM Customer Environment"."Environment Name" where("Tenant ID" = field("Tenant ID"));
        }
        field(4; "Operation Record Type"; Option)
        {
            OptionMembers = Environment,App;
        }
        field(5; Operation; Enum "LH ACM Operation")
        {
        }
        field(6; Status; Enum "LH ACM Action Status")
        {
        }
        field(7; "App Id"; Text[50])
        {
        }
    }

    keys
    {
        key(Key1; "Entry No.")
        {
            Clustered = true;
        }
    }
}