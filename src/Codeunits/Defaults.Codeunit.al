codeunit 70825 "LH ACM Defaults"
{
    procedure GetJobQueueCategoryCode(): Text[20]
    begin
        exit('ACM');
    end;
}