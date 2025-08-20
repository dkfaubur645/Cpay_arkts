import { promptAction, router, ToolBar, ToolBarOptions } from '@kit.ArkUI'
import comm from "../comm/Common";
import LoginModel from '../dataModel/LoginModel';
import { Logger } from '../utils/Logger';
import dataPreference from "../storage/DataPreferences";
import UserSessionManager from '../auth/UserSessionManager';
import { nearbyStoreInfo ,getStoreInfo} from '../dataModel/StoreModel';
import {ReviewModel} from '../dataModel/StoreInfoModel';
import  storeManger from '../store/StoreManger';
import { curUser} from '../utils/DetailData';

import { CommentInputDialog } from '../utils/CommentInputDialog';

import {CommentData, CommentModel } from '../dataModel/TextFlowMode';
import { util } from '@kit.ArkTS';
import { emitter } from '@kit.BasicServicesKit';
import { CommentPage } from '../comm/CommentPage';

import {ReviewCreateModel,ReviewCommModel} from '../dataModel/ReviewCreateModel';
import { ReviewCreateResponse, ReviewPersonModel,
  ReviewReplyResponse,StoreReviewWithReply}  from '../dataModel/ReviewPersonModel';

import { ReviewDialog } from '../utils/ReviewDialog'

const typeVideo: string = 'video';
const typeText: string = 'text';
const typeImage: string = 'image';


const FONT_WEIGHT_FIVE_HUNDRED = 500; // 字体粗细
const FONT_WEIGHT_FOUR_HUNDRED = 400; // 字体粗细
@Entry
@Component
struct StoreAppPage{
  private logger=new Logger("StoreAppPage")
  @State getParams:nearbyStoreInfo=new nearbyStoreInfo(
    123,"text",$r("app.media.startIcon"),"test",0,"0","0"
  );

  @State accessToken:string="";
  @State userId:string='';
  @State storeId:string="";

  @State getStoreTags:Array<string>=[];
  @State getComments:Array<ReviewModel>=[];
  private swiperController:SwiperController=new SwiperController();
  private store_type:string="review";



  @State toolbarList: ToolBarOptions = new ToolBarOptions()

  listScroller: ListScroller = new ListScroller(); // scroller控制器


  // 创建Scroller对象
  private scrollerContainer: Scroller = new Scroller();
  // 创建List的Scroller对象
  private scroller: Scroller = new Scroller();
  // 评论列表
  @State commentList: CommentData = new CommentData();
  // 评论中的文字
  @State textInComment: string = "";
  // 被回复人id
  @State replyId: string = "";
  // 被回复人昵称
  @State replyUser: string = "";
  // 当前用户
  @State curUser: string = curUser;
  @State newId:String='';
  @State starRating: number = 0
  @State reviewText: string = ''
  @State showDialog: boolean = false

  @StorageLink('avoidAreaBottomToModule') avoidAreaBottomToModule: number = 0;
  private openReviewDialog: CustomDialogController | null= new CustomDialogController({
    builder: ReviewDialog({
        starRating: this.starRating,
        reviewText: this.reviewText,
        onSubmit: async (rating: number, text: string) => {
          this.starRating = rating
          this.reviewText = text
          await this.getReviewTag(text,rating)
        },

    })

  })
  // 评论输入弹窗
  dialogController: CustomDialogController | null = new CustomDialogController({
    builder: CommentInputDialog({
      textInComment: $textInComment,
      placeholder: '@' + this.replyUser, // 回复样式为：@回复人昵称
      publish: () => this.publishComment()
    }),
    autoCancel: true,
    alignment: DialogAlignment.Bottom,
    customStyle: true,
    offset: {
      dx: 0,
      dy: -20
    }
  });

