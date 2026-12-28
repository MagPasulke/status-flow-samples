CLASS zbp_r_sample DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF zr_sample.
  PUBLIC SECTION.
    CONSTANTS:
      BEGIN OF status,
        new              TYPE zsamplestatus VALUE 'N',
        checking         TYPE zsamplestatus VALUE 'C',
        checked          TYPE zsamplestatus VALUE 'CD',
        needs_correction TYPE zsamplestatus VALUE 'NC',
      END OF status.
ENDCLASS.

CLASS zbp_r_sample IMPLEMENTATION.
ENDCLASS.
