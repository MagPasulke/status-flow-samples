@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Project for Sample'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZC_SAMPLE  
provider contract transactional_query
  as projection on ZR_Sample
{
  key SampleUUID,
      @ObjectModel.text.element: [ 'StatusText' ]
      Status,
      _StatusCode.Description as StatusText,
      _StatusCode.Criticality as StatusCriticality,
      LocalCreatedBy,
      LocalCreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,

      _StatusCode
}
