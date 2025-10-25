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
        }
        field(9; "App Publisher"; Text[100])
        {
        }
        field(10; "App Version"; Text[20])
        {
        }
        field(11; "Customer Name"; Text[100])
        {
        }
        field(12; Status; Text[30])
        {
        }
        field(13; "Environment Version"; Text[20])
        {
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