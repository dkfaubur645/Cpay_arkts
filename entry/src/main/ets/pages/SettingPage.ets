import { promptAction, router } from '@kit.ArkUI';
import comm from "../comm/Common";
import { Logger } from '../utils/Logger';
import dataPreference from "../storage/DataPreferences";
import LoginModel from '../dataModel/LoginModel';
import AuthRequest from '../auth/AuthRequst';
import { PersonModel } from '../dataModel/PersonModel'
import { WindowManager } from '@kit.SpeechKit';
import { common } from '@kit.AbilityKit';
import UserSessionManager from '../auth/UserSessionManager';


const ITEMOVERFLOW_LIST_SPACING = 20;

@Extend(Row)
function toastOnClick(msg: ResourceStr) {
  .clickEffect({ level: ClickEffectLevel.HEAVY })
  .onClick(() => {
    promptAction.showToast({ message: msg });
  })
}

@Extend(Image)
function imageStyle() {
  .width($r("app.integer.listitem_overflow_icon_size"))
  .height($r("app.integer.listitem_overflow_icon_size"))
  .margin($r("app.integer.listitem_overflow_default_margin"))
}
@Component
struct ObjectLinkChild {

  @ObjectLink getPersonModel: PersonModel;
  @Prop fieldName: keyof PersonModel;


  private getDisplayValue(): string {
    switch (this.fieldName) {
      case 'user_id':
        return this.getPersonModel.user_id;
      case 'name':
        return this.getPersonModel.name;
      case 'gender':
        return this.getPersonModel.gender;
      case 'age':
        return String(this.getPersonModel.age);
      case 'login_type':
        return this.getPersonModel.login_type;
      case 'login_id':
        return this.getPersonModel.login_id;
      case 'location':
        return this.getPersonModel.location;
      default:
        return '';
    }
  }

  build() {
    Text(this.getDisplayValue())
      .fontSize(20)
      .fontColor(Color.Black)
  }
}

@Entry
@Component
struct SettingPage{
  private logger=new Logger("SettingPage")
  @State  getPersonModel:PersonModel=new PersonModel();
  @Prop fieldName: keyof PersonModel;
  aboutToAppear(): void {

  }

  @Builder
  NavigationTitle(){
    Row(){
      Text($r('app.string.setting_back'))
        .fontWeight(FontWeight.Normal)
        .fontSize($r('app.float.page_title_text_size'))
        .margin({top:$r('app.float.home_tab_titles_margin')})
        .padding({left:$r('app.float.home_tab_titles_padding')})
        .onClick(()=>{
          router.back();
        })
      Text($r('app.string.setting_title'))
        .fontWeight(FontWeight.Medium)
        .fontSize($r('app.float.page_title_text_size'))
        .margin({top:$r('app.float.home_tab_titles_margin'),
          left:$r('app.float.setting_title_margin')
        })
        .padding({left:$r('app.float.home_tab_titles_padding')})
    }


  }
  popPage: (() => void) | undefined = undefined;
  build() {
    Row() {
      Flex({ justifyContent: FlexAlign.Center }){

    Navigation() {
      Column() {
        // TODO 知识点：List占满整个窗口或者不可滚动的情况下，也可以可以在List外部使用Row占位
        // Row().height($r("app.integer.itemoverflow_avatar_outer_padding_height")) // 方式二：占位组件
        List({ initialIndex: 0, space: ITEMOVERFLOW_LIST_SPACING }) {
          // TODO 知识点：在List内部使用ListItem占位，包住超出的区域
          // 占位组件

          // 功能列表
          ListItemGroup({ style: ListItemGroupStyle.CARD }) {
            ListItem({ style: ListItemStyle.CARD }) {
              this.featureItem(
                $r("app.string.user_id"),
                $r(this.getPersonModel.user_id),
                "user_id"
              )
            }.height($r("app.integer.listitem_overflow_default_item_height"))

            ListItem({ style: ListItemStyle.CARD }) {
              this.featureItem(
                $r("app.string.user_name"),
                $r(this.getPersonModel.name),
                 "name"
              )
            }.height($r("app.integer.listitem_overflow_default_item_height"))

            ListItem({ style: ListItemStyle.CARD }) {
              this.featureItem(
                $r("app.string.user_email"),
                $r(this.getPersonModel.login_id),
                "login_id"
              )
            }.height($r("app.integer.listitem_overflow_default_item_height"))
            ListItem({ style: ListItemStyle.CARD }) {
              this.featureItem(
                $r("app.string.location"),
                $r(this.getPersonModel.location),
                "location"
              )
            }.height($r("app.integer.listitem_overflow_default_item_height"))
            ListItem({ style: ListItemStyle.CARD }) {
              this.featureItem(
                $r("app.string.gener"),
                $r(this.getPersonModel.gender),
               "gender"
              )
            }.height($r("app.integer.listitem_overflow_default_item_height"))
          }
          .divider({
            strokeWidth: 1,
            color: $r("app.color.listitem_overflow_aboubtme_pageBcColor"),
            startMargin: $r("app.integer.listitem_overflow_divide_start_margin")
          })



          // 页脚
          ListItem() {
            this.footerItem($r("app.string.listitem_overflow_logout"))
          }.height($r("app.integer.listitem_overflow_default_item_height"))
        }
        .layoutWeight(1)
        .listDirection(Axis.Vertical)
        .edgeEffect(EdgeEffect.Spring)
        .backgroundColor($r("app.color.listitem_overflow_aboubtme_pageBcColor"))
        .width($r("app.string.listitem_overflow_full_size"))
        .height($r("app.string.listitem_overflow_full_size"))
      }
      .width($r("app.string.listitem_overflow_full_size"))
      .height($r("app.string.listitem_overflow_full_size"))
    }
    .title(this.NavigationTitle())
    .titleMode(NavigationTitleMode.Mini)
    .hideBackButton(true)
    .backgroundColor($r('app.color.background'))

      }

    }
    .height('100%')
  }

