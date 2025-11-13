codeunit 70824 "LH ACM Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    begin
        CreateJobQueueCategory();
    end;

    var
        LHACMDefaults: Codeunit "LH ACM Defaults";
        UpgradeTag: Codeunit "Upgrade Tag";

    local procedure CreateJobQueueCategory()
    var
        UpgradeTagLbl: Label 'LHACM-JobQueueCategoryCreated';
        JobQueueCategory: Record "Job Queue Category";
    begin
        if UpgradeTag.HasUpgradeTag(UpgradeTagLbl) then
            exit;

        JobQueueCategory.SetRange("Code", LHACMDefaults.GetJobQueueCategoryCode());
        if not JobQueueCategory.FindFirst() then begin
            JobQueueCategory.Init();
            JobQueueCategory."Code" := LHACMDefaults.GetJobQueueCategoryCode();
            JobQueueCategory."Description" := 'Admin Centre Manager';
            JobQueueCategory.Insert();
        end;

        UpgradeTag.SetUpgradeTag(UpgradeTagLbl);


    end;


}