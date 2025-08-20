
import dataPreference from "../storage/DataPreferences";
import comm from "../comm/Common";
import { Logger } from '../utils/Logger';

import dialog from "../utils/Dialog";
import {ListModel,DividerTmp,StoreListModel} from '../dataModel/UIModel';
import { promptAction, router } from '@kit.ArkUI';
import Location from '../hmkit/Location';
import pushHm from '../hmkit/PushHm';
import { createStoreModel,userStoreInfo,storeInfo, nearbyStoreInfo } from '../dataModel/StoreModel';
import UserSessionManager from '../auth/UserSessionManager';
import LoginModel from '../dataModel/LoginModel';
import { LocationModel } from '../hmkit/dataModel/LocationModel';
import  storeManger from '../store/StoreManger';
import AuthRequest from '../auth/AuthRequst';
import Notification from '../hmkit/Notification';
import { common } from '@kit.AbilityKit';


@Entry
@Component
struct MainPage{
  private logger=new Logger("MainPage",0x1000)
  private music:string="音乐";
  private notice:string="通知";
  private pay:string="支付";
  private setting:string="设置";
  private TAG:string="MainPage--：";
@State message:string="Main Page";
@State accessToken:string="";
@State userId:string='';
@State getLocation:LocationModel= {
        latitude:0,
        longitude:0
};
  @State showStore: nearbyStoreInfo[] = [];

  private contacts: Array<object> = [
    new ListModel(this.music, $r("app.media.music")),
    new ListModel(this.notice, $r("app.media.notice")),
    new ListModel(this.pay, $r("app.media.payicon")),
    new ListModel(this.setting, $r("app.media.setting")),
  ];

@State egDivider: DividerTmp = new DividerTmp(1, 60, 10, '#ffe9f0f0')
  @Builder
  NavigationTitle(){
    Text($r('app.string.home_title'))
      .fontWeight(FontWeight.Medium)
      .fontSize($r('app.float.page_title_text_size'))
      .margin({top:$r('app.float.home_tab_titles_margin')})
      .padding({left:$r('app.float.home_tab_titles_padding')})

  }
  @Builder
  StoreSetting(secondItem:nearbyStoreInfo){
   Column() {
     Text(String(secondItem.store_name))
       .fontSize($r('app.float.normal_text_size'))
       .fontWeight(FontWeight.Medium)
     Image($r("app.media.music"))
       .width(100)
       .height(100)
       .margin({top:$r('app.float.home_home_cell_margin')})
       .border({ width: 1, color: Color.White })
     // 星级评分展示
     Row() {
       ForEach(this.renderStars(Number(secondItem.average_rating)), (star: string, index: number) => {
         Text(star)
           .fontSize(12)
           .fontColor(Color.Red)
           .margin({ right: 2 })
       })
     }
     .margin({ top: $r('app.float.home_home_cell_margin') })
   }
   .alignItems(HorizontalAlign.Center)       // 水平居中

   .width('100%')                             // 占满父容器，才能有效居中
   .height('100%')
   .onClick(()=>{

     promptAction.showToast({ message: secondItem.store_name });
     router.pushUrl({
       url: comm.StoreInfo,
       params: secondItem
     })
   })
  }
   aboutToAppear(): void {

     let context = this.getUIContext().getHostContext() as common.UIAbilityContext;
     Notification.requestNotificationPermission(context)

   }
  build() {
    Navigation(){
      Scroll(){
        Column({space:comm.COMMON_SPACE}){
          Grid(){
            ForEach(this.contacts,(firstItem:ListModel,index?:number)=>{
              GridItem(){
                Column(){
                  Image(firstItem.icon)
                    .width($r('app.float.home_home_cell_size'))
                    .height($r('app.float.home_home_cell_size'))
                  Text(firstItem.name)
                    .fontSize($r('app.float.little_text_size'))
                    .margin({top:$r('app.float.home_home_cell_margin')})
                }
                .onClick(()=>{
                  if(firstItem.name===this.setting){
                    router.pushUrl({url:comm.Setting})
                  }else if  (firstItem.name===this.notice){
                    router.pushUrl({url:comm.Notice})
                  }else if(firstItem.name=this.music){
                    router.pushUrl({url:comm.MusicPage})
                  }
                  this.logger.debug(this.TAG+"点击为值:"+firstItem.name)

                })
              }
            },(firstItem:ListModel,index?:number)=>index+JSON.stringify(firstItem))
          }
          .columnsTemplate(comm.GRID_FOUR_COLUMNS)
          .rowsTemplate(comm.GRID_TWO_ROWS)
          .columnsGap($r('app.float.home_grid_columns_gap'))
          .rowsGap($r('app.float.home_grid_row_gap'))
          .padding({
            top: $r('app.float.home_grid_padding'),
            bottom: $r('app.float.home_grid_padding')
          })
          .height($r('app.float.home_grid_height'))
          .backgroundColor(Color.White)
          .borderRadius($r('app.float.background_border_radius'))


          Grid() {
            ForEach(this.showStore, (secondItem: nearbyStoreInfo, index?: number) => {
              GridItem() {
                Column() {
                  this.StoreSetting(secondItem)
                }
                .alignItems(HorizontalAlign.Start)
              }
              .padding({
                top: $r('app.float.home_list_padding'),
                left: $r('app.float.home_list_padding')
              })
              .borderRadius($r('app.float.home_background_border_radius'))
              .align(Alignment.TopStart)
              .backgroundImage($r('app.media.storebackground'))
              .backgroundImageSize(ImageSize.Cover)
              .width(comm.FULL_PARENT)
              .height(comm.FULL_PARENT)
            }, (secondItem: StoreListModel, index?: number) => index + JSON.stringify(secondItem))
          }

          .width(comm.FULL_PARENT)
          .height($r('app.float.home_second_grid_height'))
          .columnsTemplate(comm.GRID_TWO_COLUMNS)
          .rowsTemplate(comm.GRID_THREE_ROWS)
          .columnsGap($r('app.float.home_grid_columns_gap'))
          .rowsGap($r('app.float.home_grid_row_gap'))
          .margin({ bottom: $r('app.float.home_button_bottom') })
        }
      }
      .scrollBar(BarState.Off)
      .margin({
        left: $r('app.float.home_padding'),
        right: $r('app.float.home_padding')
      })
    }
    .title(this.NavigationTitle())
    .titleMode(NavigationTitleMode.Mini)
    .hideBackButton(true)
    .backgroundColor($r('app.color.background'))


  }

