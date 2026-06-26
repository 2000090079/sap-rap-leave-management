CLASS zbp_i_employee DEFINITION
  PUBLIC
  ABSTRACT
  FINAL
  FOR BEHAVIOR OF zi_employee.

ENDCLASS.

CLASS zbp_i_employee IMPLEMENTATION.
ENDCLASS.


"-- LOCAL CLASS: Handler for Employee entity --"
CLASS lhc_employee DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING REQUEST requested_authorizations FOR Employee
        RESULT    result,

      set_default_status FOR DETERMINE ON MODIFY
        IMPORTING keys FOR Employee~SetDefaultStatus,

      validate_email FOR VALIDATE ON SAVE
        IMPORTING keys FOR Employee~ValidateEmail.
ENDCLASS.

CLASS lhc_employee IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Grant full access on trial — in production, check authorization objects
    result-%create = if_abap_behv=>auth-allowed.
    result-%update = if_abap_behv=>auth-allowed.
    result-%delete = if_abap_behv=>auth-allowed.
  ENDMETHOD.

  METHOD set_default_status.
    " No status field on Employee — placeholder for future extension
  ENDMETHOD.

  METHOD validate_email.
    READ ENTITIES OF zi_employee IN LOCAL MODE
      ENTITY Employee
        FIELDS ( Email )
        WITH CORRESPONDING #( keys )
      RESULT DATA(employees).

    LOOP AT employees INTO DATA(employee).
      IF employee-Email IS INITIAL OR NOT employee-Email CS '@'.
        APPEND VALUE #(
          %tky        = employee-%tky
          %state_area = 'VALIDATE_EMAIL'
        ) TO reported-employee.

        APPEND VALUE #(
          %tky = employee-%tky
        ) TO failed-employee.

        APPEND VALUE #(
          %tky        = employee-%tky
          %state_area = 'VALIDATE_EMAIL'
          %msg        = new_message_with_text(
                          severity = if_abap_behv_message=>severity-error
                          text     = 'Email must be a valid address containing @'
                        )
        ) TO reported-employee.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


"-- LOCAL CLASS: Handler for LeaveRequest entity --"
CLASS lhc_leaverequest DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      calculate_total_days FOR DETERMINE ON MODIFY
        IMPORTING keys FOR LeaveRequest~CalculateTotalDays,

      set_initial_status FOR DETERMINE ON MODIFY
        IMPORTING keys FOR LeaveRequest~SetInitialStatus,

      validate_date_range FOR VALIDATE ON SAVE
        IMPORTING keys FOR LeaveRequest~ValidateDateRange,

      validate_leave_type FOR VALIDATE ON SAVE
        IMPORTING keys FOR LeaveRequest~ValidateLeaveType,

      approve_leave FOR MODIFY
        IMPORTING keys FOR ACTION LeaveRequest~ApproveLeave RESULT result,

      reject_leave FOR MODIFY
        IMPORTING keys FOR ACTION LeaveRequest~RejectLeave RESULT result,

      get_instance_features FOR INSTANCE FEATURES
        IMPORTING keys    REQUEST requested_features FOR LeaveRequest
        RESULT    result.
ENDCLASS.

