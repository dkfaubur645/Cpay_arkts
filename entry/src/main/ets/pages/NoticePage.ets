import LazyDataSource from '../dataModel/LazyDataSource';
import { http } from '@kit.NetworkKit';
import { LoadingView } from '../pages/noticeView/LoadingView';
import { LoadingStatus } from '../comm/CommonEnums';
import { NoticeModel } from '../dataModel/NoticeModel';
import { ListView } from '../pages/noticeView/ListView';
import { LoadingFailedView } from '../pages/noticeView/LoadingFailedView';
import { NoneContentView } from '../pages/noticeView/NoneContentView';
import { CommonConstants } from '../comm/CommonConstants';
import dataPreference from "../storage/DataPreferences";
import comm from "../comm/Common";
import LoginModel from '../dataModel/LoginModel';
import { Logger } from '../utils/Logger';
import UserSessionManager from '../auth/UserSessionManager';

import AuthRequest from '../auth/AuthRequst';



@Entry
@Component
struct NoticePage{
  private logger=new Logger("NoticePage")
  @State loadingCollectedStatus: LoadingStatus = LoadingStatus.OFF;
  @State dataSource: LazyDataSource<NoticeModel> = new LazyDataSource();
  @State accessToken:string="";
  @State userId:string='';
  @State storeId:string="";
  @State NoticeList:NoticeModel[]=[];
  async aboutToAppear() {

    await this.getPersonInfo();

    this.logger.debug("loadingCollectedStatus:"+ this.loadingCollectedStatus);
    this. logger.debug("dataSource:"+ JSON.stringify(this.dataSource));

  }
  @Builder
  NavigationTitle(){
    Text($r('app.string.notice'))
      .fontWeight(FontWeight.Medium)
      .fontSize($r('app.float.page_title_text_size'))
      .margin({top:$r('app.float.home_tab_titles_margin')})
      .padding({left:$r('app.float.home_tab_titles_padding')})

  }



  build() {
    Navigation(){
    Column() {
      // TODO: 知识点：通过状态变量loadingCollectedStatus的变化，动态切换页面内容，显示骨架屏、正常内容、无数据或加载失败提示。
      if (this.loadingCollectedStatus === LoadingStatus.LOADING) {
        // 加载骨架屏
        LoadingView()
      } else if (this.loadingCollectedStatus === LoadingStatus.FAILED) {
        // 网络请求失败
        LoadingFailedView({
          handleReload: async () => {
           await this.getPersonInfo()
          }
        })
      } else if (this.dataSource.totalCount() === 0) {
        // 获取数据为空
        NoneContentView()
        // ListView({ listData: this.dataSource })
      } else {
        // 加载列表
        ListView({ listData: this.dataSource, userId:this.userId,accessToken:this.accessToken})
      }
    }
    .backgroundColor($r("app.color.ske_list_back_ground_color"))
    .height(CommonConstants.FULL_PERCENT)
    .width(CommonConstants.FULL_PERCENT)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
   }
    .title(this.NavigationTitle())
    .titleMode(NavigationTitleMode.Mini)
    .hideBackButton(true)
    .backgroundColor($r('app.color.background'))

  }

  async onPageShow() {

  }

  async getPersonInfo(){
    let dataPre=dataPreference.preferenceInit(getContext(this),comm.LoginSuccessDataName);
    let userSessionManager = new UserSessionManager();
    await userSessionManager.initialize(dataPre);
    const userInfo = await userSessionManager.getPersonInfo();
    if (userInfo) {
      const newLoginAccess = dataPreference.getData(comm.loginSuccessKey) as LoginModel;
      this.accessToken=newLoginAccess.access_token;
      this.userId=newLoginAccess.user_id;
      this.logger.debug("accessToken:"+newLoginAccess.access_token)
      this. logger.debug("userId:"+newLoginAccess.user_id)
      let rawList=await AuthRequest.getNotification(this.userId,this.accessToken)
      if (!rawList) {
        this.loadingCollectedStatus = LoadingStatus.FAILED;
        return;
      }
      this.loadingCollectedStatus = LoadingStatus.SUCCESS;
      // 2. 按时间降序排序
      rawList.sort((a, b) =>
      new Date(b.time).getTime() - new Date(a.time).getTime()
      );
      // 3. 异步地把 ISO 字符串转成人性化文案
      const formattedList: NoticeModel[] = [];
      for (const item of rawList) {
        // parse original time
        const dateObj = new Date(item.time);
        // getTimeText 返回 Promise<string>
        const timeText = await this.getTimeText(dateObj);
        // 用新的 timeText 覆盖原 time
        item.time = timeText;
        formattedList.push(item);
      }
      this.NoticeList=formattedList;
      // 4. 塞进 LazyDataSource
      const result = new LazyDataSource<NoticeModel>();
      formattedList.forEach(item => result.pushData(item));
      this.dataSource = result;

    } else {

      this.loadingCollectedStatus = LoadingStatus.FAILED;
    }
  }
  async getTimeText(time: Date): Promise<string> {
    const diffSeconds = Math.floor((new Date().getTime() - time.getTime()) / 1000);
    const ctx = getContext(this);
    const rm = ctx.resourceManager;

    if (diffSeconds < 60) {
      return await rm.getStringValue($r('app.string.time_just_now')); // ✅ 正确方法
    } else if (diffSeconds < 3600) {
      return `${Math.floor(diffSeconds / 60)} 分钟前`;
    } else if (diffSeconds < 86400) {
      return `${Math.floor(diffSeconds / 3600)} 小时前`;
    } else {
      return `${Math.floor(diffSeconds / 86400)} 天前`;
    }
  }

}