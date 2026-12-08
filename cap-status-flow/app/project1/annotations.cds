using StatusFlowService as service from '../../srv/sample';
annotate service with @Common.WebSocketBaseURL: '/ws/status-flow';

annotate service.Sample with @(

    Common.SideEffects #checked  : {
        SourceEvents     : ['checked'],
        TargetProperties: ['Status'],
    },

    UI.FieldGroup #GeneratedGroup: {
        $Type: 'UI.FieldGroupType',
        Data : [{
            $Type: 'UI.DataField',
            Label: 'Status',
            Value: Status,
        }, ],
    },

    UI.Facets                    : [{
        $Type : 'UI.ReferenceFacet',
        ID    : 'GeneratedFacet1',
        Label : 'General Information',
        Target: '@UI.FieldGroup#GeneratedGroup',
    }, ],

    UI.LineItem                  : [{
        $Type: 'UI.DataField',
        Label: 'Status',
        Value: Status,
    }, ]
);