  // 发布评论
  async publishComment(): Promise<void> {
    const parentComment = this.commentList.getParentData(this.replyId);
    let revPerson= new ReviewPersonModel()
    let replyPerson=new StoreReviewWithReply()
    revPerson.user_id=this.userId;
    revPerson.store_id=String(this.getParams.store_id);
    revPerson.access_token=this.accessToken;
    replyPerson.comment=this.textInComment;
    replyPerson.timestamp=new Date().toISOString();;
    // 如果获取到了父评论，则将该评论加到父评论下
    if (parentComment) {
      revPerson.store_type=comm.REVIEW_TYPE_2;
      revPerson.review_id=this.replyId;
      revPerson.store_review=replyPerson
      this.logger.debug("requestData----："+JSON.stringify(revPerson))
      let result=await storeManger.reviewPerson(revPerson);
      if(result){

        const createResp = result as ReviewReplyResponse;
        let name = createResp.user_id === this.userId ? "我的" : createResp.user_name;
        const comment: CommentModel =
          new CommentModel(createResp.reply_id, $r('app.media.music'), name, createResp.user_id, this.replyUser,
            createResp.comment, new Date(createResp.created_at), new CommentData());
        parentComment.replyList.addDataFirst(comment);
        promptAction.showToast({message:"回复评论成功"})
      }

    } else {
      // 否则自己作为父评论
      revPerson.store_type=comm.REVIEW_TYPE_1;
      revPerson.store_review=replyPerson
      this.logger.debug("requestData----："+JSON.stringify(revPerson))
      let result=await storeManger.reviewPerson(revPerson);
      if (result) {
        const createResp = result as ReviewCreateResponse;
        let name = createResp.user_id === this.userId ? "我的" : createResp.user_name;
        const comment: CommentModel =
          new CommentModel(createResp.review_id, $r('app.media.music'), name, "", "",
            createResp.comment, new Date(createResp.created_at), new CommentData());
        this.commentList.addDataFirst(comment);
        promptAction.showToast({message:"成功评论"})
      }

    }
    // 评论完成将回复人信息置空
    this.replyId = "";
    this.replyUser = "";
    // 滑动置顶
    if (!parentComment) {
      this.scroller.scrollToIndex(0, true, ScrollAlign.START);

    } else {
      this.scroller.scrollToIndex(this.commentList.indexOf(parentComment), true, ScrollAlign.START)
    }
    let newId = this.commentList.getData(0).id;

    emitter.emit({ eventId: 0, priority: 0 }, {
      data: {
        newId: newId,

      }
    })
  }


  aboutToAppear(): void {
    this.getParams = router.getParams() as nearbyStoreInfo;
    this.logger.debug("获取店铺信息："+JSON.stringify(this.getParams))


  }

  @Builder
  InputContext() {
    Row() {
      TextInput({
        placeholder: $r('app.string.text_flow_text_input_hint'),
        text: this.textInComment,
      })
        .onChange((value: string) => {
          this.textInComment = value;
        })
        .width('60%')
        .height(40)
        .backgroundColor(Color.White)
        .borderRadius(8)
        .padding({ left: 8 })
        .border({
          width: 1,
          color: $r('app.color.text_flow_color_comment_text_border')
        })

      Image($r("sys.media.ohos_ic_public_text"))
        .width(32)
        .height(32)
        .margin({ left: 8, right: 8 })
        .onClick(() => {
          console.log("点击添加图片")
        })

      Button('发布')
        .fontSize(14)
        .height(40)
        .margin({ right: 8 })
        .backgroundColor($r('app.color.button_primary'))
        .fontColor(Color.White)
        .onClick(() => {
          this.publishComment();
        })
    }
    .margin({ top: 12, bottom: 12 })
    .padding({ left: 12, right: 12 })
  }
  @Builder
  StoreTagStar(){
    Column() {
      // 第一行：星级 + 标签
        Text(`${this.getParams.average_rating} ★`)
          .fontSize(18)
          .fontColor(Color.Red)
          .fontWeight(FontWeight.Bold)
          .margin({ right: 12 })
      Flex({
        direction: FlexDirection.Row,
        wrap: FlexWrap.Wrap,  // ✅ 使用 FlexWrap 枚举
        justifyContent: FlexAlign.Center
      }) {
        ForEach(this.getStoreTags, (tag: string) => {
          Text(tag)
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .backgroundColor('#FFD700')  // ✅ 先用纯金色，LinearGradient 不是有效背景类型
            .textAlign(TextAlign.Center)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_flow_color_blank'))
            .borderRadius(16)
            .margin({ right: 6, bottom: 6 })
            .shadow(ShadowStyle.OUTER_DEFAULT_XS) // ✅ 使用内置样式代替 blurRadius 写法
        })
      }



    }
      .justifyContent(FlexAlign.Start)
      .onClick(()=>{
            if (this.openReviewDialog) {
              this.openReviewDialog.open()
            }


      })
    .margin({ top: 20 })


  }
  @Builder
  NavigationTitle(){
    Text(this.getParams.store_name)
      .fontWeight(FontWeight.Medium)
      .fontSize($r('app.float.page_title_text_size'))
      .margin({top:$r('app.float.home_tab_titles_margin')})
      .padding({left:$r('app.float.home_tab_titles_padding')})

  }

