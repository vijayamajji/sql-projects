
/*
Walk a hierarchy with a recursive CTE
Carol Baker (EmployeeID 5) wants a new laptop, and every manager above her must approve it, up to the top. IT builds the approval workflow and needs Carol's chain of approvers.

Tables you can use:
Sales.Employees: EmployeeID, FirstName, Department, ManagerID (the EmployeeID of the employee's manager, NULL for the top manager)

Your task:
Return ApprovalStep, EmployeeID, FirstName and Department.
One row for each manager above Carol. Carol does not approve her own request.
ApprovalStep: 1 for her direct manager, 2 for the manager above that one, and so on.
Follow the chain until no manager is left. The company may add levels later, so do not stop after a fixed number of steps.
Sort by ApprovalStep.
*/

WITH CTE_Approval_Chain AS
(
    -- Anchor Query: Carol, the employee who asks
    SELECT
        EmployeeID,
        FirstName,
        Department,
        ManagerID,
        0 AS ApprovalStep
    FROM Sales.Employees
    WHERE EmployeeID = 5
    UNION ALL
    -- Recursive Query: one level up, to the manager of the current row
    SELECT
        e.EmployeeID,
        e.FirstName,
        e.Department,
        e.ManagerID,
        ApprovalStep + 1
    FROM Sales.Employees AS e
    INNER JOIN CTE_Approval_Chain AS cac
        ON e.EmployeeID = cac.ManagerID
)
SELECT
    ApprovalStep,
    EmployeeID,
    FirstName,
    Department
FROM CTE_Approval_Chain
WHERE ApprovalStep > 0
ORDER BY ApprovalStep;
What each part does:

  /*
The anchor query: starts at Carol, with step 0.

ON e.EmployeeID = cac.ManagerID: finds the manager of the current row, one level up each time. The walk stops when no manager is left.

ApprovalStep + 1: counts the steps.

WHERE ApprovalStep > 0: removes Carol, because she does not approve her own request.

A common mistake is ON e.ManagerID = cac.EmployeeID. That walks down to the people Carol leads, and she leads nobody, so you get no rows.
*/
