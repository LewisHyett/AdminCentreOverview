table 70807 "LH ACM App Update"
{
    Caption = 'App Update';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Tenant ID"; Text[50])
        {
            TableRelation = "LH ACM Customer Tenant"."Tenant ID";
        }
        field(2; "Environment Name"; Text[100])
        {
            TableRelation = "LH ACM Customer Environment"."Environment Name" where("Tenant ID" = field("Tenant ID"));
        }
        field(3; "App ID"; Text[50])
        {
        }
        field(4; "App Name"; Text[100])
        {
        }
        field(5; "App Version"; Text[20])
        {
        }
        field(6; "App Publisher"; Text[20])
        {
        }
    }

    keys
    {
        key(Key1; "Tenant ID", "Environment Name", "App ID")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;

    trigger OnInsert()
    begin

    end;

    trigger OnModify()
    begin

    end;

    trigger OnDelete()
    begin

    end;

    trigger OnRename()
    begin

    end;

}