  build() {
    Navigation(){
        Column({space:comm.COMMON_SPACE}) {
          Swiper(this.swiperController) {
            ForEach(this.getSwiperImage(), (img: Resource, index?: number) => {
              Image(img)
                .width(200)
                .height(200)
                .borderRadius($r('app.float.home_swiper_border_radius'))
            }, (img: Resource, index?: number) => index + JSON.stringify(img.id))
          }
          .margin({ top: $r('app.float.home_swiper_margin') }).autoPlay(true)
          this. StoreTagStar();

          RelativeContainer() {
            Row() {
              Text(`用户评价 (${this.getComments.length})`)
                .fontSize($r('app.integer.text_flow_text_sixteen'))
                .fontWeight(FONT_WEIGHT_FIVE_HUNDRED)
                .onClick(() => {
                  promptAction.showToast({ message: $r('app.string.text_flow_prompt_text') })
                })
                .padding({ left: 15 })
              Blank()

              Text($r('app.string.text_flow_color_ninety_nine_percent'))
                .fontSize($r('app.integer.text_flow_font_size'))
                .fontWeight(FONT_WEIGHT_FOUR_HUNDRED)
                .fontColor($r('app.color.text_flow_color_red'))
                .onClick(() => {
                  promptAction.showToast({ message: $r('app.string.text_flow_prompt_text') })
                })
              Text($r('app.string.text_flow_color_praise'))
                .fontSize($r('app.integer.text_flow_font_size'))
                .fontWeight(FONT_WEIGHT_FOUR_HUNDRED)
                .fontColor($r('app.color.text_flow_color_blank'))
                .onClick(() => {
                  promptAction.showToast({ message: $r('app.string.text_flow_prompt_text') })
                })
              Image($r('app.media.music'))
                .width($r('app.integer.text_flow_img_width'))
                .height($r('app.integer.text_flow_img_height'))
                .onClick(() => {
                  promptAction.showToast({ message: $r('app.string.text_flow_prompt_text') })
                })
                .padding({ right: 15 })
            }
            .backgroundColor(Color.White)
            .width('100%')
            .height(20)
            .margin({ top: $r('app.integer.text_flow_row_margin_bottom') })
            .alignRules({
              top: { anchor: '__container__', align: VerticalAlign.Top }, // 以父容器为锚点，竖直方向顶头对齐
              left: { anchor: '__container__', align: HorizontalAlign.Start } //以父容器为锚点，水平方向开头对齐
            })
            .id('title')

            Scroll(this.scrollerContainer) {
              List({ scroller: this.scroller }) {
                // TODO：知识点：使用LazyForEach加载评论列表，可以按需加载，解决一次性加载全部列表数据引起的卡顿问题，提高页面响应速度
                this.InputContext()
                LazyForEach(this.commentList, (item: CommentModel) => {
                  ListItem() {
                    CommentPage({
                      commonData: item,
                      replyId: $replyId,
                      replyUser: $replyUser,
                      curUser: this.curUser,
                      dialogController: this.dialogController
                    })
                  }
                }, (item: CommentModel) => JSON.stringify(item))
              }
              .width('100%')
              .height('90%')
              .alignListItem(ListItemAlign.Center)
              .listDirection(Axis.Vertical) // 排列方向
              .scrollBar(BarState.Off)
              .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
              .backgroundColor('#ffffff')
            }
            .scrollable(ScrollDirection.Vertical)
            .width('100%')
            .scrollBar(BarState.Off)
            .id('scroll_content')
            .alignRules({
              top: { anchor: "title", align: VerticalAlign.Bottom },
              middle: { anchor: "__container__", align: HorizontalAlign.Center },
            })

            Column() {
              Text($r('app.string.text_flow_text_input_hint'))
                .borderRadius($r('app.integer.text_flow_text_input_hint_border_radius'))
                .width('100%')
                .height(40)
                .padding({ left: $r('app.integer.text_flow_text_input_hint_padding_left') })
                .backgroundColor(Color.White)
                .border({
                  width: $r('app.integer.text_flow_text_input_hint_border_width'),
                  color: $r('app.color.text_flow_color_comment_text_border')
                })
                .onClick(() => {
                  if (this.dialogController !== null) {
                    this.textInComment = "";
                    this.replyId = "";
                    this.replyUser = "";
                    // 打开评论输入弹窗
                    this.dialogController.open();
                  }
                })
                .id('inputComment')
            }
            .width($r('app.string.text_flow_percent_100'))
            .height($r('app.integer.text_flow_row_input_hint_height'))
            .alignRules({
              bottom: { anchor: "__container__", align: VerticalAlign.Bottom },
              middle: { anchor: "__container__", align: HorizontalAlign.Center }
            })
            .padding({
              top: 10,
              right: 10,
              left: 10
            })
            .backgroundColor($r('app.color.text_flow_color_comment_text_background'))
          }
          .padding({ bottom: px2vp(this.avoidAreaBottomToModule) })
          .width('100%')
          .height('100%')


        }

    }
    .title(this.NavigationTitle())
    .titleMode(NavigationTitleMode.Mini)
    .hideBackButton(true)
    .backgroundColor($r('app.color.background'))
  }