CLASS lhc_leaverequest IMPLEMENTATION.

  METHOD calculate_total_days.
    READ ENTITIES OF zi_employee IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( StartDate EndDate )
        WITH CORRESPONDING #( keys )
      RESULT DATA(leave_requests).

    DATA updates TYPE TABLE FOR UPDATE zi_employee\\LeaveRequest.

    LOOP AT leave_requests INTO DATA(lr).
      IF lr-StartDate IS NOT INITIAL AND lr-EndDate IS NOT INITIAL
         AND lr-EndDate >= lr-StartDate.
        DATA(days) = lr-EndDate - lr-StartDate + 1.
        APPEND VALUE #(
          %tky       = lr-%tky
          TotalDays  = days
          %control-TotalDays = if_abap_behv=>mk-on
        ) TO updates.
      ENDIF.
    ENDLOOP.

    MODIFY ENTITIES OF zi_employee IN LOCAL MODE
      ENTITY LeaveRequest UPDATE FIELDS ( TotalDays ) WITH updates
      REPORTED DATA(reported_upd)
      FAILED   DATA(failed_upd).
  ENDMETHOD.

  METHOD set_initial_status.
    READ ENTITIES OF zi_employee IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(leave_requests).

    DATA updates TYPE TABLE FOR UPDATE zi_employee\\LeaveRequest.

    LOOP AT leave_requests INTO DATA(lr).
      IF lr-Status IS INITIAL.
        APPEND VALUE #(
          %tky           = lr-%tky
          Status         = 'PENDING'
          %control-Status = if_abap_behv=>mk-on
        ) TO updates.
      ENDIF.
    ENDLOOP.

    MODIFY ENTITIES OF zi_employee IN LOCAL MODE
      ENTITY LeaveRequest UPDATE FIELDS ( Status ) WITH updates
      REPORTED DATA(reported_upd)
      FAILED   DATA(failed_upd).
  ENDMETHOD.

  METHOD validate_date_range.
    READ ENTITIES OF zi_employee IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( StartDate EndDate )
        WITH CORRESPONDING #( keys )
      RESULT DATA(leave_requests).

    LOOP AT leave_requests INTO DATA(lr).
      IF lr-StartDate IS INITIAL OR lr-EndDate IS INITIAL.
        APPEND VALUE #( %tky = lr-%tky ) TO failed-leaverequest.
        APPEND VALUE #(
          %tky        = lr-%tky
          %state_area = 'VALIDATE_DATES'
          %msg        = new_message_with_text(
                          severity = if_abap_behv_message=>severity-error
                          text     = 'Start date and end date are required'
                        )
        ) TO reported-leaverequest.
      ELSEIF lr-EndDate < lr-StartDate.
        APPEND VALUE #( %tky = lr-%tky ) TO failed-leaverequest.
        APPEND VALUE #(
          %tky        = lr-%tky
          %state_area = 'VALIDATE_DATES'
          %msg        = new_message_with_text(
                          severity = if_abap_behv_message=>severity-error
                          text     = 'End date must be on or after start date'
                        )
        ) TO reported-leaverequest.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD validate_leave_type.
    DATA(valid_types) = VALUE string_table( ( `ANNUAL` ) ( `SICK` ) ( `UNPAID` ) ).

    READ ENTITIES OF zi_employee IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( LeaveType )
        WITH CORRESPONDING #( keys )
      RESULT DATA(leave_requests).

    LOOP AT leave_requests INTO DATA(lr).
      IF NOT line_exists( valid_types[ table_line = lr-LeaveType ] ).
        APPEND VALUE #( %tky = lr-%tky ) TO failed-leaverequest.
        APPEND VALUE #(
          %tky        = lr-%tky
          %state_area = 'VALIDATE_TYPE'
          %msg        = new_message_with_text(
                          severity = if_abap_behv_message=>severity-error
                          text     = 'Leave type must be ANNUAL, SICK, or UNPAID'
                        )
        ) TO reported-leaverequest.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD approve_leave.
    MODIFY ENTITIES OF zi_employee IN LOCAL MODE
      ENTITY LeaveRequest
        UPDATE FIELDS ( Status )
        WITH VALUE #( FOR key IN keys (
          %tky           = key-%tky
          Status         = 'APPROVED'
          %control-Status = if_abap_behv=>mk-on
        ) )
      FAILED   DATA(failed_upd)
      REPORTED DATA(reported_upd).

    READ ENTITIES OF zi_employee IN LOCAL MODE
      ENTITY LeaveRequest ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(leave_requests).

    result = VALUE #( FOR lr IN leave_requests (
      %tky   = lr-%tky
      %param = lr
    ) ).
  ENDMETHOD.

  METHOD reject_leave.
    MODIFY ENTITIES OF zi_employee IN LOCAL MODE
      ENTITY LeaveRequest
        UPDATE FIELDS ( Status )
        WITH VALUE #( FOR key IN keys (
          %tky           = key-%tky
          Status         = 'REJECTED'
          %control-Status = if_abap_behv=>mk-on
        ) )
      FAILED   DATA(failed_upd)
      REPORTED DATA(reported_upd).

    READ ENTITIES OF zi_employee IN LOCAL MODE
      ENTITY LeaveRequest ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(leave_requests).

    result = VALUE #( FOR lr IN leave_requests (
      %tky   = lr-%tky
      %param = lr
    ) ).
  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zi_employee IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(leave_requests)
      FAILED DATA(failed_read).

    result = VALUE #( FOR lr IN leave_requests (
      %tky              = lr-%tky
      %action-ApproveLeave = COND #( WHEN lr-Status = 'PENDING'
                                     THEN if_abap_behv=>fc-o-enabled
                                     ELSE if_abap_behv=>fc-o-disabled )
      %action-RejectLeave  = COND #( WHEN lr-Status = 'PENDING'
                                     THEN if_abap_behv=>fc-o-enabled
                                     ELSE if_abap_behv=>fc-o-disabled )
    ) ).
  ENDMETHOD.

ENDCLASS.
