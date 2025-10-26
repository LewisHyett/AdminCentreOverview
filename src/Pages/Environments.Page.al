page 70803 "LH ACM Customer Environments"
{
    ApplicationArea = All;
    Caption = 'Customer Environments';
    DeleteAllowed = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = List;
    SourceTable = "LH ACM Customer Environment";
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(Control01)
            {
                FreezeColumn = "Environment Name";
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
                    Visible = false;
                }
                field("Version"; Rec."Version")
                {
                }
                field("Available Update Version"; Rec."Available Update Version")
                {
                }
                field(Status; Rec.Status)
                {
                }
                field("Used Size (GB)"; Rec."Used Size (GB)")
                {
                }
                field("Country Code"; Rec."Country Code")
                {
                }
                field(Apps; Rec.Apps)
                {
                }
                field(Location; Rec.Location)
                {
                    Visible = false;
                }
                field("Geo Name"; Rec."Geo Name")
                {
                    Visible = false;
                }
                field("Preferred End Time"; Rec."Preferred End Time")
                {
                }
                field("Preferred Start Time"; Rec."Preferred Start Time")
                {
                }
                field("App Source Update Cadence"; Rec."App Source Update Cadence")
                {
                }
                field("Grace Period Start Date"; Rec."Grace Period Start Date")
                {
                }
                field("Enforced Update Start Date"; Rec."Enforced Update Start Date")
                {
                }
                field("Time Zone Id"; Rec."Time Zone Id")
                {
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshEnvironments)
            {
                Caption = 'Refresh Environments';
                Image = Database;
                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                    GetEnvironment: Codeunit "LH ACM Get Environment";
                begin
                    CurrPage.SetSelectionFilter(CustomerEnvironment);
                    if CustomerEnvironment.FindSet() then
                        repeat
                            GetEnvironment.GetEnvironment(CustomerEnvironment);
                        until CustomerEnvironment.Next() = 0;

                    CurrPage.Update(false);
                end;
            }
            action(RefreshApps)
            {
                Caption = 'Refresh Installed Apps';
                Image = CodesList;
                Scope = Repeater;
                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                begin
                    CurrPage.SetSelectionFilter(CustomerEnvironment);
                    if CustomerEnvironment.FindSet() then
                        repeat
                            CustomerEnvironment.GetInstalledApps();
                        until CustomerEnvironment.Next() = 0;
                    CurrPage.Update(false);
                end;
            }
            action(UpgradeEnvironments)
            {
                Caption = 'Upgrade Environments';
                Image = UpdateXML;
                ToolTip = 'Schedule upgrade for selected environments';

                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                    ExecuteOperation: Report "LH ACM Execute Operation";
                begin
                    CurrPage.SetSelectionFilter(CustomerEnvironment);
                    ExecuteOperation.SetTableView(CustomerEnvironment);
                    ExecuteOperation.SetOperationType("LH ACM Operation"::"Upgrade Environment");
                    ExecuteOperation.RunModal();
                    CurrPage.Update(false);
                end;
            }
            action(CopyEnvironments)
            {
                Caption = 'Copy Environments';
                Image = Copy;
                ToolTip = 'Copy selected environments';

                trigger OnAction()
                var
                    ExecuteOperation: Report "LH ACM Execute Operation";
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                begin
                    CurrPage.SetSelectionFilter(CustomerEnvironment);
                    ExecuteOperation.SetTableView(CustomerEnvironment);
                    ExecuteOperation.SetOperationType("LH ACM Operation"::"Copy Environment");
                    ExecuteOperation.RunModal();
                end;
            }
            action(DeleteEnvironments)
            {
                Caption = 'Delete Environments';
                Image = Delete;
                ToolTip = 'Delete selected environments';

                trigger OnAction()
                var
                    ExecuteOperation: Report "LH ACM Execute Operation";
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                begin
                    CurrPage.SetSelectionFilter(CustomerEnvironment);
                    ExecuteOperation.SetTableView(CustomerEnvironment);
                    ExecuteOperation.SetOperationType("LH ACM Operation"::"Delete Environment");
                    ExecuteOperation.RunModal();
                    CurrPage.Update(false);
                end;
            }
            action(RestoreEnvironments)
            {
                Caption = 'Restore Environments';
                Image = Restore;
                ToolTip = 'Restore selected environments to a previous point';

                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                    ExecuteOperation: Report "LH ACM Execute Operation";
                begin
                    CurrPage.SetSelectionFilter(CustomerEnvironment);
                    ExecuteOperation.SetTableView(CustomerEnvironment);
                    ExecuteOperation.SetOperationType("LH ACM Operation"::"Restore Environment");
                    ExecuteOperation.RunModal();
                    CurrPage.Update(false);
                end;
            }
            action(GetCapacity)
            {
                Caption = 'Get Used Storage';
                Image = TestDatabase;
                ToolTip = 'Get used storage for the selected environment only';
                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                    AdminGetUsedStorage: Codeunit "LH ACM Admin Get Used Storage";
                begin
                    AdminGetUsedStorage.GetUsedStorageForEnvironment(Rec);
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
                trigger OnAction()
                begin
                    Rec.OpenEnvironment();
                end;
            }
            action(ActionLog)
            {
                Caption = 'View Action Log';
                Image = Log;
                RunObject = page "LH ACM Action Log";
                RunPageLink = "Tenant ID" = FIELD("Tenant ID"), "Environment Name" = FIELD("Environment Name");
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process';
                actionref(RefreshEnvironments_Promoted; RefreshEnvironments)
                {
                }
                actionref(RefreshApps_Promoted; RefreshApps)
                {
                }
                actionref(OpenEnvironment_Promoted; OpenEnvironment)
                {
                }
                actionref(ActionLog_Promoted; ActionLog)
                {
                }

            }
            group(Category_Operations)
            {
                Caption = 'Operations';

                actionref(UpgradeEnvironments_Promoted; UpgradeEnvironments)
                {
                }
                actionref(CopyEnvironments_Promoted; CopyEnvironments)
                {
                }
                actionref(RestoreEnvironments_Promoted; RestoreEnvironments)
                {
                }
                actionref(DeleteEnvironments_Promoted; DeleteEnvironments)
                {
                }
                actionref(GetCapacity_Promoted; GetCapacity)
                {
                }

            }
        }
    }
}