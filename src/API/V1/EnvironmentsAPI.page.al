page 70809 "LH ACM Environments API"
{
    APIGroup = 'acm';
    APIPublisher = 'lh';
    APIVersion = 'v1.0';
    ApplicationArea = All;
    EntityName = 'tenantEnvironment';
    EntitySetName = 'tenantEnvironments';
    EntitySetCaption = 'Tenant Environments';
    EntityCaption = 'Tenant Environment';
    InsertAllowed = false;
    ODataKeyFields = SystemId;
    PageType = API;
    SourceTable = "LH ACM Customer Environment";

    AboutText = 'Managed Customer Tenant Environments';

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
                field(customerName; Rec."Customer Name")
                {
                    Caption = 'Customer Name';
                }
                field(environmentType; Rec."Environment Type")
                {
                    Caption = 'Environment Type';
                }
                field(environmentName; Rec."Environment Name")
                {
                    Caption = 'Environment Name';
                }
                field(name; Rec.Name)
                {
                    Caption = 'Name';
                }
                field(status; Rec.Status)
                {
                    Caption = 'Status';
                }
                field(location; Rec.Location)
                {
                    Caption = 'Location';
                }
                field(countryCode; Rec."Country Code")
                {
                    Caption = 'Country Code';
                }
                field(usedSizeGB; Rec."Used Size (GB)")
                {
                    Caption = 'Used Size (GB)';
                }
                field(upgradeDate; Rec."Upgrade Date")
                {
                    Caption = 'Upgrade Date';
                }
                field(version; Rec.Version)
                {
                    Caption = 'Version';
                }
                field(apps; Rec.Apps)
                {
                    Caption = 'Apps';
                }
                field(availableUpdateVersion; Rec."Available Update Version")
                {
                    Caption = 'Available Update Version';
                }
                field(currentUpgradeVersion; Rec."Current Upgrade Version")
                {
                    Caption = 'Current Upgrade Version';
                }
                field(enforcedUpdateStartDate; Rec."Enforced Update Start Date")
                {
                    Caption = 'Enforced Update Start Date';
                }
                field(preferredEndTime; Rec."Preferred End Time")
                {
                    Caption = 'Preferred End Time';
                }
                field(preferredStartTime; Rec."Preferred Start Time")
                {
                    Caption = 'Preferred Start Time';
                }
                field(domain; Rec.Domain)
                {
                    Caption = 'Domain';
                }
                field(geoName; Rec."Geo Name")
                {
                    Caption = 'Geo Name';
                }
                field(gracePeriodStartDate; Rec."Grace Period Start Date")
                {
                    Caption = 'Grace Period Start Date';
                }
                field(timeZoneId; Rec."Time Zone Id")
                {
                    Caption = 'Time Zone Id';
                }
                field(ringName; Rec."Ring Name")
                {
                    Caption = 'Ring Name';
                }
            }
        }
    }
}