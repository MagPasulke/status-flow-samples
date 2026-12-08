import cds from '@sap/cds';
import { Sample } from '#cds-models/StatusFlowService';
import { StatusCode } from '#cds-models/magpasulke/demo';

const log = cds.log('status-flow');

export default class StatusFlowService extends cds.ApplicationService {
    async init(): Promise<void> {
        const queued = cds.queued(this);

        this.on('check', Sample, async (req) => {
            const { ID } = req.params[0];

            await queued.send('performCheck', { ID });
        });

        this.on('performCheck', async msg => {
            const { ID } = msg.data;
            await performCheck(ID);
            await UPDATE(Sample).set({ Status: StatusCode.Checked }).where({ ID });
        });

        this.after('performCheck/#succeeded', async (_, msg) => {
            const { ID } = msg.data;
            await this.emit('checked', { sideEffectSource: `/Sample(${ID})` });
        });

        this.after('performCheck/#failed', async (error, msg) => {
            log.error('Check failed', { ID: msg.data.ID, error });
            await UPDATE(Sample).set({ Status: StatusCode.NeedsCorrection }).where({ ID: msg.data.ID });
        });

        await super.init();
    }
}

async function performCheck(ID: string): Promise<void> {
    // Replace this delay with the actual backend check.
    await new Promise(resolve => setTimeout(resolve, 10000));
    log.info('Check completed', { ID });
}