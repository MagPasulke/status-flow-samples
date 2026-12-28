@EndUserText.label: 'Status Code List'
@ClientHandling.type: #CLIENT_DEPENDENT
@AbapCatalog.deliveryClass: #CUSTOMIZING_DATA
@AccessControl.authorizationCheck: #NOT_REQUIRED
define table entity ZSampleStatusCode
{
  key Code        : ZSampleStatus;
      Description : abap.char(40);
      Criticality : abap.int1;
}
