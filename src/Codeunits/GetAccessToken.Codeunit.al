codeunit 70819 "LH ACM Get Accesss Token"
{
    var
        PartnerSetup: Record "LH ACM Partner Setup";

    procedure GetAccessToken(TenantId: Text[50]): Text
    var
        CustomerTenant: Record "LH ACM Customer Tenant";
    begin
        if not CustomerTenant.Get(TenantId) then
            exit('');

        // Return cached token if still valid
        if IsTokenValid(CustomerTenant) then
            exit(ReadTokenFromBlob(CustomerTenant));

        // Acquire new token and cache it
        exit(AcquireAndStoreToken(CustomerTenant));
    end;

    local procedure IsTokenValid(CustomerTenant: Record "LH ACM Customer Tenant"): Boolean
    var
        BufferMinutes: Integer;
    begin
        BufferMinutes := 5; // Refresh token 5 minutes before expiry

        if CustomerTenant."Token Expiry" = 0DT then
            exit(false);

        if not CustomerTenant."Access Token".HasValue then
            exit(false);

        // Check if token expires in more than buffer time
        exit(CustomerTenant."Token Expiry" > (CurrentDateTime + (BufferMinutes * 60 * 1000)));
    end;

    local procedure AcquireAndStoreToken(var CustomerTenant: Record "LH ACM Customer Tenant"): Text
    var
        AdminCentreAPI: Codeunit "LH ACM Admin Centre API";
        TypeHelper: Codeunit "Type Helper";
        Client: HttpClient;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        RequestMessage: HttpRequestMessage;
        ResponseMessage: HttpResponseMessage;
        ExpiresIn: Integer;
        ResponseJson: JsonObject;
        JsonToken: JsonToken;
        BodyTextLbl: Label 'client_id=%1&grant_type=client_credentials&client_secret=%2&scope=%3';
        AccessToken: Text;
        RequestBody: Text;
        ResponseText: Text;
        TokenUrl: Text;
    begin
        PartnerSetup.GetRecordOnce();

        TokenUrl := StrSubstNo('https://login.microsoftonline.com/%1/oauth2/v2.0/token', CustomerTenant."Tenant ID");

        // Build OAuth request body
        RequestBody := StrSubstNo(
            BodyTextLbl,
            TypeHelper.UrlEncode(PartnerSetup."Client Id"),
            TypeHelper.UrlEncode(PartnerSetup."Client Secret"),
            AdminCentreAPI.GetScope());

        Content.WriteFrom(RequestBody);
        Content.GetHeaders(ContentHeaders);
        ContentHeaders.Clear();
        ContentHeaders.Add('Content-Type', 'application/x-www-form-urlencoded');

        RequestMessage.Method := 'POST';
        RequestMessage.SetRequestUri(TokenUrl);
        RequestMessage.Content := Content;

        // Send token request
        if not Client.Send(RequestMessage, ResponseMessage) then
            exit('');

        ResponseMessage.Content.ReadAs(ResponseText);

        if not ResponseMessage.IsSuccessStatusCode() then
            exit('');

        // Parse response
        if not ResponseJson.ReadFrom(ResponseText) then
            exit('');

        AccessToken := ResponseJson.GetText('access_token', false);
        if AccessToken = '' then
            exit('');

        // Get expiry time (defaults to 3600 seconds if not specified)
        ExpiresIn := 3600;
        if ResponseJson.Get('expires_in', JsonToken) then
            ExpiresIn := JsonToken.AsValue().AsInteger();

        // Store token in blob field
        WriteTokenToBlob(CustomerTenant, AccessToken);

        // Calculate and store expiry time
        CustomerTenant."Token Expiry" := CurrentDateTime + (ExpiresIn * 1000);
        CustomerTenant.Modify(false);

        exit(AccessToken);
    end;

    local procedure WriteTokenToBlob(var CustomerTenant: Record "LH ACM Customer Tenant"; AccessToken: Text)
    var
        OutStream: OutStream;
    begin
        Clear(CustomerTenant."Access Token");
        CustomerTenant."Access Token".CreateOutStream(OutStream, TextEncoding::UTF8);
        OutStream.WriteText(AccessToken);
    end;

    local procedure ReadTokenFromBlob(var CustomerTenant: Record "LH ACM Customer Tenant"): Text
    var
        InStream: InStream;
        AccessToken: Text;
    begin
        if not CustomerTenant."Access Token".HasValue then
            exit('');

        CustomerTenant.CalcFields("Access Token");
        CustomerTenant."Access Token".CreateInStream(InStream, TextEncoding::UTF8);
        InStream.ReadText(AccessToken);
        exit(AccessToken);
    end;

    procedure ClearToken(var CustomerTenant: Record "LH ACM Customer Tenant")
    begin
        Clear(CustomerTenant."Access Token");
        CustomerTenant."Token Expiry" := 0DT;
        CustomerTenant.Modify(false);
    end;

    procedure RefreshToken(var CustomerTenant: Record "LH ACM Customer Tenant"): Text
    begin
        ClearToken(CustomerTenant);
        exit(AcquireAndStoreToken(CustomerTenant));
    end;

    procedure GetTokenInfo(CustomerTenant: Record "LH ACM Customer Tenant"): Text
    var
        TimeRemaining: Duration;
        MinutesRemaining: Integer;
    begin
        if CustomerTenant."Token Expiry" = 0DT then
            exit('No token cached');

        if CurrentDateTime >= CustomerTenant."Token Expiry" then
            exit('Token expired');

        TimeRemaining := CustomerTenant."Token Expiry" - CurrentDateTime;
        MinutesRemaining := TimeRemaining div 60000; // Convert milliseconds to minutes

        exit(StrSubstNo('Token valid for %1 minutes (expires %2)', MinutesRemaining, CustomerTenant."Token Expiry"));
    end;
}