  async onPageShow(){
   await this.initPageData(); // 统一异步控制


  }

  async createStore(){
    let userInfo=new userStoreInfo(this.userId,this.getLocation.latitude,this.getLocation.longitude,1000);
    this.logger.debug("get user data:"+JSON.stringify(userInfo))
     let createData=storeManger.storeData(userInfo)  ;
     const result = await storeManger.createStore(this.accessToken,createData);
    this.logger.debug("get user result:"+JSON.stringify(result))
      if (result) {
      this.showStore = []; // 清空旧数据，防止重复添加
      for (const store of result) {
        let getStore = store as nearbyStoreInfo;
        this.showStore.push(getStore); // 添加到列表中
        this.logger.debug("get store:" + JSON.stringify(getStore.store_id));
      }
      }else {
        this. logger.debug("get store failed:"+JSON.stringify(result))
      }

   }

  getCurrentLocation(onComplete: () => void) {
    let isEnableLocation = Location.checkLocationEnabled();
    if (!isEnableLocation) {

      let location = Location.getLastLocation();
      this.getLocation = location;
      onComplete(); // 通知完成
    } else {

      Location.getLocationPermission(getContext(this), (result: boolean) => {
        if (result) {
          let location = Location.getLastLocation();
          this.getLocation = location;
          onComplete(); // 通知完成
        } else {
          dialog.show(this.getUIContext(), "Notice", "Please approved location permission");
        }
      });

    }
  }
  async initPageData() {
    await this.getPersonInfo(); // 设置 accessToken 和 userId

    await new Promise<void>((resolve) => {
      this.getCurrentLocation(() => {
        resolve(); // 等定位完成后 resolve
      });
    });
    // 所有值都获取到了，最后创建 store
   await this.createStore();
  }

  async getPersonInfo(){
    let dataPre=dataPreference.preferenceInit(getContext(this),comm.LoginSuccessDataName);
    let userSessionManager = new UserSessionManager();
    await userSessionManager.initialize(dataPre);
    const userInfo = await userSessionManager.getPersonInfo();
    if (userInfo) {


       const newLoginAccess = dataPreference.getData(comm.loginSuccessKey) as LoginModel;
       const getToken=await pushHm.getToken();
       await pushHm.getToken()
        await AuthRequest.sendPushDevice(newLoginAccess.user_id,"wwwwwdadsa")
       this.accessToken=newLoginAccess.access_token;
        this.userId=newLoginAccess.user_id;
      this.logger.debug("accessToken:"+newLoginAccess.access_token)
      this.logger.debug("userId:"+newLoginAccess.user_id)
    }
  }

  renderStars(rating: number): Array<string> {
    const fullStar = '★'
    const halfStar = '☆'
    const stars: string[] = []
    const fullCount = Math.floor(rating)
    const hasHalf = rating - fullCount >= 0.5

    for (let i = 0; i < fullCount; i++) {
      stars.push(fullStar)
    }
    if (hasHalf) {
      stars.push(halfStar)
    }
    while (stars.length < 5) {
      stars.push('✩')
    }
    return stars
  }
}

