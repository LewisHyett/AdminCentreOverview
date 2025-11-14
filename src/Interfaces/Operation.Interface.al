interface "LH ACM Operation"
{
    /// <summary>
    /// Initializes a new action log entry with common fields
    /// </summary>
    procedure InitializeActionLog(TenantId: Text[50]; EnvironmentType: Text[20]; EnvironmentName: Text[50]; OperationType: Enum "LH ACM Operation"; AppId: Text[50]; var ActionLog: Record "LH ACM Action Log");

    /// <summary>
    /// Builds the JSON request body for the operation
    /// </summary>
    procedure BuildRequestBody(var ActionLog: Record "LH ACM Action Log"): JsonObject;

    /// <summary>
    /// Executes the operation
    /// </summary>
    procedure Execute(var ActionLog: Record "LH ACM Action Log"): Boolean;

    /// <summary>
    /// Validates if the operation can be executed
    /// </summary>
    procedure Validate(var ActionLog: Record "LH ACM Action Log"): Boolean;

    procedure PollOperation(var ActionLog: Record "LH ACM Action Log");

    procedure HandleSuccessUpdate(var ActionLog: Record "LH ACM Action Log"; Response: Text);

    /// <summary>
    /// Returns a friendly description of the operation
    /// </summary>
    procedure GetDescription(var ActionLog: Record "LH ACM Action Log"): Text[250];
}