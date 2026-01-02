page 70811 "LH ACM Environment Card"
{
    ApplicationArea = All;
    Caption = 'Environment Card';
    DeleteAllowed = false;
    InsertAllowed = false;
    PageType = Card;
    SourceTable = "LH ACM Customer Environment";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
                field("Customer Name"; Rec."Customer Name")
                {
                }
                field("Tenant Id"; Rec."Tenant ID")
                {
                }
                field(Domain; Rec.Domain)
                {
                }
                field("Environment Type"; Rec."Environment Type")
                {
                }
                field("Environment Name"; Rec."Environment Name")
                {
                }
                field(Name; Rec.Name)
                {
                }
                field(Status; Rec.Status)
                {
                }
                field("Country Code"; Rec."Country Code")
                {
                }
                field(Location; Rec.Location)
                {
                }
                field("Geo Name"; Rec."Geo Name")
                {
                }
            }
            group(Versioning)
            {
                Caption = 'Versioning';
                field("Version"; Rec.Version)
                {
                }
                field("Available Update Version"; Rec."Available Update Version")
                {
                }
                field("Current Upgrade Version"; Rec."Current Upgrade Version")
                {
                }
                field("Upgrade Date"; Rec."Upgrade Date")
                {
                }
                field("Grace Period Start Date"; Rec."Grace Period Start Date")
                {
                }
                field("Enforced Update Start Date"; Rec."Enforced Update Start Date")
                {
                }
            }
            group(UpdateSettingsGroup)
            {
                Caption = 'Update Settings';
                field("Preferred Start Time"; Rec."Preferred Start Time")
                {
                }
                field("Preferred End Time"; Rec."Preferred End Time")
                {
                }
                field("Time Zone Id"; Rec."Time Zone Id")
                {
                }
                field("App Source Update Cadence"; Rec."App Source Update Cadence")
                {
                }
            }
            group(Storage)
            {
                Caption = 'Storage';
                field("Used Size (GB)"; Rec."Used Size (GB)")
                {
                }
            }
            group(Apps)
            {
                Caption = 'Apps';
                field(AppCount; Rec.Apps)
                {
                    Caption = 'Installed Apps';
                }
            }
        }
        area(FactBoxes)
        {
            systempart(Notes; Notes)
            {
            }
            systempart(Links; Links)
            {
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshEnvironment)
            {
                Caption = 'Refresh Environment';
                Image = Database;
                ToolTip = 'Refresh environment information';

                trigger OnAction()
                var
                    GetEnvironment: Codeunit "LH ACM Get Environment";
                begin
                    GetEnvironment.GetEnvironment(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(RefreshApps)
            {
                Caption = 'Refresh Installed Apps';
                Image = CodesList;
                ToolTip = 'Refresh the list of installed apps';

                trigger OnAction()
                begin
                    Rec.GetInstalledApps();
                    CurrPage.Update(false);
                end;
            }
            action(CopyEnvironment)
            {
                Caption = 'Copy Environment';
                Image = Copy;
                ToolTip = 'Copy this environment';

                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                begin
                    CustomerEnvironment.SetRange("Tenant ID", Rec."Tenant ID");
                    CustomerEnvironment.SetRange("Environment Name", Rec."Environment Name");
                    Clear(PageActions);
                    PageActions.CopyEnvironments(CustomerEnvironment);
                end;
            }
            action(DeleteEnvironment)
            {
                Caption = 'Delete Environment';
                Image = Delete;
                ToolTip = 'Delete this environment';

                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                begin
                    CustomerEnvironment.SetRange("Tenant ID", Rec."Tenant ID");
                    CustomerEnvironment.SetRange("Environment Name", Rec."Environment Name");
                    Clear(PageActions);
                    PageActions.DeleteEnvironments(CustomerEnvironment);
                    CurrPage.Update(false);
                end;
            }
            action(RestoreEnvironment)
            {
                Caption = 'Restore Environment';
                Image = Restore;
                ToolTip = 'Restore this environment to a previous point';

                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                begin
                    CustomerEnvironment.SetRange("Tenant ID", Rec."Tenant ID");
                    CustomerEnvironment.SetRange("Environment Name", Rec."Environment Name");
                    Clear(PageActions);
                    PageActions.RestoreEnvironments(CustomerEnvironment);
                    CurrPage.Update(false);
                end;
            }
            action(RecoverEnvironment)
            {
                Caption = 'Recover Environment';
                Image = Refresh;
                ToolTip = 'Recover this environment';

                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                begin
                    CustomerEnvironment.SetRange("Tenant ID", Rec."Tenant ID");
                    CustomerEnvironment.SetRange("Environment Name", Rec."Environment Name");
                    Clear(PageActions);
                    PageActions.RecoverEnvironments(CustomerEnvironment);
                    CurrPage.Update(false);
                end;
            }
            action(GetCapacity)
            {
                Caption = 'Get Used Storage';
                Image = TestDatabase;
                ToolTip = 'Get used storage for this environment';

                trigger OnAction()
                var
                    AdminGetUsedStorage: Codeunit "LH ACM Admin Get Used Storage";
                begin
                    AdminGetUsedStorage.GetUsedStorageForEnvironment(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(SetUpdateSettings)
            {
                Caption = 'Set Update Time';
                Image = DateRange;
                ToolTip = 'Set update time window for this environment';

                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                begin
                    CustomerEnvironment.SetRange("Tenant ID", Rec."Tenant ID");
                    CustomerEnvironment.SetRange("Environment Name", Rec."Environment Name");
                    PageActions.SetUpdateSettings(CustomerEnvironment);
                    CurrPage.Update(false);
                end;
            }
            action(SetUpdateDate)
            {
                Caption = 'Reschedule Upgrade Date';
                Image = Calendar;
                ToolTip = 'Reschedule the Upgrade Date for this environment. An Upgrade Date must already be set to use this action.';

                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                begin
                    CustomerEnvironment.SetRange("Tenant ID", Rec."Tenant ID");
                    CustomerEnvironment.SetRange("Environment Name", Rec."Environment Name");
                    PageActions.RescheduleUpgradeDate(CustomerEnvironment);
                    CurrPage.Update(false);
                end;
            }
            action(SetEnvironmentVersion)
            {
                Caption = 'Set Target Version & Date';
                Image = NumberGroup;
                ToolTip = 'Set target version & Date for this environment';

                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                begin
                    CustomerEnvironment.SetRange("Tenant ID", Rec."Tenant ID");
                    CustomerEnvironment.SetRange("Environment Name", Rec."Environment Name");
                    Clear(PageActions);
                    PageActions.SetTargetVersionDate(CustomerEnvironment);
                    CurrPage.Update(false);
                end;
            }
        }
        area(Navigation)
        {
            action(OpenEnvironment)
            {
                Caption = 'Open Environment';
                Image = LinkWeb;
                ToolTip = 'Open this environment in a browser';

                trigger OnAction()
                begin
                    Rec.OpenEnvironment();
                end;
            }
            action(ActionLog)
            {
                Caption = 'View Action Log';
                Image = Log;
                ToolTip = 'View the action log for this environment';
                RunObject = page "LH ACM Action Log";
                RunPageLink = "Tenant ID" = field("Tenant ID"), "Environment Name" = field("Environment Name");
            }
            action(ViewInstalledApps)
            {
                Caption = 'View Installed Apps';
                Image = CodesList;
                ToolTip = 'View the installed apps for this environment';
                RunObject = page "LH ACM Apps API";
                RunPageLink = "Tenant ID" = field("Tenant ID"), "Environment Name" = field("Environment Name");
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process';
                actionref(RefreshEnvironment_Promoted; RefreshEnvironment)
                {
                }
                actionref(RefreshApps_Promoted; RefreshApps)
                {
                }
                actionref(OpenEnvironment_Promoted; OpenEnvironment)
                {
                }
            }
            group(Category_Operations)
            {
                Caption = 'Operations';
                actionref(CopyEnvironment_Promoted; CopyEnvironment)
                {
                }
                actionref(RestoreEnvironment_Promoted; RestoreEnvironment)
                {
                }
                actionref(DeleteEnvironment_Promoted; DeleteEnvironment)
                {
                }
                actionref(RecoverEnvironment_Promoted; RecoverEnvironment)
                {
                }
                actionref(GetCapacity_Promoted; GetCapacity)
                {
                }
                group(UpdateSettings)
                {
                    Caption = 'Update Settings';
                    actionref(SetUpdateSettings_Promoted; SetUpdateSettings)
                    {
                    }
                    actionref(SetEnvironmentVersion_Promoted; SetEnvironmentVersion)
                    {
                    }
                    actionref(SetUpdateDate_Promoted; SetUpdateDate)
                    {
                    }
                }
            }
            group(Category_Report)
            {
                Caption = 'Navigation';
                actionref(ActionLog_Promoted; ActionLog)
                {
                }
                actionref(ViewInstalledApps_Promoted; ViewInstalledApps)
                {
                }
            }
        }
    }
    var
        PageActions: Codeunit "LH ACM Page Actions";
}
