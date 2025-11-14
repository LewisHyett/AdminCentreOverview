table 70801 "LH ACM Customer Environment"
{
    Caption = 'Customer Environment';
    DataClassification = ToBeClassified;
    DrillDownPageId = "LH ACM Customer Environments";
    LookupPageId = "LH ACM Customer Environments";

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
        field(4; Name; Text[100])
        {
        }
        field(5; "Country Code"; Code[10])
        {
        }
        field(6; "Ring Name"; Text[50])
        {
        }
        field(7; Version; Text[20])
        {
        }
        field(8; "Grace Period Start Date"; DateTime)
        {
            ToolTip = 'The date on which the grace period for the current major version of the environment starts';
        }
        field(9; "Enforced Update Start Date"; DateTime)
        {
            ToolTip = 'The date on which the enforced update period for the current major version of the environment starts';
        }
        field(10; Status; Text[30])
        {
        }
        field(11; "App Source Update Cadence"; Text[50])
        {
        }
        field(12; Location; Text[30])
        {
        }
        field(13; "Geo Name"; Text[30])
        {
        }
        field(14; "Used Size (GB)"; Decimal)
        {
            ToolTip = 'Size of the environment in gigabytes.';
        }
        field(15; "Preferred Start Time"; Time)
        {
            ToolTip = 'Start of an environment''s update window';
        }
        field(16; "Preferred End Time"; Time)
        {
            ToolTip = 'End of an environment''s update window';
        }
        field(17; "Time Zone Id"; Text[50])
        {
            ToolTip = 'Windows time zone identifier';
        }
        field(18; "Available Update Version"; Text[20])
        {
            CalcFormula = max("LH ACM Env. Update Schedule"."Target Version" where("Tenant Id" = field("Tenant ID"), "Environment Name" = field("Environment Name"), Available = const(true), "Target Version Type" = const('ga')));
            Editable = false;
            FieldClass = FlowField;
        }
        field(19; "Upgrade Date"; Date)
        {
            ToolTip = 'The date when the environment is scheduled to update.';
        }
        field(20; "Current Upgrade Version"; Text[20])
        {
            ToolTip = 'The version to which the environment is currently set to upgrade to.';
        }
        field(21; "Operation In Progress"; Boolean)
        {
            CalcFormula = exist("LH ACM Action Log" where(
                "Tenant ID" = field("Tenant ID"),
                "Environment Type" = field("Environment Type"),
                "Environment Name" = field("Environment Name"),
                "Operation Status" = filter(Scheduled | Running)));
            Editable = false;
            FieldClass = FlowField;
        }
        field(100; Apps; Integer)
        {
            CalcFormula = count("LH ACM Environment App" where("Tenant ID" = field("Tenant ID"), "Environment Name" = field("Environment Name")));
            Editable = false;
            FieldClass = FlowField;
        }
        field(101; Domain; Text[50])
        {
            CalcFormula = lookup("LH ACM Customer Tenant".Domain where("Tenant ID" = field("Tenant ID")));
            Editable = false;
            FieldClass = FlowField;
        }
        field(102; "Customer Name"; Text[100])
        {
            CalcFormula = lookup("LH ACM Customer Tenant"."Customer Name" where("Tenant ID" = field("Tenant ID")));
            Editable = false;
            FieldClass = FlowField;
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
        EnvUpdateSchedule: Record "LH ACM Env. Update Schedule";
        EnvApps: Record "LH ACM Environment App";
    begin
        EnvApps.SetRange("Tenant ID", Rec."Tenant ID");
        EnvApps.SetRange("Environment Name", Rec."Environment Name");
        EnvApps.DeleteAll(true);

        EnvUpdateSchedule.SetRange("Tenant Id", Rec."Tenant ID");
        EnvUpdateSchedule.SetRange("Environment Name", Rec."Environment Name");
        EnvUpdateSchedule.DeleteAll(true);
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

    procedure OpenEnvironment()
    begin
        Hyperlink('https://businesscentral.dynamics.com/' + "Tenant ID" + '/' + "Environment Name");
    end;

    procedure GetUsedStorageForEnvironment()
    var
        AdminGetUsedStorage: Codeunit "LH ACM Admin Get Used Storage";
    begin
        AdminGetUsedStorage.GetUsedStorageForEnvironment(Rec);
    end;
}