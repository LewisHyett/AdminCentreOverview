table 70801 "LH ACM Customer Environment"
{
    Caption = 'Customer Environment';
    DataClassification = ToBeClassified;
    LookupPageId = "LH ACM Customer Environments";
    DrillDownPageId = "LH ACM Customer Environments";

    fields
    {
        field(1; "Tenant ID"; Text[50])
        {
            TableRelation = "LH ACM Customer Tenant"."Tenant ID";
        }
        field(2; "Environment Type"; Text[30])
        {
        }
        field(3; "Environment Name"; Text[50])
        {
        }
        field(4; "Name"; Text[100])
        {
        }
        field(5; "Country Code"; Code[10])
        {
        }
        field(6; "Ring Name"; Text[50])
        {
        }
        field(7; "Version"; Text[20])
        {
            DataClassification = ToBeClassified;
        }
        field(8; "Grace Period Start Date"; DateTime)
        {
            ToolTip = 'The date on which the grace period for the current major version of the environment starts';
        }
        field(9; "Enforced Update Start Date"; DateTime)
        {
            ToolTip = 'The date on which the enforced update period for the current major version of the environment starts';
        }
        field(10; Status; Text[50])
        {
        }
        field(11; "App Source Update Cadence"; Text[50])
        {
        }
        field(12; "Location"; Text[30])
        {
        }
        field(13; "Geo Name"; Text[30])
        {
        }
        field(14; "Used Size (GB)"; Decimal)
        {
            ToolTip = 'Size of the environment in gigabytes.';
        }
        field(15; "Preferred Start Time"; DateTime)
        {
            ToolTip = 'Start of an environment''s update window';
        }
        field(16; "Preferred End Time"; DateTime)
        {
            ToolTip = 'End of an environment''s update window';
        }
        field(17; "Time Zone Id"; Text[50])
        {
            ToolTip = 'Windows time zone identifier';
        }
        field(100; "Apps"; Integer)
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Count("LH ACM Environment App" where("Tenant ID" = field("Tenant ID"), "Environment Name" = field("Environment Name")));
        }
        field(101; "Domain"; Text[50])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Lookup("LH ACM Customer Tenant".Domain where("Tenant ID" = field("Tenant ID")));
        }
        field(102; "Customer Name"; Text[100])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Lookup("LH ACM Customer Tenant"."Customer Name" where("Tenant ID" = field("Tenant ID")));
        }
    }

    keys
    {
        key(Key1; "Tenant ID", "Environment Type", "Environment Name")
        {
            Clustered = true;
        }
        key(Key2; "Tenant ID")
        {
        }
    }

    trigger OnDelete()
    var
        EnvApps: Record "LH ACM Environment App";
    begin
        EnvApps.SetRange("Tenant ID", Rec."Tenant ID");
        EnvApps.SetRange("Environment Name", Rec."Environment Name");
        EnvApps.DeleteAll(true);
    end;

    procedure GetInstalledApps()
    var
        GetInstalledApps: Codeunit "LH ACM Apps";
    begin
        GetInstalledApps.GetInstalledApps(Rec);
    end;

    procedure IsActiveState(): Boolean
    begin
        exit(Rec.Status = 'Active');
    end;
}