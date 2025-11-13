page 70810 "LH ACM Apps API"
{
    APIGroup = 'acm';
    APIPublisher = 'lh';
    APIVersion = 'v1.0';
    ApplicationArea = All;
    EntityName = 'environmentApp';
    EntitySetName = 'environmentApps';
    EntitySetCaption = 'Environment Apps';
    EntityCaption = 'Environment App';
    InsertAllowed = false;
    ODataKeyFields = SystemId;
    PageType = API;
    SourceTable = "LH ACM Environment App";
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field(systemId; Rec.systemId)
                {

                }
                field(tenantID; Rec."Tenant ID")
                {
                    Caption = 'Tenant ID';
                }
                field(environmentType; Rec."Environment Type")
                {
                    Caption = 'Environment Type';
                }
                field(environmentName; Rec."Environment Name")
                {
                    Caption = 'Environment Name';
                }
                field(state; Rec.State)
                {
                    Caption = 'State';
                }
                field(appID; Rec."App ID")
                {
                    Caption = 'App ID';
                }
                field(appName; Rec."App Name")
                {
                    Caption = 'App Name';
                }
                field(appPublisher; Rec."App Publisher")
                {
                    Caption = 'App Publisher';
                }
                field(appType; Rec."App Type")
                {
                    Caption = 'App Type';
                }
                field(appVersion; Rec."App Version")
                {
                    Caption = 'App Version';
                }
                field(availableUpdateVersion; Rec."Available Update Version")
                {
                    Caption = 'Available Update Version';
                }
            }
        }
    }
}