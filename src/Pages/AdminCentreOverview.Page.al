page 70805 "LH ACM Admin Centre Overview"
{
    Caption = 'Admin Centre Overview';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "LH ACM Admin Centre Overview";
    SourceTableView = sorting("Tenant ID", Id);

    InsertAllowed = false;
    DeleteAllowed = false;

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
                    ToolTip = 'Filter the overview by customer name.';
                    ApplicationArea = All;
                    Editable = true;
                }
            }
            repeater(GroupName)
            {
                Editable = false;
                ShowAsTree = true;
                IndentationColumn = Rec.Indentation;
                IndentationControls = "Customer Name";
                TreeInitialState = CollapseAll;
                field(Level; Rec.Indentation)
                {
                    Visible = false;
                    Editable = false;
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
                field("Status"; Rec.Status)
                {
                    StyleExpr = StyleExpr;
                }
                field("Environment Version"; Rec."Environment Version")
                {
                    StyleExpr = StyleExpr;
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
                    ApplicationArea = All;
                    Scope = Repeater;

                    trigger OnAction()
                    begin
                        // Implement action
                    end;
                }
                action(CopyEnvironment)
                {
                    Caption = 'Copy Environment';
                    ApplicationArea = All;
                    Scope = Repeater;
                    trigger OnAction()
                    begin
                        // Implement action
                    end;
                }
                action(DeleteEnvironment)
                {
                    Caption = 'Delete Environment';
                    ApplicationArea = All;
                    Scope = Repeater;
                    trigger OnAction()
                    begin
                        // Implement action
                    end;
                }
                action(RecoverEnvironment)
                {
                    Caption = 'Recover Environment';
                    ApplicationArea = All;
                    Scope = Repeater;
                    trigger OnAction()
                    begin
                        // Implement action
                    end;
                }
                action(RenameEnvironment)
                {
                    Caption = 'Rename Environment';
                    ApplicationArea = All;
                    Scope = Repeater;
                    trigger OnAction()
                    begin
                        // Implement action
                    end;
                }
                action(RestoreEnvironment)
                {
                    Caption = 'Restore Environment';
                    ApplicationArea = All;
                    Scope = Repeater;
                    trigger OnAction()
                    begin
                        // Implement action
                    end;
                }
            }
            group(UpdateSettings)
            {
                Caption = 'Update Settings';
                action(SetUpdateSettings)
                {
                    Caption = 'Set Update Settings';
                    ApplicationArea = All;
                    Scope = Repeater;
                    trigger OnAction()
                    begin
                        // Implement action
                    end;
                }
                action(SetAppUpdateCadence)
                {
                    Caption = 'Set App Update Cadence';
                    ApplicationArea = All;
                    Scope = Repeater;
                    trigger OnAction()
                    begin
                        // Implement action
                    end;
                }
                action(SelectTargetUpdateVersion)
                {
                    Caption = 'Select Target Update Version';
                    ApplicationArea = All;
                    Scope = Repeater;
                    trigger OnAction()
                    begin
                        // Implement action
                    end;
                }
                action(RescheduleUpdate)
                {
                    Caption = 'Reschedule Update';
                    ApplicationArea = All;
                    Scope = Repeater;
                    trigger OnAction()
                    begin
                        // Implement action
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
                actionref(SetAppUpdateCadence_Promoted; SetAppUpdateCadence)
                {
                }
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
                StyleExpr := Format(PageStyle::Strong);
            1:
                StyleExpr := Format(PageStyle::Subordinate);
        end;
    end;

    var
        StyleExpr: Text;
        CustomerNameFilter: Text;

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
            Until CustomerEnvironment.Next() = 0;
    end;

    local procedure AddAppRow(var TESCustomerTenant: Record "LH ACM Customer Tenant"; var TESCustomerEnvironment: Record "LH ACM Customer Environment"; var TESEnvironmentApp: Record "LH ACM Environment App"; Id: Integer)
    begin
        Rec.Init();
        Rec.Id := Id;
        Rec."Customer Name" := TESCustomerTenant."Customer Name";
        Rec."Tenant ID" := TESEnvironmentApp."Tenant ID";
        Rec."Environment Type" := TESCustomerEnvironment."Environment Type";
        Rec."Environment Name" := TESEnvironmentApp."Environment Name";
        Rec."App Name" := TESEnvironmentApp."App Name";
        Rec."App ID" := TESEnvironmentApp."App ID";
        Rec."App Publisher" := TESEnvironmentApp."App Publisher";
        Rec."App Version" := TESEnvironmentApp."App Version";
        Rec."Line Type" := Rec."Line Type"::App;
        Rec.Indentation := 1;
        Rec.Insert(true);
    end;


    local procedure AddEnvironmentRow(TESCustomerEnvironment: Record "LH ACM Customer Environment"; var TESCustomerTenant: Record "LH ACM Customer Tenant"; Id: Integer)
    begin
        Rec.Init();
        Rec.Id := Id;
        Rec."Tenant ID" := TESCustomerEnvironment."Tenant ID";
        Rec."Customer Name" := TESCustomerTenant."Customer Name";
        Rec."Environment Type" := TESCustomerEnvironment."Environment Type";
        Rec."Environment Name" := TESCustomerEnvironment."Environment Name";
        Rec."Line Type" := Rec."Line Type"::Environment;
        Rec.Indentation := 0;
        Rec.Status := TESCustomerEnvironment.Status;
        Rec."Environment Version" := TESCustomerEnvironment.Version;
        Rec.Insert(true);
    end;
}