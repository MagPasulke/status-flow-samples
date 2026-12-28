CLASS zcl_sample_check_op DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_serializable_object.
    INTERFACES if_bgmc_operation.
    INTERFACES if_bgmc_op_single.

    CLASS-METHODS start
      IMPORTING sample_uuid TYPE sysuuid_x16
      RAISING   cx_bgmc.

    METHODS constructor
      IMPORTING sample_uuid TYPE sysuuid_x16.

  PROTECTED SECTION.
  PRIVATE SECTION.
      DATA sample_uuid TYPE sysuuid_x16.

    METHODS perform_check
      RETURNING VALUE(is_ok) TYPE abap_bool.
ENDCLASS.



CLASS zcl_sample_check_op IMPLEMENTATION.


  METHOD start.
    " Call only from save_modified (late save phase)
    cl_bgmc_process_factory=>get_default( )->create(
      )->set_name( |Check sample { sample_uuid }|
      )->set_operation( NEW zcl_sample_check_op( sample_uuid )
      )->save_for_execution( ).
  ENDMETHOD.

  METHOD constructor.
    me->sample_uuid = sample_uuid.
  ENDMETHOD.

  METHOD if_bgmc_op_single~execute.
    DATA failed   TYPE RESPONSE FOR FAILED EARLY zr_sample.
    " TODO: variable is assigned but never used (ABAP cleaner)
    DATA reported TYPE RESPONSE FOR REPORTED EARLY zr_sample.
    DATA check_ok TYPE abap_bool.

    TRY.

        check_ok = perform_check( ).

      CATCH cx_root. "ok for a sample

        "maybe write a log
        check_ok = abap_false.
    ENDTRY.

    IF check_ok = abap_true.
      MODIFY ENTITIES OF zr_sample
             ENTITY Sample
             EXECUTE setChecked
             FROM VALUE #( ( %is_draft       = if_abap_behv=>mk-off
                             %key-SampleUUID = sample_uuid ) )
             FAILED failed
             REPORTED reported.
    ELSE.
      MODIFY ENTITIES OF zr_sample
             ENTITY Sample
             EXECUTE setNeedsCorrection
             FROM VALUE #( ( %is_draft       = if_abap_behv=>mk-off
                             %key-SampleUUID = sample_uuid ) )
             FAILED failed
             REPORTED reported.
    ENDIF.

    IF failed-sample IS NOT INITIAL.
      IF failed-sample[ 1 ]-%fail-cause = if_abap_behv=>cause-locked.

        "if locked, maybe worth a retry?!
        RAISE EXCEPTION NEW cx_bgmc_operation( retry_settings = VALUE #( do_retry   = abap_true
                                                                         delay_time = 30 ) ).
      ENDIF.
      " Permanent error :/
      " --> log it; a watchdog could analyze and set 'NeedsCorrection' later
    ENDIF.
  ENDMETHOD.

  METHOD perform_check.
    " Placeholder for the actual check (CAP sample: wait 10 seconds)
    WAIT UP TO 10 SECONDS.
    is_ok = abap_true.
  ENDMETHOD.

ENDCLASS.
