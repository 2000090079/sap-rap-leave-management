# 🏢 SAP RAP Leave Management System

A modern **Employee Leave Management** application built on the **ABAP RESTful Application Programming Model (RAP)** — the current standard for enterprise SAP development on **SAP BTP ABAP Environment**.

> ✅ No legacy ABAP reports. No classic Dynpro screens. Pure modern RAP with OData V4 + Fiori Elements.

---

## 🚀 Tech Stack

| Layer | Technology |
|-------|-----------|
| 🗄️ Database | SAP HANA Transparent Tables |
| 📐 Data Model | Core Data Services (CDS) Views |
| ⚙️ Business Logic | RAP Behavior Definition + ABAP Implementation Class |
| 🌐 API | OData V4 Service (auto-generated) |
| 🎨 Frontend | SAP Fiori Elements (auto-generated, zero frontend code) |
| ☁️ Platform | SAP BTP ABAP Environment (Trial) |

---

## 📁 Project Structure

```
sap-rap-leave-management/
│
├── 📂 db_tables/
│   ├── ZEMPL_DB.ddls          # Employee master table
│   └── ZLEAVE_DB.ddls         # Leave request table
│
├── 📂 cds_views/
│   ├── ZI_Employee.ddls        # BO interface view (root entity)
│   ├── ZI_LeaveRequest.ddls    # BO interface view (child entity)
│   ├── ZC_Employee.ddls        # Projection/consumption view
│   ├── ZC_LeaveRequest.ddls    # Projection/consumption view
│   ├── ZC_Employee.mext        # UI metadata extension
│   └── ZC_LeaveRequest.mext    # UI metadata extension
│
├── 📂 behavior/
│   ├── ZI_Employee.bdef        # Interface behavior definition (CRUD + actions)
│   └── ZC_Employee.bdef        # Projection behavior definition
│
├── 📂 implementation/
│   └── zbp_i_employee.clas.abap  # ABAP behavior implementation class
│
├── 📂 service/
│   ├── ZUI_LeaveMgmt_O4.srvd  # OData V4 service definition
│   └── ZUI_LeaveMgmt_O4.srvb  # OData V4 service binding (UI)
│
└── 📄 DEPLOYMENT_ORDER.md      # Step-by-step ADT deployment guide
```

---

## ✨ Features

### 👤 Employee Management
- Create, read, update, delete employee records
- Fields: Employee ID, First/Last Name, Email, Department, Hire Date
- ✅ Email validation — must contain `@`
- 🔒 Optimistic locking via ETag

### 📋 Leave Request Management
- Create leave requests linked to an employee (parent-child composition)
- Leave types: `ANNUAL` | `SICK` | `UNPAID`
- ✅ Date range validation — end date must be ≥ start date
- ✅ Leave type validation — only allowed values accepted
- 🔢 Auto-calculation of total days from start/end date (Determination)
- 🟡 Status auto-set to `PENDING` on creation (Determination)

### ⚡ Actions
| Action | Description | Available When |
|--------|-------------|----------------|
| ✅ Approve Leave | Sets status to `APPROVED` | Status = PENDING |
| ❌ Reject Leave | Sets status to `REJECTED` | Status = PENDING |

> Actions are **instance-feature controlled** — buttons are automatically disabled once a request is no longer pending.

### 📝 Draft Handling
- Full **draft** support — users can save incomplete records and resume later
- Separate draft tables (`ZDRAFT_EMPL`, `ZDRAFT_LEAVE`) prevent dirty data in active tables

---

## 🏗️ RAP Architecture

```
┌─────────────────────────────────────────────┐
│              Fiori Elements UI               │
│         (auto-generated, zero code)          │
└──────────────────┬──────────────────────────┘
                   │ OData V4
┌──────────────────▼──────────────────────────┐
│         Service Binding (srvb)               │
│         Service Definition (srvd)            │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│     Projection Layer (ZC_ views + bdef)      │
│     Metadata Extensions (.mext)              │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│      BO Interface Layer (ZI_ views + bdef)   │
│      Behavior Implementation Class (ZBP_)    │
│                                              │
│  • Validations   • Determinations            │
│  • Actions       • Instance Features         │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│           SAP HANA Database                  │
│     ZEMPL_DB  │  ZLEAVE_DB                  │
└─────────────────────────────────────────────┘
```

---

## 🔌 OData V4 API Endpoints

Base URL:
```
https://<your-trial-host>.abap.eu10.hana.ondemand.com/sap/opu/odata4/sap/zui_leavemgmt_o4/srvd/sap/zui_leavemgmt_o4/0001/
```

| Operation | Method | Endpoint |
|-----------|--------|----------|
| List all employees | `GET` | `/Employee` |
| Get one employee | `GET` | `/Employee('E001')` |
| Create employee | `POST` | `/Employee` |
| Update employee | `PATCH` | `/Employee('E001')` |
| Delete employee | `DELETE` | `/Employee('E001')` |
| List leave requests | `GET` | `/Employee('E001')/_LeaveRequests` |
| Create leave request | `POST` | `/Employee('E001')/_LeaveRequests` |
| Approve leave | `POST` | `/LeaveRequest('L001')/ApproveLeave` |
| Reject leave | `POST` | `/LeaveRequest('L001')/RejectLeave` |

---

## 🛠️ Setup & Deployment

### Prerequisites
- 🆓 [SAP BTP Trial Account](https://www.sap.com/products/technology-platform/trial.html) with ABAP Environment provisioned
- 🔭 [Eclipse IDE](https://www.eclipse.org/) with [ABAP Development Tools (ADT)](https://tools.hana.ondemand.com/latest) installed

### Deployment Steps

Follow **[DEPLOYMENT_ORDER.md](./DEPLOYMENT_ORDER.md)** for the full step-by-step guide.

**Quick summary:**
1. Create database tables in ADT
2. Create CDS interface views (`ZI_*`)
3. Activate behavior definition → ADT stubs the implementation class
4. Paste implementation code into the class
5. Create projection views (`ZC_*`) and metadata extensions
6. Create service definition + service binding
7. Click **Publish** in the service binding → click **Preview** → 🎉

---

## 💡 Key RAP Concepts Demonstrated

| Concept | Implementation |
|---------|---------------|
| **Managed Scenario** | `managed implementation in class` — SAP handles boilerplate CRUD |
| **Draft Handling** | `with draft` in bdef + separate draft tables |
| **Composition** | Employee (root) → LeaveRequest (child) |
| **Determination** | Auto-calculate days, auto-set PENDING status |
| **Validation** | Email format, date range, leave type — block save on error |
| **Custom Action** | ApproveLeave / RejectLeave with result parameter |
| **Instance Features** | Dynamically enable/disable actions per record state |
| **Projection Layer** | Clean separation of BO logic from UI concerns |
| **Metadata Extension** | UI annotations isolated from business object layer |
| **OData V4** | Auto-exposed via service definition + binding |

---

## 📸 What You Get (Zero Frontend Code)

After publishing the service binding, SAP Fiori Elements auto-generates:
- 📋 **List Report** — searchable, sortable employee table with leave request counts
- 📄 **Object Page** — employee detail with embedded leave request table
- ✅ **Action Buttons** — Approve / Reject wired up automatically from annotations
- 📝 **Draft-enabled forms** — save drafts, resume later, no data loss

---

## 📄 License

MIT — free to use, modify, and learn from.
