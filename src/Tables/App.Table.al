table 70803 "LH ACM Environment App"
{
    Caption = 'Environment App';
    DataClassification = ToBeClassified;
    DrillDownPageId = "LH ACM Environment App";
    LookupPageId = "LH ACM Environment App";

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
        field(9; State; Text[50])
        {
        }
        field(10; "Available Update Version"; Text[20])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Lookup("LH ACM App Update"."App Version" where("Tenant ID" = field("Tenant ID"), "Environment Name" = field("Environment Name"), "App ID" = field("App ID")));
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

    trigger OnDelete()
    var
        AppUpdate: Record "LH ACM App Update";
    begin
        AppUpdate.SetRange("Tenant ID", Rec."Tenant ID");
        AppUpdate.SetRange("Environment Name", Rec."Environment Name");
        AppUpdate.SetRange("App ID", Rec."App ID");
        AppUpdate.DeleteAll();
    end;
}