  /**
   * 个性签名组件。
   * @param text 个性签名
   * @param prompt 点击后的提示语
   */
  @Builder signItem(text: ResourceStr, prompt: ResourceStr) {
    Text(text)
      .width("100%")
      .fontSize($r("sys.float.ohos_id_text_size_body2"))
      .fontColor(Color.Grey)
      .margin($r("app.integer.listitem_overflow_default_margin"))
      .width('100%')
      .clickEffect({ level: ClickEffectLevel.HEAVY })
      .onClick(() => {

        promptAction.showToast({ message: prompt });
      })
  }

  /**
   * 功能组件。
   * @param icon 图标
   * @param text 标签
   * @param prompt 点击后的提示语
   */
  @Builder featureItem(icon: ResourceStr, text: ResourceStr, fieldName: keyof PersonModel) {
    Row() {
      Text(icon)
        .fontSize($r("sys.float.ohos_id_text_size_body1"))
        .fontWeight(FontWeight.Bold)
        .margin($r("app.integer.listitem_overflow_default_margin"))
      Text(text)
        .fontSize($r("sys.float.ohos_id_text_size_body1"))
        .margin($r("app.integer.listitem_overflow_default_margin"))
        .fontColor($r("app.color.title_text_color"))
      ObjectLinkChild({getPersonModel:this.getPersonModel,fieldName:fieldName})
    }
    .width("100%")
    .toastOnClick(text)

  }

  /**
   * 页脚组件
   * @param text 标签
   */
  @Builder footerItem(text: ResourceStr) {
    Text(text)
      .fontSize($r("sys.float.ohos_id_text_size_body2"))
      .fontColor(Color.Red)
      .margin($r("app.integer.listitem_overflow_default_margin"))
      .onClick(() => {
        if (this.popPage) {
          this.popPage();
        } else {
          this.checkTokenStatus();
          // 未传入返回接口时给出弹框提示
        }
      })
      .width('100%')
      .textAlign(TextAlign.Center)
  }

  checkTokenStatus() {
    let loginAccess=dataPreference.getData(comm.loginSuccessKey) as LoginModel
    if(loginAccess){
      AuthRequest.logout(loginAccess,(result:boolean) => {
        this.logger.debug("得到退出值："+result)
        if(result){
          dataPreference.delData(comm.loginSuccessKey);
          router.replaceUrl({
            url:comm.QrcodePage
          })
        }
      })

    }
  }

    onPageShow(){
     this.getPersonInfo().then();
    // await this.getPerson(loginAccess); // 重新加载数据 值是1
    //
    // dataPre.on('change', async key=>{
    //   logger.debug("当前key值："+key)
    //   if(key==comm.loginSuccessKey){
    //     let new_loginAccess=dataPreference.getData(comm.loginSuccessKey) as LoginModel
    //     await this.getPerson(new_loginAccess); // 重新加载数据
    //   }
    // })
    // logger.debug("初始化："+JSON.stringify(this.getUIContext().getHostContext() as common.UIAbilityContext))
  }

  async getPersonInfo(){
    let dataPre=dataPreference.preferenceInit(getContext(this),comm.LoginSuccessDataName);
    let userSessionManager = new UserSessionManager();
    await userSessionManager.initialize(dataPre);
    const userInfo = await userSessionManager.getPersonInfo();
    if (userInfo) {
      this.getPersonModel=userInfo
    }
  }


  async  getPerson(loginAccess:LoginModel) {
     if(loginAccess){
       this. logger.debug("获取服务器的信息："+JSON.stringify(loginAccess))
       this.logger.debug("获取到刷新的token："+loginAccess.refresh_token)
       let result = await AuthRequest.requestAccessTokenValidEx(loginAccess.user_id, loginAccess.access_token);
       if(result && Object.keys(result).length > 0){
         this.getPersonModel=result
         this. logger.debug("获取服务器的信息："+JSON.stringify(result))
         this. logger.debug("获取服务器的信息："+JSON.stringify(this.getPersonModel.user_id))
       }else {
          let new_login_model=await await AuthRequest.refresh_token(loginAccess);
         this.logger.debug("获取服务器的信息："+JSON.stringify(new_login_model))
         if(new_login_model){

          dataPreference.saveData(comm.loginSuccessKey,new_login_model)

         }
       }
     }

  }
}


