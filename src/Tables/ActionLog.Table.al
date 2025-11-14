table 70805 "LH ACM Action Log"
{
    Caption = 'Action Log';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            AutoIncrement = true;
            Editable = false;
        }
        field(2; "Tenant ID"; Text[50])
        {
            Editable = false;
            TableRelation = "LH ACM Customer Tenant"."Tenant ID";
        }
        field(3; "Environment Name"; Text[50])
        {
            Editable = false;
            TableRelation = "LH ACM Customer Environment"."Environment Name" where("Tenant ID" = field("Tenant ID"));
        }
        field(4; "Operation Record Type"; Option)
        {
            Editable = false;
            OptionMembers = Environment,App;
        }
        field(5; Operation; Enum "LH ACM Operation")
        {
            Editable = false;
        }
        field(6; Status; Enum "LH ACM Action Status")
        {
            trigger OnValidate()
            begin
                if Status = Status::Completed then
                    "Completed Date Time" := CurrentDateTime();
            end;
        }
        field(7; "App Id"; Text[50])
        {
            Editable = false;
        }
        field(10; "Request Body"; Blob)
        {
            Caption = 'Request Body';
        }
        field(11; Response; Blob)
        {
            Caption = 'Response';
        }
        field(12; Parameters; Blob)
        {
            Caption = 'Parameters';
        }
        field(13; "Error Message"; Text[300])
        {
            Caption = 'Error Message';
            Editable = false;
        }
        field(14; "Created Date Time"; DateTime)
        {
            Caption = 'Created Date Time';
            Editable = false;
        }
        field(15; "Completed Date Time"; DateTime)
        {
            Caption = 'Completed Date Time';
            Editable = false;
        }
        field(16; "Created By"; Code[50])
        {
            Caption = 'Created By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
        }
        field(17; "Operation Id"; Text[50])
        {
            Editable = false;
        }
        field(18; "App Name"; Text[50])
        {
            Editable = false;
        }
        field(19; "Operation Status"; Enum "LH ACM Operation Status")
        {
        }
        field(20; "Environment Type"; Text[20])
        {
            Editable = false;
        }
        field(21; Description; Text[250])
        {
            Editable = false;
        }
    }

    keys
    {
        key(Key1; "Entry No.")
        {
            Clustered = true;
        }
    }

    procedure SetParameter(ParameterName: Text; ParameterValue: Text)
    var
        Parameters: JsonObject;
        OutStream: OutStream;
    begin
        Parameters := GetParameters();
        if Parameters.Contains(ParameterName) then
            Parameters.Replace(ParameterName, ParameterValue)
        else
            Parameters.Add(ParameterName, ParameterValue);

        Clear(Rec.Parameters);
        Rec.Parameters.CreateOutStream(OutStream, TextEncoding::UTF8);
        Parameters.WriteTo(OutStream);
        Modify();
    end;

    procedure GetParameter(ParameterName: Text): Text
    var
        Parameters: JsonObject;
        ParameterToken: JsonToken;
    begin
        Parameters := GetParameters();
        if Parameters.Get(ParameterName, ParameterToken) then
            exit(ParameterToken.AsValue().AsText());
        exit('');
    end;

    local procedure GetParameters(): JsonObject
    var
        InStream: InStream;
        Parameters: JsonObject;
        ParametersText: Text;
    begin
        Rec.CalcFields(Parameters);
        if not Rec.Parameters.HasValue then
            exit(Parameters);

        Rec.Parameters.CreateInStream(InStream, TextEncoding::UTF8);
        InStream.Read(ParametersText);
        if ParametersText = '' then
            exit(Parameters);
        if not Parameters.ReadFrom(ParametersText) then
            exit(Parameters);
        exit(Parameters);
    end;

    procedure SetRequestBody(RequestBody: JsonObject)
    var
        OutStream: OutStream;
    begin
        Rec."Request Body".CreateOutStream(OutStream, TextEncoding::UTF8);
        RequestBody.WriteTo(OutStream);
    end;

    procedure GetRequestBody(): JsonObject
    var
        InStream: InStream;
        RequestBody: JsonObject;
        RequestBodyText: Text;
    begin
        if not Rec."Request Body".HasValue then
            exit(RequestBody);

        Rec.CalcFields("Request Body");
        Rec."Request Body".CreateInStream(InStream, TextEncoding::UTF8);
        InStream.ReadText(RequestBodyText);
        RequestBody.ReadFrom(RequestBodyText);
        exit(RequestBody);
    end;

    procedure SetResponse(Response: JsonObject)
    var
        OutStream: OutStream;
    begin
        Rec.Response.CreateOutStream(OutStream, TextEncoding::UTF8);
        Response.WriteTo(OutStream);
    end;

    procedure GetResponse(): JsonObject
    var
        InStream: InStream;
        Response: JsonObject;
        ResponseText: Text;
    begin
        if not Rec.Response.HasValue then
            exit(Response);

        Rec.CalcFields(Response);
        Rec.Response.CreateInStream(InStream, TextEncoding::UTF8);
        InStream.ReadText(ResponseText);
        Response.ReadFrom(ResponseText);
        exit(Response);
    end;

    procedure GetImplementation() Result: Interface "LH ACM Operation"
    begin
        Result := Operation;
    end;

    procedure PollOperation()
    begin
        Rec.GetImplementation().PollOperation(Rec);
    end;

    procedure SetDescription()
    begin
        Rec.Description := Rec.GetImplementation().GetDescription(Rec);
    end;
}