  getSwiperImage():Array<Resource>{
    let swiperImage:Resource[]=[
      $r('app.media.watch'),
      $r('app.media.bind_status'),
      $r('app.media.payicon'),
      $r('app.media.music'),
    ];
    return swiperImage;
  }

  async onPageShow(){
    await this.getPersonInfo();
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
      this.curUser=userInfo.name;
      await this.getStoreInfo();
      this.logger.debug("accessToken:"+newLoginAccess.access_token)
      this.logger.debug("userId:"+newLoginAccess.user_id)
    } else {
      router.replaceUrl({url:comm.QrcodePage})
    }
  }

  async getStoreInfo(){
    let reqStore=new getStoreInfo(this.store_type,
      this.getParams.store_id,this.userId,this.accessToken,
    )
    const result= await storeManger.getStoreInfo(reqStore);
    if(result){
      this.storeId=String(result.store_id);
      this.getComments=result.review;
      this.getStoreTags=result.store_tag;
      this.getReviewData(result.review);
      this.logger.debug("getStore success:"+JSON.stringify(result))
    }else {
      this.logger.error("getStore failed :"+JSON.stringify(result))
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

  async getReviewTag(tag:string,star:number){
       if(tag.length===0){
         promptAction.showToast({message:"请输入标签"})
       }

       let reviewComm=new ReviewCommModel(star,tag,(new Date().toISOString()))
       let reviewCreate=new ReviewCreateModel("review",String(this.getParams.store_id),this.userId,reviewComm,this.accessToken)
       let result=await storeManger.submitReview(reviewCreate)
       if (result){
          promptAction.showToast({message:"评论成功"})
         this.getStoreTags = Array.from(new Set([...this.getStoreTags, result.comment]))
         emitter.emit({ eventId: 0, priority: 0 }, {
         })
       }
  }


  getReviewData(reviews: Array<ReviewModel>) {
    let tempList: Array<CommentModel> = [];

    for (let review of reviews) {
      let name = review.user_id === this.userId ? "我的" : review.user_name;

      const replyData = new CommentData();

      for (let reply of review.reply_review) {
        const curUserName = review.user_id === this.userId ? "我的" : reply.user_name;
        const replyToName = reply.user_id === this.userId ? "我的" : reply.user_name;

        const replyComment = new CommentModel(
          reply.reply_id,                   // 当前回复的 ID
          $r('app.media.music'),           // 头像
          curUserName,                       // 当前评论人（我）
          reply.user_id || '',    // 被回复人 ID
          replyToName,                     // ✅ 被回复人昵称，用于显示“回复某人”
          reply.comment,                   // 评论内容
          new Date(reply.created_at),      // 时间
          new CommentData()                // 子评论（默认空）
        );

        replyData.addDataFirst(replyComment);
      }

      const parentComment = new CommentModel(
        review.review_id,
        $r('app.media.music'),
        name,               // 父评论人昵称
        '',                 // 父评论无 replyId
        '',                 // 父评论无被回复人
        review.comment,
        new Date(review.created_at),
        replyData           // 子评论列表
      );

      tempList.push(parentComment);
    }

    // 排序：时间降序
    tempList.sort((a, b) => b.commentTime.getTime() - a.commentTime.getTime());

    // 插入数据
    for (let item of tempList) {
      this.commentList.pushData(item);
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
    // 克隆后排序，避免直接修改响应式数据触发问题
}



