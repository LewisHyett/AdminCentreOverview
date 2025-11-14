codeunit 70830 "LH ACM Get Cust. Data JQ"
{
    TableNo = "Job Queue Entry";

    trigger OnRun()
    begin
        ScanAndRefreshEnvironments();
    end;

    procedure ScanAndRefreshEnvironments()
    var
        CustomerTenant: Record "LH ACM Customer Tenant";
        GetEnvironments: Codeunit "LH ACM Get Environment";
        GetTenant: Codeunit "LH ACM Admin Tenant";
    begin
        CustomerTenant.SetRange("API Access Status", CustomerTenant."API Access Status"::Accessible);
        if not CustomerTenant.FindSet() then
            exit;

        repeat
            GetTenant.GetTenantData(CustomerTenant);
            GetEnvironments.GetEnvironments(CustomerTenant);
            Commit();
        until CustomerTenant.Next() = 0;
    end;

    procedure CreateJobQueueEntry()
    var
        JobQueueEntry: Record "Job Queue Entry";
    begin
        JobQueueEntry.SetRange("Object Type to Run", JobQueueEntry."Object Type to Run"::Codeunit);
        JobQueueEntry.SetRange("Object ID to Run", Codeunit::"LH ACM Get Cust. Data JQ");
        if JobQueueEntry.FindFirst() then
            exit;

        JobQueueEntry.Init();
        JobQueueEntry."Object Type to Run" := JobQueueEntry."Object Type to Run"::Codeunit;
        JobQueueEntry."Object ID to Run" := Codeunit::"LH ACM Get Cust. Data JQ";
        JobQueueEntry.Description := 'Refresh environments for tenants with API access';
        JobQueueEntry."Run on Mondays" := true;
        JobQueueEntry."Run on Tuesdays" := true;
        JobQueueEntry."Run on Wednesdays" := true;
        JobQueueEntry."Run on Thursdays" := true;
        JobQueueEntry."Run on Fridays" := true;
        JobQueueEntry."Run on Saturdays" := true;
        JobQueueEntry."Run on Sundays" := true;
        JobQueueEntry."Starting Time" := 060000T; // 6:00 AM
        JobQueueEntry."Recurring Job" := true;
        JobQueueEntry."No. of Minutes between Runs" := 120; // Every 6 hours
        JobQueueEntry."Maximum No. of Attempts to Run" := 3;
        JobQueueEntry."Rerun Delay (sec.)" := 60; // 1 minute
        JobQueueEntry.Insert(true);
    end;
}
