
import { AAID, pushService } from '@kit.PushKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

class PushHm{
  private  tag:string="PushToken"
  async getToken(): Promise<string>{
    try {
      const pushToken: string = await pushService.getToken();
      hilog.info(0x0000, this.tag, 'Succeeded in getting push token');
      return pushToken
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(0x0000, this.tag, 'Failed to get push token: %{public}d %{public}s', e.code, e.message);
      return "";
    }
  }
  async myDeletePushToken() {
    try {
      await pushService.deleteToken();
      hilog.info(0x0000, this.tag, 'Succeeded in deleting push token');
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(0x0000, this.tag, 'Failed to delete push token: %{public}d %{public}s', e.code, e.message);
    }
  }
  getAAID(){

    try {
      AAID.getAAID().then((data: string) => {
        hilog.info(0x0000, this.tag, 'Succeeded in getting AAID');
      }).catch((err: BusinessError) => {
        hilog.error(0x0000, this.tag, 'Failed to get AAID: %{public}d %{public}s', err.code, err.message);
      });
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(0x0000, this.tag, 'Failed to get AAID: %{public}d %{public}s', e.code, e.message);
    }
  }
}

export default new PushHm();