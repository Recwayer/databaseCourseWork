-- Задача 1
-- Найти всех сотрудников, подчиняющихся Ивану Иванову (с EmployeeID = 1),
-- включая их подчиненных и подчиненных подчиненных, а также самого Ивана Иванова.
-- Для каждого сотрудника вывести следующую информацию:
--  EmployeeID: идентификатор сотрудника.
--  Имя сотрудника.
--  ManagerID: Идентификатор менеджера.
--  Название отдела, к которому он принадлежит.
--  Название роли, которую он занимает.
--  Название проектов, к которым он относится (если есть, конкатенированные в одном столбце через запятую).
--  Название задач, назначенных этому сотруднику (если есть, конкатенированные в одном столбце через запятую).
--  Если у сотрудника нет назначенных проектов или задач, отобразить NULL.

-- Требования:
--  Рекурсивно извлечь всех подчиненных сотрудников Ивана Иванова и их подчиненных.
--  Для каждого сотрудника отобразить информацию из всех таблиц.
--  Результаты должны быть отсортированы по имени сотрудника.
--  Решение задачи должно представлять из себя один sql-запрос и задействовать ключевое слово RECURSIVE.

-- Решение 1
WITH RECURSIVE employee_hierarchy AS (
    SELECT
        EmployeeID,
        Name,
        ManagerID,
        DepartmentID,
        RoleID
    FROM Employees
    WHERE EmployeeID = 1
    UNION ALL
    SELECT
        e.EmployeeID,
        e.Name,
        e.ManagerID,
        e.DepartmentID,
        e.RoleID
    FROM Employees e
    INNER JOIN employee_hierarchy eh ON e.ManagerID = eh.EmployeeID
)
SELECT
    eh.EmployeeID,
    eh.Name AS EmployeeName,
    eh.ManagerID,
    d.DepartmentName,
    r.RoleName,
    COALESCE(
        (SELECT STRING_AGG(p.ProjectName, ', ' ORDER BY p.ProjectName)
         FROM Projects p
         WHERE p.DepartmentID = eh.DepartmentID),
        NULL
    ) AS ProjectNames,
    COALESCE(
        (SELECT STRING_AGG(t.TaskName, ', ' ORDER BY t.TaskName)
         FROM Tasks t
         WHERE t.AssignedTo = eh.EmployeeID),
        NULL
    ) AS TaskNames
FROM employee_hierarchy eh
LEFT JOIN Departments d ON eh.DepartmentID = d.DepartmentID
LEFT JOIN Roles r ON eh.RoleID = r.RoleID
ORDER BY eh.Name;
-- Задача 2
-- Найти всех сотрудников, подчиняющихся Ивану Иванову с EmployeeID = 1,
-- включая их подчиненных и подчиненных подчиненных, а также самого Ивана Иванова.
-- Для каждого сотрудника вывести следующую информацию:
--  EmployeeID: идентификатор сотрудника.
--  Имя сотрудника.
--  Идентификатор менеджера.
--  Название отдела, к которому он принадлежит.
--  Название роли, которую он занимает.
--  Название проектов, к которым он относится (если есть, конкатенированные в одном столбце).
--  Название задач, назначенных этому сотруднику (если есть, конкатенированные в одном столбце).
--  Общее количество задач, назначенных этому сотруднику.
--  Общее количество подчиненных у каждого сотрудника (не включая подчиненных их подчиненных).
--  Если у сотрудника нет назначенных проектов или задач, отобразить NULL.

