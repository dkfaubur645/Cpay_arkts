import { router } from '@kit.ArkUI';
import { NoticeModel ,UserOperationModel} from '../../dataModel/NoticeModel';
import { hilog } from '@kit.PerformanceAnalysisKit';
import comm from "../../comm/Common";
@Entry
@Component
struct NoticeDetails{
  private tag:string="NoticeDetails";
  @State getParams:NoticeModel=new NoticeModel(
    0,"","","",0,false,0,"",false);

  aboutToAppear(): void {
     this.getParams = router.getParams() as NoticeModel;
      hilog.info(0x0000, this.tag, "getParams:"+JSON.stringify(  this.getParams));
   }

  @Builder
  NavigationTitle(){
    Text($r('app.string.notice_details'))
      .fontWeight(FontWeight.Medium)
      .fontSize($r('app.float.page_title_text_size'))
      .margin({top:$r('app.float.home_tab_titles_margin')})
      .padding({left:$r('app.float.home_tab_titles_padding')})

  }
   build() {
     Navigation() {
       Column({ space: 16 }) {
         Image(this.getParams.uri)
           .width(100)
           .height(100)
           .borderRadius(8)
           .margin({ top: 16 })

         Text(this.getParams.title)
           .fontSize(24)
           .fontWeight(FontWeight.Bold)
           .margin({ top: 8 })

         Text(this.getParams.time)
           .fontSize(12)
           .fontColor('#888888')

         Text(this.sortedContent(this.getParams.content.toString()))
           .fontSize(16)
           .margin({ top: 12, left: 12, right: 12 })
           .textAlign(TextAlign.Start)

         Text(this.getParams.isCollection ? "已收藏" : "未收藏")
           .fontSize(14)
           .fontColor(this.getParams.isCollection ? '#FFAA00' : '#AAAAAA')
       }
       .padding(16)
       .width(comm.FULL_PARENT)
       .height(comm.FULL_PARENT)
       .backgroundColor(Color.White)
       .alignItems(HorizontalAlign.Start)
       .justifyContent(FlexAlign.Start)

     }
     .title(this.NavigationTitle())
     .titleMode(NavigationTitleMode.Mini)
     .hideBackButton(true)
     .backgroundColor($r('app.color.background'))
   }

  private sortedContent(content: string): string {
    const indent = '　　'; // 每句前添加两个全角空格（中文缩进习惯）
    let parts = content.split('。').filter(s => s.trim() !== '');
    parts.sort((a, b) => a.localeCompare(b));
    return parts.map(s => indent + s + '。').join('\n');
  }
}