namespace magpasulke.demo;

using { managed, cuid } from '@sap/cds/common';
aspect primary : managed, cuid {}

entity Sample : primary {
  @readonly Status: StatusCode default #New;
}

type StatusCode : String enum {
  New = 'N';
  Checking   = 'C';
  Checked     = 'CD';
  NeedsCorrection = 'NC';
};