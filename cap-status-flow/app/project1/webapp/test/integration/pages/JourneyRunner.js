sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"project1/test/integration/pages/SampleList.gen",
	"project1/test/integration/pages/SampleObjectPage.gen"
], function (JourneyRunner, SampleListGenerated, SampleObjectPageGenerated) {
    'use strict';

    const runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('project1') + '/test/flpSandbox.html#project1-tile',
        pages: {
			onTheSampleListGenerated: SampleListGenerated,
			onTheSampleObjectPageGenerated: SampleObjectPageGenerated
        },
        async: true
    });

    return runner;
});

