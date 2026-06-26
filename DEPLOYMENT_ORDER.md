# SAP RAP Leave Management — Deployment Order

## Step-by-step in ADT (Eclipse with ABAP Dev Tools)

### 1. Database Tables
Create in SE11 or as Dictionary Objects in ADT:
- `ZEMPL_DB`   → db_tables/ZEMPL_DB.ddls
- `ZLEAVE_DB`  → db_tables/ZLEAVE_DB.ddls

Also create draft tables (auto-generated skeleton):
- `ZDRAFT_EMPL`  — same structure as ZEMPL_DB + draft admin fields
- `ZDRAFT_LEAVE` — same structure as ZLEAVE_DB + draft admin fields

### 2. Interface CDS Views (BO layer)
- `ZI_Employee`     → cds_views/ZI_Employee.ddls
- `ZI_LeaveRequest` → cds_views/ZI_LeaveRequest.ddls

### 3. Behavior Definition (Interface)
- `ZI_Employee.bdef` → behavior/ZI_Employee.bdef

### 4. Behavior Implementation Class
- `ZBP_I_EMPLOYEE` → implementation/zbp_i_employee.clas.abap
  (ADT auto-stubs this when you activate the bdef; paste method bodies in)

### 5. Projection CDS Views (UI layer)
- `ZC_Employee`     → cds_views/ZC_Employee.ddls
- `ZC_LeaveRequest` → cds_views/ZC_LeaveRequest.ddls

### 6. Projection Behavior Definition
- `ZC_Employee.bdef` → behavior/ZC_Employee.bdef

### 7. Metadata Extensions (UI annotations)
- `ZC_Employee.mext`     → cds_views/ZC_Employee.mext
- `ZC_LeaveRequest.mext` → cds_views/ZC_LeaveRequest.mext

### 8. Service Definition
- `ZUI_LeaveMgmt_O4` → service/ZUI_LeaveMgmt_O4.srvd

### 9. Service Binding
- `ZUI_LeaveMgmt_O4` → service/ZUI_LeaveMgmt_O4.srvb
  After activating: click "Publish" in ADT, then "Preview" to open Fiori Elements app.

---

## OData V4 Endpoints (after publish)

Base URL on BTP trial:
```
https://<your-trial-host>.abap.eu10.hana.ondemand.com/sap/opu/odata4/sap/zui_leavemgmt_o4/srvd/sap/zui_leavemgmt_o4/0001/
```

| Operation        | HTTP          | Path                                          |
|------------------|---------------|-----------------------------------------------|
| List employees   | GET           | /Employee                                     |
| Create employee  | POST          | /Employee                                     |
| Get employee     | GET           | /Employee('E001')                             |
| Update employee  | PATCH         | /Employee('E001')                             |
| Delete employee  | DELETE        | /Employee('E001')                             |
| List leaves      | GET           | /Employee('E001')/_LeaveRequests              |
| Create leave     | POST          | /Employee('E001')/_LeaveRequests              |
| Approve leave    | POST (action) | /LeaveRequest('L001')/ApproveLeave            |
| Reject leave     | POST (action) | /LeaveRequest('L001')/RejectLeave             |

---

## Key RAP Concepts Demonstrated

| Concept                  | Where                                      |
|--------------------------|--------------------------------------------|
| Managed scenario         | bdef — `managed implementation in class`   |
| Draft handling           | bdef — `with draft`, draft tables          |
| Parent-child composition | ZI_Employee → ZI_LeaveRequest              |
| Determination            | CalculateTotalDays, SetInitialStatus       |
| Validation               | ValidateDateRange, ValidateLeaveType       |
| Instance-based features  | ApproveLeave/RejectLeave disabled when not PENDING |
| Projection layer         | ZC_ views with `provider contract`         |
| Metadata extensions      | UI annotations decoupled from BO layer     |
| OData V4 binding         | srvd + srvb                                |