-- Решение 2
WITH RECURSIVE employee_hierarchy AS (
    SELECT
        EmployeeID,
        Name,
        ManagerID,
        DepartmentID,
        RoleID
    FROM Employees
    WHERE EmployeeID = 1
    UNION ALL
    SELECT
        e.EmployeeID,
        e.Name,
        e.ManagerID,
        e.DepartmentID,
        e.RoleID
    FROM Employees e
    INNER JOIN employee_hierarchy eh ON e.ManagerID = eh.EmployeeID
),
subordinates_count AS (
    SELECT
        ManagerID,
        COUNT(*) AS TotalSubordinates
    FROM Employees
    WHERE ManagerID IN (SELECT EmployeeID FROM employee_hierarchy)
    GROUP BY ManagerID
)
SELECT
    eh.EmployeeID,
    eh.Name AS EmployeeName,
    eh.ManagerID,
    d.DepartmentName,
    r.RoleName,
    COALESCE(
        (SELECT STRING_AGG(p.ProjectName, ', ' ORDER BY p.ProjectName)
         FROM Projects p
         WHERE p.DepartmentID = eh.DepartmentID),
        NULL
    ) AS ProjectNames,
    COALESCE(
        (SELECT STRING_AGG(t.TaskName, ', ' ORDER BY t.TaskName)
         FROM Tasks t
         WHERE t.AssignedTo = eh.EmployeeID),
        NULL
    ) AS TaskNames,
    (SELECT COUNT(*) FROM Tasks t WHERE t.AssignedTo = eh.EmployeeID) AS TotalTasks,
    COALESCE(sc.TotalSubordinates, 0) AS TotalSubordinates
FROM employee_hierarchy eh
LEFT JOIN Departments d ON eh.DepartmentID = d.DepartmentID
LEFT JOIN Roles r ON eh.RoleID = r.RoleID
LEFT JOIN subordinates_count sc ON eh.EmployeeID = sc.ManagerID
ORDER BY eh.Name;
-- Задача 3
-- Найти всех сотрудников, которые занимают роль менеджера и имеют подчиненных (то есть число подчиненных больше 0).
-- Для каждого такого сотрудника вывести следующую информацию:
--  EmployeeID: идентификатор сотрудника.
--  Имя сотрудника.
--  Идентификатор менеджера.
--  Название отдела, к которому он принадлежит.
--  Название роли, которую он занимает.
--  Название проектов, к которым он относится (если есть, конкатенированные в одном столбце).
--  Название задач, назначенных этому сотруднику (если есть, конкатенированные в одном столбце).
--  Общее количество подчиненных у каждого сотрудника (включая их подчиненных).
--  Если у сотрудника нет назначенных проектов или задач, отобразить NULL.

-- Решение 3
WITH RECURSIVE manager_hierarchy_tree AS (
    SELECT
        e.EmployeeID,
        e.Name,
        e.ManagerID,
        e.DepartmentID,
        e.RoleID,
        e.EmployeeID AS RootManagerID
    FROM Employees e
    JOIN Roles r ON e.RoleID = r.RoleID
    WHERE r.RoleName = 'Менеджер'
    UNION ALL
    SELECT
        e.EmployeeID,
        e.Name,
        e.ManagerID,
        e.DepartmentID,
        e.RoleID,
        st.RootManagerID
    FROM Employees e
    INNER JOIN manager_hierarchy_tree st
        ON e.ManagerID = st.EmployeeID
),
total_subordinates_count AS (
    SELECT
        RootManagerID AS ManagerID,
        COUNT(*) AS TotalSubordinates
    FROM manager_hierarchy_tree
    WHERE EmployeeID != RootManagerID
    GROUP BY RootManagerID
)
SELECT DISTINCT
    e.EmployeeID,
    e.Name AS EmployeeName,
    e.ManagerID,
    d.DepartmentName,
    r.RoleName,
    COALESCE(
        (SELECT STRING_AGG(p.ProjectName, ', ' ORDER BY p.ProjectName)
         FROM Projects p
         WHERE p.DepartmentID = e.DepartmentID),
        NULL
    ) AS ProjectNames,
    COALESCE(
        (SELECT STRING_AGG(t.TaskName, ', ' ORDER BY t.TaskName)
         FROM Tasks t
         WHERE t.AssignedTo = e.EmployeeID),
        NULL
    ) AS TaskNames,
    COALESCE(tsc.TotalSubordinates, 0) AS TotalSubordinates
FROM Employees e
INNER JOIN total_subordinates_count tsc
    ON e.EmployeeID = tsc.ManagerID
LEFT JOIN Departments d
    ON e.DepartmentID = d.DepartmentID
LEFT JOIN Roles r
    ON e.RoleID = r.RoleID
    WHERE r.RoleName = 'Менеджер' AND tsc.TotalSubordinates > 0
ORDER BY e.Name;