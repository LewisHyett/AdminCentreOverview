table 70802 "LH ACM Partner Setup"
{
    DataClassification = EndUserIdentifiableInformation;
    Caption = 'Partner Setup';

    fields
    {
        field(1; Code; Code[10])
        {
            DataClassification = ToBeClassified;
        }

        field(2; "Client Id"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(3; "Client Secret"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
    }

    keys
    {
        key(Key1; Code)
        {
            Clustered = true;
        }
    }

    procedure GetRecordOnce()
    begin
        if IsNullGuid(Rec.SystemId) then
            Rec.Get();
    end;
}