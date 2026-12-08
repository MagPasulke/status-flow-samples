using {magpasulke.demo as demo} from '../db/schema';

@ws
@odata
@requires: 'authenticated-user'
service StatusFlowService {
  entity Sample as projection on demo.Sample
    actions {
      action check();
      action reset();
    };

  event checked { sideEffectSource : String; };
}

annotate StatusFlowService.Sample with @flow.status: Status actions {
  check                                @from       : [ #New]  @to: #Checking;
  reset                                @from       : [
    #NeedsCorrection,
    #Checked
  ]                                                           @to: #New;
}
