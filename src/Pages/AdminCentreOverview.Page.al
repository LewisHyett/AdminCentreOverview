page 70805 "LH ACM Admin Centre Overview"
{
    ApplicationArea = All;
    Caption = 'Admin Centre Overview';
    DeleteAllowed = false;
    InsertAllowed = false;
    PageType = List;
    SourceTable = "LH ACM Admin Centre Overview";
    SourceTableView = sorting("Tenant ID", Id);
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                Caption = 'Options';
                field(CustomerNameFilter; CustomerNameFilter)
                {
                    Caption = 'Customer Name';
                    Editable = true;
                    ToolTip = 'Filter the overview by customer name.';
                }
            }
            repeater(GroupName)
            {
                Editable = false;
                IndentationColumn = Rec.Indentation;
                IndentationControls = "Customer Name";
                ShowAsTree = true;
                TreeInitialState = CollapseAll;
                field(Level; Rec.Indentation)
                {
                    Editable = false;
                    Visible = false;
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    StyleExpr = StyleExpr;
                }
                field("Tenant ID"; Rec."Tenant ID")
                {
                    StyleExpr = StyleExpr;
                }
                field("Environment Type"; Rec."Environment Type")
                {
                    StyleExpr = StyleExpr;
                }
                field("Environment Name"; Rec."Environment Name")
                {
                    StyleExpr = StyleExpr;
                }
                field(Status; Rec.Status)
                {
                    StyleExpr = StyleExpr;
                }
                field("Environment Version"; Rec."Environment Version")
                {
                    StyleExpr = StyleExpr;
                }
                field("Environment Upgrade Version"; Rec."Environment Upgrade Version")
                {
                    StyleExpr = StyleExpr;
                    HideValue = HideEnvField;
                }
                field("Environment Update Start"; Rec."Environment Update Start")
                {
                    StyleExpr = StyleExpr;
                    HideValue = HideEnvField;
                }
                field("Latest Version Available"; Rec."Latest Version Available")
                {
                    StyleExpr = StyleExpr;
                    HideValue = HideEnvField;
                }
                field("Operation In Progress"; Rec."Operation In Progress")
                {
                    StyleExpr = StyleExpr;
                    HideValue = HideEnvField;
                }
                field("App Name"; Rec."App Name")
                {
                    StyleExpr = StyleExpr;
                }
                field("App Publisher"; Rec."App Publisher")
                {
                    StyleExpr = StyleExpr;
                }
                field("App Version"; Rec."App Version")
                {
                    StyleExpr = StyleExpr;
                }
                field("App Update Version"; Rec."App Update Version")
                {
                    StyleExpr = StyleExpr;
                }
                field("App ID"; Rec."App ID")
                {
                    StyleExpr = StyleExpr;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            group(EnvironmentActions)
            {
                Caption = 'Environment Actions';
                action(CreateNewEnvironment)
                {
                    Caption = 'Create New Environment';
                    Scope = Repeater;
                    Visible = false;
                    Enabled = false;
                }
                action(CopyEnvironment)
                {
                    Caption = 'Copy Environment';
                    Scope = Repeater;
                    trigger OnAction()
                    var
                        CustomerEnvironment: Record "LH ACM Customer Environment";
                    begin
                        GetSelectedCustomerEnvironments(CustomerEnvironment);
                        Clear(PageActions);
                        PageActions.CopyEnvironments(CustomerEnvironment);
                    end;
                }
                action(DeleteEnvironment)
                {
                    Caption = 'Delete Environment';
                    Scope = Repeater;
                    trigger OnAction()
                    var
                        CustomerEnvironment: Record "LH ACM Customer Environment";
                    begin
                        GetSelectedCustomerEnvironments(CustomerEnvironment);
                        Clear(PageActions);
                        PageActions.DeleteEnvironments(CustomerEnvironment);
                    end;
                }
                action(RecoverEnvironment)
                {
                    Caption = 'Recover Environment';
                    Scope = Repeater;
                    trigger OnAction()
                    var
                        CustomerEnvironment: Record "LH ACM Customer Environment";
                    begin
                        GetSelectedCustomerEnvironments(CustomerEnvironment);
                        Clear(PageActions);
                        PageActions.RecoverEnvironments(CustomerEnvironment);
                    end;
                }
                action(RenameEnvironment)
                {
                    Caption = 'Rename Environment';
                    Scope = Repeater;
                }
                action(RestoreEnvironment)
                {
                    Caption = 'Restore Environment';
                    Scope = Repeater;
                    trigger OnAction()
                    var
                        CustomerEnvironment: Record "LH ACM Customer Environment";
                    begin
                        GetSelectedCustomerEnvironments(CustomerEnvironment);
                        Clear(PageActions);
                        PageActions.RestoreEnvironments(CustomerEnvironment);
                    end;

                }
            }
            group(EnvUpdateSettings)
            {
                Caption = 'Environment Update Settings';
                action(SetUpdateSettings)
                {
                    Caption = 'Set Update Settings';
                    Scope = Repeater;
                    trigger OnAction()
                    var
                        CustomerEnvironment: Record "LH ACM Customer Environment";
                    begin
                        GetSelectedCustomerEnvironments(CustomerEnvironment);
                        Clear(PageActions);
                        PageActions.SetUpdateSettings(CustomerEnvironment);
                    end;
                }
                // action(SetAppUpdateCadence)
                // {
                //     Caption = 'Set App Update Cadence';
                //     Scope = Repeater;
                //     trigger OnAction()
                //     begin
                //         // Implement action
                //     end;
                // }
                action(SelectTargetUpdateVersion)
                {
                    Caption = 'Select Target Update Version';
                    Scope = Repeater;
                    trigger OnAction()
                    var
                        CustomerEnvironment: Record "LH ACM Customer Environment";
                    begin
                        GetSelectedCustomerEnvironments(CustomerEnvironment);
                        Clear(PageActions);
                        PageActions.SetTargetVersionDate(CustomerEnvironment);
                    end;
                }
                action(RescheduleUpdate)
                {
                    Caption = 'Reschedule Upgrade Date';
                    Scope = Repeater;
                    trigger OnAction()
                    var
                        CustomerEnvironment: Record "LH ACM Customer Environment";
                    begin
                        GetSelectedCustomerEnvironments(CustomerEnvironment);
                        Clear(PageActions);
                        PageActions.RescheduleUpgradeDate(CustomerEnvironment);
                    end;
                }
            }
        }
        area(Promoted)
        {
            group(Category_Category4)
            {
                Caption = 'Environment Actions';
                actionref(CreateNewEnvironment_Promoted; CreateNewEnvironment)
                {
                }
                actionref(CopyEnvironment_Promoted; CopyEnvironment)
                {
                }
                actionref(DeleteEnvironment_Promoted; DeleteEnvironment)
                {
                }
                actionref(RecoverEnvironment_Promoted; RecoverEnvironment)
                {
                }
                actionref(RenameEnvironment_Promoted; RenameEnvironment)
                {
                }
                actionref(RestoreEnvironment_Promoted; RestoreEnvironment)
                {
                }
            }
            group(Category_Category5)
            {
                Caption = 'Update Settings';
                actionref(SetUpdateSettings_Promoted; SetUpdateSettings)
                {
                }
                // actionref(SetAppUpdateCadence_Promoted; SetAppUpdateCadence)
                // {
                // }
                actionref(SelectTargetUpdateVersion_Promoted; SelectTargetUpdateVersion)
                {
                }
                actionref(RescheduleUpdate_Promoted; RescheduleUpdate)
                {
                }
            }
        }
    }

    trigger OnOpenPage();
    begin
        Rec.DeleteAll();
        LoadData();
        Rec.FindFirst()
    end;

    trigger OnAfterGetRecord()
    begin
        case Rec.Indentation of
            0:
                begin
                    HideEnvField := false;
                    StyleExpr := Format(PageStyle::Strong);
                end;
            1:
                begin
                    StyleExpr := Format(PageStyle::Subordinate);
                    HideEnvField := true;
                end;
        end;
    end;

    var
        PageActions: Codeunit "LH ACM Page Actions";
        CustomerNameFilter: Text;
        StyleExpr: Text;
        HideEnvField: Boolean;

    local procedure LoadData()
    var
        CustomerEnvironment: Record "LH ACM Customer Environment";
        CustomerTenant: Record "LH ACM Customer Tenant";
        EnvironmentApp: Record "LH ACM Environment App";
        Id: Integer;
    begin

        CustomerEnvironment.Reset();
        CustomerEnvironment.SetCurrentKey("Tenant ID");
        if CustomerNameFilter <> '' then
            CustomerEnvironment.SetFilter("Customer Name", '%1@*', CustomerNameFilter + '*');
        CustomerEnvironment.SetFilter("Tenant ID", '<>'''''); // Exclude environments with no tenant ID
        if CustomerEnvironment.FindSet() then
            repeat
                Id += 1;
                CustomerTenant.Get(CustomerEnvironment."Tenant ID");
                AddEnvironmentRow(CustomerEnvironment, CustomerTenant, Id);

                EnvironmentApp.Reset();
                EnvironmentApp.SetCurrentKey("App Publisher", "App Name");
                EnvironmentApp.SetRange("Tenant ID", CustomerEnvironment."Tenant ID");
                EnvironmentApp.SetRange("Environment Name", CustomerEnvironment."Environment Name");
                if EnvironmentApp.FindSet() then
                    repeat
                        Id += 1;
                        AddAppRow(CustomerTenant, CustomerEnvironment, EnvironmentApp, Id);
                    until EnvironmentApp.Next() = 0;
            until CustomerEnvironment.Next() = 0;
    end;

    local procedure AddAppRow(var TESCustomerTenant: Record "LH ACM Customer Tenant"; var TESCustomerEnvironment: Record "LH ACM Customer Environment"; var TESEnvironmentApp: Record "LH ACM Environment App"; Id: Integer)
    begin
        Rec.Init();
        Rec.Id := Id;
        Rec."Tenant ID" := TESEnvironmentApp."Tenant ID";
        Rec."Environment Type" := TESCustomerEnvironment."Environment Type";
        Rec."Environment Name" := TESEnvironmentApp."Environment Name";
        Rec."App ID" := TESEnvironmentApp."App ID";
        Rec."Line Type" := Rec."Line Type"::App;
        Rec.Indentation := 1;
        Rec.Insert(true);
    end;

    local procedure AddEnvironmentRow(TESCustomerEnvironment: Record "LH ACM Customer Environment"; var TESCustomerTenant: Record "LH ACM Customer Tenant"; Id: Integer)
    begin
        Rec.Init();
        Rec.Id := Id;
        Rec."Tenant ID" := TESCustomerEnvironment."Tenant ID";
        Rec."Environment Type" := TESCustomerEnvironment."Environment Type";
        Rec."Environment Name" := TESCustomerEnvironment."Environment Name";
        Rec."Line Type" := Rec."Line Type"::Environment;
        Rec.Indentation := 0;
        Rec.Insert(true);
    end;

    local procedure GetSelectedCustomerEnvironments(var CustomerEnvironment: Record "LH ACM Customer Environment")
    var
        Overview: Record "LH ACM Admin Centre Overview";
    begin
        Overview.Copy(Rec, true);
        CurrPage.SetSelectionFilter(Overview);
        Overview.FindSet();
        repeat
            if CustomerEnvironment.Get(Overview."Tenant ID", Overview."Environment Type", Overview."Environment Name") then begin
                CustomerEnvironment.Mark(true);
            end;
        until Overview.Next() = 0;
        CustomerEnvironment.MarkedOnly(true);
    end;
}