page 70804 "LH ACM Environment App"
{
    ApplicationArea = All;
    Caption = 'Environment Apps';
    DataCaptionFields = "Tenant ID", "Environment Name";
    DeleteAllowed = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = List;
    SourceTable = "LH ACM Environment App";
    SourceTableView = sorting("Tenant ID", "App Publisher", "App Name");
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Customer Tenant"; Rec."Tenant ID")
                {
                }
                field("Environment Type"; Rec."Environment Type")
                {
                }
                field("Environment Name"; Rec."Environment Name")
                {
                }
                field("App Name"; Rec."App Name")
                {
                }
                field("App ID"; Rec."App ID")
                {
                }
                field("App Publisher"; Rec."App Publisher")
                {
                }
                field("App Version"; Rec."App Version")
                {
                }
                field("Available Update Version"; Rec."Available Update Version")
                {
                }
                field("App Type"; Rec."App Type")
                {
                }
                field(State; Rec.State)
                {
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshApps)
            {
                Caption = 'Refresh Apps';
                Image = Refresh;
                ToolTip = 'Refresh apps from environment';

                trigger OnAction()
                var
                    CustomerEnvironment: Record "LH ACM Customer Environment";
                    TempCustomerEnvironment: Record "LH ACM Customer Environment" temporary;
                    EnvironmentApp: Record "LH ACM Environment App";
                    Window: Dialog;
                begin
                    Window.Open('Refreshing Apps...');
                    CurrPage.SetSelectionFilter(EnvironmentApp);
                    if EnvironmentApp.FindSet() then
                        repeat
                            CustomerEnvironment.SetRange("Tenant ID", EnvironmentApp."Tenant ID");
                            CustomerEnvironment.SetRange("Environment Type", EnvironmentApp."Environment Type");
                            CustomerEnvironment.SetRange("Environment Name", EnvironmentApp."Environment Name");
                            if CustomerEnvironment.FindFirst() then begin
                                TempCustomerEnvironment := CustomerEnvironment;
                                if TempCustomerEnvironment.Insert() then;
                            end;
                        until EnvironmentApp.Next() = 0;

                    if TempCustomerEnvironment.FindSet() then
                        repeat
                            TempCustomerEnvironment.GetInstalledApps();
                        until TempCustomerEnvironment.Next() = 0;

                    Window.Close();
                    CurrPage.Update(false);
                end;
            }
            action(UpgradeSelectedApps)
            {
                Caption = 'Upgrade Apps';
                Image = UpdateXML;
                ToolTip = 'Upgrade selected apps';
                trigger OnAction()
                var
                    EnvironmentApp: Record "LH ACM Environment App";
                begin
                    CurrPage.SetSelectionFilter(EnvironmentApp);
                    EnvironmentApp.SetFilter("Available Update Version", '<>%1', '');
                    PageActions.UpdateApps(EnvironmentApp);
                    CurrPage.Update(false);
                end;
            }
            action(InstallSelectedApps)
            {
                Caption = 'Install Apps';
                Image = AddAction;
                ToolTip = 'Install selected apps';
                Visible = false;

                trigger OnAction()
                var
                    EnvironmentApp: Record "LH ACM Environment App";
                    ExecuteOperation: Report "LH ACM Execute Operation";
                begin
                    CurrPage.SetSelectionFilter(EnvironmentApp);
                    ExecuteOperation.SetTableView(EnvironmentApp);
                    ExecuteOperation.SetOperationType("LH ACM Operation"::"Install App");
                    ExecuteOperation.RunModal();
                    CurrPage.Update(false);
                end;
            }
            action(UninstallSelectedApps)
            {
                Caption = 'Uninstall Apps';
                Image = Delete;
                ToolTip = 'Uninstall selected apps';
                trigger OnAction()
                var
                    EnvironmentApp: Record "LH ACM Environment App";
                begin
                    CurrPage.SetSelectionFilter(EnvironmentApp);
                    EnvironmentApp.SetFilter("Available Update Version", '<>%1', '');
                    PageActions.UninstallApps(EnvironmentApp);
                    CurrPage.Update(false);
                end;
            }
            action(CancelAppUpdate)
            {
                Caption = 'Cancel App Update';
                Image = Cancel;
                ToolTip = 'Cancel scheduled app update';
                trigger OnAction()
                var
                    EnvironmentApp: Record "LH ACM Environment App";
                begin
                    CurrPage.SetSelectionFilter(EnvironmentApp);
                    EnvironmentApp.SetFilter("Available Update Version", '<>%1', '');
                    PageActions.CancelAppUpdate(EnvironmentApp);
                    CurrPage.Update(false);
                end;
            }
        }
        area(Navigation)
        {
            action(ActionLog)
            {
                Caption = 'Action Log';
                Image = View;
                RunObject = page "LH ACM Action Log";
                RunPageLink = "Tenant ID" = field("Tenant ID"), "Environment Name" = field("Environment Name"), "App Id" = field("App ID");
                RunPageMode = View;
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                actionref(RefreshApps_Promoted; RefreshApps)
                {
                }
                actionref(UpgradeSelectedApps_Promoted; UpgradeSelectedApps)
                {
                }
                actionref(InstallSelectedApps_Promoted; InstallSelectedApps)
                {
                }
                actionref(UninstallSelectedApps_Promoted; UninstallSelectedApps)
                {
                }
                actionref(CancelAppUpdate_Promoted; CancelAppUpdate)
                {
                }
            }
            group(Category_Category4)
            {
                Caption = 'Log';

                actionref(ActionLog_Promoted; ActionLog)
                {
                }
            }
        }
    }

    var
        PageActions: Codeunit "LH ACM Page Actions";
}