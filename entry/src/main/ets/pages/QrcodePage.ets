import { Logger } from '../utils/Logger';
import comm from '../comm/Common';
import genModel from '../dataModel/GenQrModel';
import AuthRequest from '../auth/AuthRequst';
import cuSocket from "../network/WebsocketCreate";
import authSocket from "../auth/AuthWebSocket";
import dataPreference from "../storage/DataPreferences";
import { hilog } from '@kit.PerformanceAnalysisKit';

@Entry
@Component
struct QrCodePage{
  private logger=new Logger("QrCodePage")
  @State session_key: string = '';
  @State status:boolean=false;
  @State open_url:string='';
  @State isLoading:boolean=false;
  @State isClicking:boolean=false;
  textTimerController: TextTimerController = new TextTimerController()
  @State format: string = 'mm:ss'
  @State times:number=120000;
  @State message:string="请扫码";
  private TAG:string="Websocket--：";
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
  @Builder
  loadingQrBuilder(){
    QRCode(this.open_url).width("466px").height("466px").margin({top:"12vp"})
      .onClick(()=>{
        this.requestQrCode();
        this.timesUser();
      });

  }
  @Builder
  loadingFailedBuilder(){
    Image($r('app.media.failed')).width('466px').height("466px").margin({top:"12vp"})
      .onClick(()=>{
        this.requestQrCode();
        this.timesUser();
      })


  }

  @Styles
  stackStyle() {
    .height("466px")
    .width("466px")
    .backgroundImageSize(ImageSize.Cover)
    .backgroundImagePosition(Alignment.Center)
    .backgroundBlurStyle(BlurStyle.BACKGROUND_THIN)
    .borderRadius(100)
    .alignRules({
      center: { anchor: '__container__', align: VerticalAlign.Center },
      middle: { anchor: '__container__', align: HorizontalAlign.Center }
    })
    .border({
      radius:{
        topLeft:100,
        topRight:100,
        bottomLeft:100,
        bottomRight:100
      }
    })

  }
  @Builder
  loadingTimeBuilder(){

    TextTimer({ isCountDown: true, count: this.times, controller: this.textTimerController })
      .format(this.format)
      .fontColor(Color.Black)
      .fontSize(50)
      .margin({top:"12vp"})
      .onTimer((utc: number, elapsedTime: number) => {
        // console.info('textTimer notCountDown utc is：' + utc + ', elapsedTime: ' + elapsedTime)
      })
  }
  aboutToAppear() {
    this.requestQrCode();
    dataPreference.preferenceInit(getContext(this),comm.LoginSuccessDataName);

    setTimeout(()=>{
      this.textTimerController.start();
    },0)

    setTimeout(()=>{
      this.status=false;
      this.textTimerController.reset();
      this.textTimerController.start();
    },this.times)
    // Retrieve lightweight storage db files from memory.



  }
  build() {
    Row() {
      Flex({ justifyContent: FlexAlign.Center }) {
        Column() {
          Text(this.message)
            .fontSize("24vp")
            .fontWeight(FontWeight.Medium)
            .fontColor($r('sys.color.font_primary'))
            .margin({
              top: 50
            })
          if (this.status) {
            this.loadingQrBuilder()
          } else {
            this.loadingFailedBuilder()
          }
          this.loadingTimeBuilder()
        }

        this.loadingBuilder();
      }.width('100%').height(150).margin({ top: 5 })
    }
    .height('100%')
  }


  statusCheck(callback:genModel) {
    if (callback.expiration_time === 0) {
      this.status=false;
      this.open_url=comm.QR_OPEN_URL;
      this.isLoading=false;
    }else {

      this.status=true;
      this.session_key=callback.session_key;
      this.times=callback.expiration_time;
      this.open_url=callback.access_token;
      authSocket.qrLogin(getContext(this),this.session_key)
      this.logger.debug( "getSession:"+this.session_key);
      this.logger.debug("获取access_token:"+callback.access_token)


      this.isLoading=false

    }
  }
  requestQrCode(){
    this.isLoading=true;
      AuthRequest.requestGenQr(this.getUIContext(),(callback:genModel)=>{
      this.statusCheck(callback);
    })
  }

  timesUser(){
    this.textTimerController.reset();
    this.textTimerController.start();
    setTimeout(()=>{
      try{
        this.status=false;
        this.textTimerController.reset();
        this.textTimerController.start();

      }catch (err){
        this.logger.error(JSON.stringify(err))
      }
    },this.times)
  }
}