CLASS zcl_sample_fill_status DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_sample_fill_status IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA codes TYPE STANDARD TABLE OF zsamplestatuscode WITH EMPTY KEY.

    codes = VALUE #(
      ( Code = 'N'  Description = 'New'              Criticality = 0 )
      ( Code = 'C'  Description = 'Checking'         Criticality = 2 )
      ( Code = 'CD' Description = 'Checked'          Criticality = 3 )
      ( Code = 'NC' Description = 'Needs Correction' Criticality = 1 ) ).

    MODIFY zsamplestatuscode FROM TABLE @codes.
    out->write( |{ sy-dbcnt } status values created| ).
  ENDMETHOD.
ENDCLASS.
