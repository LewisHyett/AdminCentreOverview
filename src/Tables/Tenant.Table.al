table 70800 "LH ACM Customer Tenant"
{
    Caption = 'Customer Tenant';
    DataClassification = CustomerContent;
    DrillDownPageId = "LH ACM Customer Tenant Card";
    LookupPageId = "LH ACM Customer Tenants";

    fields
    {
        field(1; "Tenant ID"; Text[50])
        {
        }
        field(2; "Customer No."; Code[20])
        {
            TableRelation = Customer;
            trigger OnValidate()
            var
                Customer: Record Customer;
            begin
                if Customer.Get(Rec."Customer No.") then
                    Rec."Customer Name" := Customer.Name;
            end;
        }
        field(3; "Customer Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(4; Domain; Text[50])
        {
        }
        field(5; Environments; Integer)
        {
            CalcFormula = count("LH ACM Customer Environment" where("Tenant ID" = field("Tenant ID")));
            Editable = false;
            FieldClass = FlowField;
        }
        field(6; "Used Capacity (GB)"; Decimal)
        {
            CalcFormula = sum("LH ACM Customer Environment"."Used Size (GB)" where("Tenant ID" = field("Tenant ID")));
            DecimalPlaces = 0 : 2;
            Editable = false;
            FieldClass = FlowField;
            ToolTip = 'Total used storage capacity across all environments for this tenant in gigabytes.';
        }
        field(7; "Total Capacity Allowed (GB)"; Decimal)
        {
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(8; "Production Environment Quota"; Integer)
        {
        }
        field(9; "Sandbox Environment Quota"; Integer)
        {
        }
        field(10; "Default (Storage GB)"; Decimal)
        {
        }
        field(11; "User License (Storage GB)"; Decimal)
        {
        }
        field(12; "Additional (Storage GB)"; Decimal)
        {
        }
        field(13; "Is Over Capacity"; Boolean)
        {
            ToolTip = 'Indicates whether the used storage capacity exceeds the total capacity allowed for this tenant.';
        }
        field(14; "API Access Status"; Enum "LH ACM API Access Status")
        {
            Caption = 'API Access Status';
        }
        field(15; "Next API Access Check"; DateTime)
        {
            Caption = 'Next API Access Check';
        }
        field(16; "Access Token"; Blob)
        {
            Caption = 'Access Token';
            DataClassification = EndUserPseudonymousIdentifiers;
        }
        field(17; "Token Expiry"; DateTime)
        {
            Caption = 'Token Expiry';
        }
    }

    keys
    {
        key(Key1; "Tenant ID")
        {
            Clustered = true;
        }
    }

    procedure GetTentantData()
    var
        AdminTenant: Codeunit "LH ACM Admin Tenant";
    begin
        AdminTenant.GetTenantData(Rec);
    end;

    procedure GetUsedStorageForEnvironments()
    begin
        if GuiAllowed then begin
            if TaskScheduler.CanCreateTask() then
                TaskScheduler.CreateTask(
                    Codeunit::"LH ACM Admin Get Used Storage",
                    0,
                    true,
                    CompanyName,
                    CurrentDateTime(),
                    Rec.RecordId)
            else
                Codeunit.Run(Codeunit::"LH ACM Admin Get Used Storage", Rec);
        end else
            Codeunit.Run(Codeunit::"LH ACM Admin Get Used Storage", Rec);
    end;

    procedure OpenAdminCentre()
    begin
        Hyperlink('https://businesscentral.dynamics.com/' + "Tenant ID" + '/admin');
    end;

    procedure SetIsOverCapacity()
    begin
        CalcFields("Used Capacity (GB)");
        "Is Over Capacity" := "Used Capacity (GB)" > "Total Capacity Allowed (GB)";
    end;

    procedure GetAccessToken(): Text
    var
        GetAccessTokenCU: Codeunit "LH ACM Get Accesss Token";
    begin
        exit(GetAccessTokenCU.GetAccessToken(Rec."Tenant ID"));
    end;

    procedure RefreshAccessToken(): Text
    var
        GetAccessTokenCU: Codeunit "LH ACM Get Accesss Token";
    begin
        exit(GetAccessTokenCU.RefreshToken(Rec));
    end;

    procedure ClearAccessToken()
    var
        GetAccessTokenCU: Codeunit "LH ACM Get Accesss Token";
    begin
        GetAccessTokenCU.ClearToken(Rec);
    end;

    procedure GetTokenInfo(): Text
    var
        GetAccessTokenCU: Codeunit "LH ACM Get Accesss Token";
    begin
        exit(GetAccessTokenCU.GetTokenInfo(Rec));
    end;
}