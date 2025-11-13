table 70804 "LH ACM Admin Centre Overview"
{
    Caption = 'Admin Centre Overview';
    DataClassification = ToBeClassified;
    TableType = Temporary;

    fields
    {
        field(1; "Tenant ID"; Text[50])
        {
        }
        field(2; "Line Type"; Enum "LH ACM Admin Overview LineType")
        {
        }
        field(3; Id; Integer)
        {
            AutoIncrement = true;
        }
        field(4; Indentation; Integer)
        {
        }
        field(5; "Environment Type"; Text[30])
        {
        }
        field(6; "Environment Name"; Text[50])
        {
        }
        field(7; "App ID"; Text[50])
        {
        }
        field(8; "App Name"; Text[100])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Lookup("LH ACM Environment App"."App Name" where("Tenant ID" = field("Tenant ID"), "Environment Name" = field("Environment Name"), "App ID" = field("App ID")));
        }
        field(9; "App Publisher"; Text[100])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Lookup("LH ACM Environment App"."App Publisher" where("Tenant ID" = field("Tenant ID"), "Environment Name" = field("Environment Name"), "App ID" = field("App ID")));
        }
        field(10; "App Version"; Text[20])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Lookup("LH ACM Environment App"."App Version" where("Tenant ID" = field("Tenant ID"), "Environment Name" = field("Environment Name"), "App ID" = field("App ID")));
        }
        field(11; "Customer Name"; Text[100])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Lookup("LH ACM Customer Tenant"."Customer Name" where("Tenant ID" = field("Tenant ID")));
        }
        field(12; Status; Text[30])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Lookup("LH ACM Customer Environment".Status where("Tenant ID" = field("Tenant ID"), "Environment Name" = field("Environment Name")));
        }
        field(13; "Environment Version"; Text[20])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Lookup("LH ACM Customer Environment".Version where("Tenant ID" = field("Tenant ID"), "Environment Type" = field("Environment Type"), "Environment Name" = field("Environment Name")));
        }
        field(14; "App Update Version"; Text[30])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("LH ACM App Update"."App Version" where("Tenant ID" = field("Tenant ID"), "Environment Type" = field("Environment Type"), "Environment Name" = field("Environment Name"), "App ID" = field("App ID")));
        }
        field(15; "Latest Version Available"; Text[20])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = max("LH ACM Env. Update Schedule"."Target Version" where("Tenant Id" = field("Tenant ID"), "Environment Type" = field("Environment Type"), "Environment Name" = field("Environment Name"), Available = const(true)));
        }
        field(16; "Environment Update Start"; Date)
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("LH ACM Customer Environment"."Upgrade Date" where("Tenant ID" = field("Tenant ID"), "Environment Type" = field("Environment Type"), "Environment Name" = field("Environment Name")));
        }
        field(17; "Environment Upgrade Version"; Text[20])
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("LH ACM Customer Environment"."Current Upgrade Version" where("Tenant ID" = field("Tenant ID"), "Environment Type" = field("Environment Type"), "Environment Name" = field("Environment Name")));
        }
        field(18; "Operation In Progress"; Boolean)
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = exist("LH ACM Action Log" where(
                "Tenant ID" = field("Tenant ID"),
                "Environment Type" = field("Environment Type"),
                "Environment Name" = field("Environment Name"),
                "Operation Status" = filter(Scheduled | Running)));
        }
    }

    keys
    {
        key(Key1; "Tenant ID", "Line Type", Id)
        {
            Clustered = true;
        }
        key(Key2; "Tenant ID", Id)
        {
            Clustered = false;
        }
    }
}