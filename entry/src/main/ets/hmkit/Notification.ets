import { notificationManager } from '@kit.NotificationKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { common } from '@kit.AbilityKit';
import {NotificationModel} from '../dataModel/NotificationModel';
const TAG: string = '[PublishOperation]';
const DOMAIN_NUMBER: number = 0xFF00;
class Notification{

  getBaseNotification(notice:NotificationModel){

    // publish回调
    let publishCallback = (err: BusinessError): void => {
      if (err) {
        console.error(`Failed to publish notification. Code is ${err.code}, message is ${err.message}`);
      } else {
        console.info(`Succeeded in publishing notification.`);
      }
    }
    let badgeNumber = notice.badgeNumber;
    notificationManager.setBadgeNumber(badgeNumber, publishCallback);
    // 通知Request对象
    let notificationRequest: notificationManager.NotificationRequest = {
      id: notice.id,
      content: {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: {
          title: String(notice.title),
          text: String(notice.text),
          additionalText: notice.additionalText
        }
      }
    };
    notificationManager.publish(notificationRequest, publishCallback);
  }
  requestNotificationPermission(context:common.UIAbilityContext){

    notificationManager.isNotificationEnabled().then((data: boolean) => {
      hilog.info(DOMAIN_NUMBER, TAG, "isNotificationEnabled success, data: " + JSON.stringify(data));
      if(!data){
        notificationManager.requestEnableNotification(context).then(() => {
          hilog.info(DOMAIN_NUMBER, TAG, `[ANS] requestEnableNotification success`);
        }).catch((err : BusinessError) => {
          if(1600004 == err.code){
            hilog.error(DOMAIN_NUMBER, TAG, `[ANS] requestEnableNotification refused, code is ${err.code}, message is ${err.message}`);
          } else {
            hilog.error(DOMAIN_NUMBER, TAG, `[ANS] requestEnableNotification failed, code is ${err.code}, message is ${err.message}`);
          }
        });
      }
    }).catch((err : BusinessError) => {
      hilog.error(DOMAIN_NUMBER, TAG, `isNotificationEnabled fail, code is ${err.code}, message is ${err.message}`);
    });
  }
}
export default new Notification();