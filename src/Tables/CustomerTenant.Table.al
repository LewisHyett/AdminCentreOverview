table 70800 "LH ACM Customer Tenant"
{
    Caption = 'Customer Tenant';
    DataClassification = CustomerContent;
    LookupPageId = "LH ACM Customer Tenants";
    DrillDownPageId = "LH ACM Customer Tenant Card";

    fields
    {
        field(1; "Tenant ID"; Text[50])
        {
        }
        field(2; "Customer No."; Code[20])
        {
            TableRelation = "Customer";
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

        field(4; "Domain"; Text[50])
        {
        }
        field(5; "Environments"; Integer)
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Count("LH ACM Customer Environment" where("Tenant ID" = field("Tenant ID")));
        }
        field(6; "Used Capacity (GB)"; Decimal)
        {
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = Sum("LH ACM Customer Environment"."Used Size (GB)" where("Tenant ID" = field("Tenant ID")));
            ToolTip = 'Total used storage capacity across all environments for this tenant in gigabytes.';
            DecimalPlaces = 0 : 2;
        }
        field(7; "Total Capacity Allowed (GB)"; Decimal)
        {
            Editable = false;
            DecimalPlaces = 0 : 2;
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
    var
        SessionId: Integer;
        Notification: Notification;
    begin
        if GuiAllowed then begin
            Notification.Message('Retrieving storage data in the background...');
            Notification.Scope := NotificationScope::LocalScope;
            Notification.Send();
            StartSession(SessionId, Codeunit::"LH ACM Admin Get Used Storage", CompanyName(), Rec);
        end else
            Codeunit.Run(Codeunit::"LH ACM Admin Get Used Storage", Rec);
    end;

}