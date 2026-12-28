CLASS lhc_Sample DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Sample RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Sample RESULT result.

    METHODS check FOR MODIFY
      IMPORTING keys FOR ACTION Sample~check RESULT result.

    METHODS reset FOR MODIFY
      IMPORTING keys FOR ACTION Sample~reset RESULT result.

    METHODS setChecked FOR MODIFY
      IMPORTING keys FOR ACTION Sample~setChecked.

    METHODS setNeedsCorrection FOR MODIFY
      IMPORTING keys FOR ACTION Sample~setNeedsCorrection.

    METHODS setInitialStatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Sample~setInitialStatus.

ENDCLASS.

CLASS lhc_Sample IMPLEMENTATION.

  METHOD get_instance_features.

    READ ENTITIES OF ZR_Sample IN LOCAL MODE
        ENTITY Sample
        FIELDS ( Status ) WITH CORRESPONDING #( keys )
        RESULT DATA(samples)
        FAILED failed.

    result = VALUE #( FOR s IN samples
  ( %tky = s-%tky

    " check: only from New, only on the active instance
    %action-check = COND #(
      WHEN s-Status = zbp_r_sample=>status-new
       AND s-%is_draft = if_abap_behv=>mk-off
      THEN if_abap_behv=>fc-o-enabled
      ELSE if_abap_behv=>fc-o-disabled )

    " reset: only from Checked or NeedsCorrection
    %action-reset = COND #(
      WHEN ( s-Status = zbp_r_sample=>status-checked
          OR s-Status = zbp_r_sample=>status-needs_correction )
       AND s-%is_draft = if_abap_behv=>mk-off
      THEN if_abap_behv=>fc-o-enabled
      ELSE if_abap_behv=>fc-o-disabled )

    " internal transitions: only from Checking
    %action-setChecked = COND #(
      WHEN s-Status = zbp_r_sample=>status-checking
      THEN if_abap_behv=>fc-o-enabled
      ELSE if_abap_behv=>fc-o-disabled )
    %action-setNeedsCorrection = COND #(
      WHEN s-Status = zbp_r_sample=>status-checking
      THEN if_abap_behv=>fc-o-enabled
      ELSE if_abap_behv=>fc-o-disabled )

    " no edit draft while the check is running
    %action-Edit = COND #(
      WHEN s-Status = zbp_r_sample=>status-checking
      THEN if_abap_behv=>fc-o-disabled
      ELSE if_abap_behv=>fc-o-enabled ) ) ).

  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD check.

    MODIFY ENTITIES OF zr_sample IN LOCAL MODE
        ENTITY Sample
        UPDATE FIELDS ( Status )
            WITH VALUE #( FOR key IN keys ( %tky = key-%tky Status = zbp_r_sample=>status-checking ) ).

    READ ENTITIES OF zr_sample IN LOCAL MODE
        ENTITY Sample
            ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(samples).

    result = VALUE #( FOR sample IN samples ( %tky = sample-%tky %param = sample ) ).

  ENDMETHOD.

  METHOD reset.

    MODIFY ENTITIES OF zr_sample IN LOCAL MODE
        ENTITY Sample
        UPDATE FIELDS ( Status )
            WITH VALUE #( FOR key IN keys ( %tky = key-%tky Status = zbp_r_sample=>status-new  ) ).

    READ ENTITIES OF zr_sample IN LOCAL MODE
        ENTITY Sample
            ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(samples).

    result = VALUE #( FOR s IN samples ( %tky = s-%tky  %param = s ) ).

  ENDMETHOD.

  METHOD setChecked.
  " Checking -> Checked (called by the bgPF process only)
    MODIFY ENTITIES OF zr_sample IN LOCAL MODE
        ENTITY Sample
        UPDATE FIELDS ( Status )
            WITH VALUE #( FOR key in keys ( %tky = key-%tky Status = zbp_r_sample=>status-checked ) ).

  ENDMETHOD.

  METHOD setNeedsCorrection.
    " Checking -> NeedsCorrection (called by the bgPF process only)
    MODIFY ENTITIES OF zr_sample IN LOCAL MODE
        ENTITY Sample
        UPDATE FIELDS ( Status )
            WITH VALUE #( FOR key in keys ( %tky = key-%tky Status = zbp_r_sample=>status-needs_correction ) ).
  ENDMETHOD.

  METHOD setInitialStatus.

    READ ENTITIES OF ZR_Sample IN LOCAL MODE
   ENTITY Sample
   FIELDS ( Status ) WITH CORRESPONDING #( keys )
   RESULT DATA(samples).


    DELETE samples WHERE status IS NOT INITIAL.
    IF samples IS INITIAL.
      RETURN.
    ENDIF.

    MODIFY ENTITIES OF zr_sample IN LOCAL MODE
     ENTITY Sample
     UPDATE FIELDS ( Status )
     WITH VALUE #( FOR s IN samples ( %tky = s-%tky Status = zbp_r_sample=>status-new  ) ).

  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZR_SAMPLE DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZR_SAMPLE IMPLEMENTATION.
  METHOD save_modified.
    DATA events TYPE TABLE FOR EVENT zr_sample~statusChanged.

    LOOP AT update-sample ASSIGNING FIELD-SYMBOL(<sample>)
         WHERE %control-status = if_abap_behv=>mk-on.

      CASE <sample>-Status.

        WHEN zbp_r_sample=>status-checking.
          TRY.
              zcl_sample_check_op=>start( <sample>-SampleUUID ).

            CATCH cx_bgmc INTO DATA(bgmc_error).
              APPEND VALUE #( SampleUUID = <sample>-SampleUUID
                              %msg       = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                                  text     = bgmc_error->get_text( ) ) )
                     TO reported-sample.

          ENDTRY.

        WHEN zbp_r_sample=>status-checked
            OR zbp_r_sample=>status-needs_correction.
          APPEND CORRESPONDING #( <sample> ) TO events.

      ENDCASE.

      IF events IS NOT INITIAL.
        RAISE ENTITY EVENT zr_sample~statusChanged FROM events.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
