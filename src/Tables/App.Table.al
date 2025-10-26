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
        field(3; "Environment Type"; Text[20])
        {
        }
        field(2; "Environment Name"; Text[100])
        {
            TableRelation = "LH ACM Customer Environment"."Environment Name" where("Tenant ID" = field("Tenant ID"), "Environment Type" = field("Environment Type"));
        }
        field(4; "App ID"; Text[50])
        {
            trigger OnValidate()
            var
                EnvironmentApp: Record "LH ACM Environment App";
            begin
                EnvironmentApp.SetLoadFields("App Name", "App Publisher", "App Version");
                if EnvironmentApp.Get(Rec."Tenant ID", Rec."Environment Name", Rec."App ID") then begin
                    Rec."App Name" := EnvironmentApp."App Name";
                    Rec."App Publisher" := EnvironmentApp."App Publisher";
                    Rec."App Version" := EnvironmentApp."App Version";
                end else begin
                    Rec."App Name" := '';
                    Rec."App Publisher" := '';
                    Rec."App Version" := '';
                end;
            end;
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
            CalcFormula = lookup("LH ACM App Update"."App Version" where("Tenant ID" = field("Tenant ID"), "Environment Name" = field("Environment Name"), "App ID" = field("App ID")));
            Editable = false;
            FieldClass = FlowField;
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