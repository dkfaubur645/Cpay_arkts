import { image } from '@kit.ImageKit';

export  class NotificationModel{
  id:number;
  title:ResourceStr;
  text:ResourceStr;
  badgeNumber:number;
  additionalText?:string;
  lockscreenPicture?:image.PixelMap;
  longText?:string;
  briefText?:string;
  expandedTitle?:string;

  constructor(id:number,title:ResourceStr,text:ResourceStr,badgeNumber:number=0) {
    this.id=id;
    this.title=title;
    this.text=text;
    this.badgeNumber=badgeNumber;
  }
  getType(item: number): string {
    switch (item) {
      case 1:
        return "系统通知";
      case 2:
        return "互动通知";
      case 3:
        return "活动通知";
      default:
        return "未知类型";
    }
  }
}