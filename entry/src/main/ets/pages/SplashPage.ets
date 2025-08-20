import { router } from '@kit.ArkUI';
import comm from "../comm/Common";
import { Logger } from '../utils/Logger';
import loginModel from "../dataModel/LoginModel";
import dataPreference from "../storage/DataPreferences";
import AuthRequest from '../auth/AuthRequst';
import { PersonModel } from '../dataModel/PersonModel'
import UserSessionManager from '../auth/UserSessionManager';

@Entry
@Component
struct SplashPage{
  private logger=new Logger("SplashPage");
@State timer:number=20;
@State routerStatus:boolean=false;
@State accessTokenStatus:boolean=false;
@State isLoading:boolean=false;
@Builder
  loadingBuilder() {
    if (this.isLoading) {
      Column() {
        LoadingProgress()
          .color(Color.Black)
          .width(90).height(90)
        Text("loading")
          .fontSize(16)
          .fontColor(Color.Black)
          .margin({
            bottom: "2vp"
          })
      }

    }
  }
   aboutToAppear(): void {
     dataPreference.preferenceInit(getContext(this),comm.LoginSuccessDataName);

   }
  build() {
  Column(){
    Row() {
      Flex({ justifyContent: FlexAlign.Center }) {
        Blank()
          .backgroundColor($r("app.color.icon_type"))
          .height("466px").width("466px")
        Image($r("app.media.watch"))
          .width('466px').height("466px").margin({top:"12vp"})
          .backgroundColor($r("app.color.black_background"))

        Blank()
          .backgroundColor($r("app.color.icon_type"))
          .height("466px").width("466px")
      }
      .width('100%')
    }
    .height('100%')
    this.loadingBuilder()
     }
  }

  onPageShow() {
    setTimeout(async () => {
     await this.checkSkipPage()
    }, 3000);
    this.isLoading=false;
  }

  async checkSkipPage() {
     this.logger.debug("执行定时任务：")
     try {
       let getAccessData = dataPreference.getData(comm.loginSuccessKey) as loginModel;
       if(getAccessData) {
         let accessTime = getAccessData.expires_at;
         const expiresAt = new Date(accessTime);
         // 获取当前时间
         const currentTime = new Date();
         if (expiresAt&&expiresAt.getTime() >currentTime.getTime()) {
           let result = await AuthRequest.requestAccessTokenValidEx(getAccessData.user_id, getAccessData.access_token);
           if(result){
             router.replaceUrl({url:comm.MainPage})
             return
           }
         }
       }
       this.logger.debug("获取数据为空："+JSON.stringify(getAccessData));
     } catch (error) {
       this.logger.debug("login解析异常：" + JSON.stringify(error))
     }
    router.replaceUrl({url:comm.QrcodePage})
   }
}